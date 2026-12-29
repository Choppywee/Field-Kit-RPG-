-- Simulated electrical budget, derived from existing facility IDs and jobs.
-- Per-level watts: standby, legacy batch, one simultaneous recipe slot.
-- Generator and rechargeable storage share the existing reservation model.
local P={defs={
 {45,180,0},{70,260,130},{45,260,150},{35,340,180},
 {35,180,130},{25,150,100},{60,520,300},{20,100,80},
 {20,90,80},{60,650,0},{45,100,90},{30,180,90},
 {35,320,220},{45,270,180},{20,130,130},{60,180,120},
 {80,450,260},{40,130,0},{35,250,180},{15,100,0},
 {55,300,140},{40,220,180},{25,130,100},{15,80,0},
 {90,650,350},{40,350,200},{55,340,200},{15,80,0},
},tiers={0,0,0},sampleSeconds=5,sampleCount=60}
function P.configure(recipes,gpus)
 local modules={};for _,r in pairs(recipes) do modules[r.module]=true end
 local maximum=0;local gpu=0
 for i,d in ipairs(P.defs) do maximum+=3*(d[1]+d[2])+(modules[i] and 9*d[3] or 0) end
 for _,g in ipairs(gpus) do gpu=math.max(gpu,g[6]) end
 P.maximum=maximum+12*gpu
 local cap=math.ceil(P.maximum*1.15/5000)*5000
 P.tiers={math.ceil(cap*.35/5000)*5000,math.ceil(cap*.7/5000)*5000,cap}
end
-- Rechargeable storage uses the same up-front energy reservation as existing
-- batches/crafting/mining. One fuel canister charges two energy units.
P.batterySlots=10;P.batteryUnits=5;P.batteryPrice=2500;P.chargeRate=2
function P.bank(p)return p and p.powerBank or {count=0,charge=0,enabled=true} end
function P.bankCapacity(p)return P.bank(p).count*P.batteryUnits end
function P.generator(p)return p and (not p.industry or p.industry.power) and p.hideout and p.hideout[1]~=nil end
function P.prepaid(p)
 for _,q in pairs(p and p.hideout or {}) do if q.left>0 then return true end end
 local a=p and p.industry
 if a then
  if a.run and a.left>0 then return true end
  for _,j in pairs(a.jobs) do if j.left>0 and not j.pause then return true end end
 end
 return false
end
function P.source(p)
 if P.generator(p) then return "GENERATOR" end
 local b=P.bank(p)
 if b.enabled and b.count>0 and (b.charge>0 or P.prepaid(p)) then return "BATTERY" end
 return "OFF"
end
function P.availableEnergy(p)
 local source=P.source(p)
 return source=="GENERATOR" and (p.hideoutFuel or 0) or source=="BATTERY" and P.bank(p).charge or 0
end
function P.reserve(p,units)
 if units<0 or P.availableEnergy(p)<units or P.source(p)=="OFF" then return false end
 if P.source(p)=="GENERATOR" then p.hideoutFuel=(p.hideoutFuel or 0)-units
 else p.powerBank.charge=p.powerBank.charge-units end
 return true
end
function P.buyBattery(p,B)
 if not p or p.pending or not p.hideout or not p.hideout[1] then return nil,"Build Power plant first" end
 local b=P.bank(p);if b.count>=P.batterySlots then return nil,"Battery bank full" end
 local n=B.copy(p);n.powerBank={count=b.count+1,charge=b.charge,enabled=b.enabled}
 return n,P.batteryPrice
end
function P.charge(p,B,all)
 local b=P.bank(p)
 if not p or p.pending or not P.generator(p) then return nil,"Switch generator on to charge batteries" end
 local space=P.bankCapacity(p)-b.charge
 if b.count==0 or space<=0 then return nil,"No installed batteries or bank full" end
 -- Fuel is whole canisters. A partially filled last unit still costs one.
 local fuel=math.min(all and math.ceil(space/P.chargeRate) or 1,p.hideoutFuel or 0)
 if fuel<=0 then return nil,"Not enough generator fuel" end
 local n=B.copy(p);n.hideoutFuel=n.hideoutFuel-fuel
 n.powerBank.charge=math.min(P.bankCapacity(p),b.charge+fuel*P.chargeRate)
 return n,n.powerBank.charge-b.charge
end
function P.toggleBackup(p,B)
 if not p or p.pending or P.bank(p).count==0 then return nil,"Install a battery first" end
 local n=B.copy(p);n.powerBank.enabled=not n.powerBank.enabled;return n
end
function P.validBank(p)
 local b=p.powerBank;if not b then return true end
 return p.hideout and p.hideout[1] and type(b.count)=="number" and b.count==math.floor(b.count) and b.count>=1 and b.count<=P.batterySlots and type(b.charge)=="number" and b.charge==math.floor(b.charge) and b.charge>=0 and b.charge<=b.count*P.batteryUnits and type(b.enabled)=="boolean"
end
function P.snapshot(p,gpuWatts)
 local a=p and p.industry;local h=p and p.hideout or {}
 local level=h[1] and h[1].level or 0
 local capacity=P.tiers[level] or 0
 local source=P.source(p)
 local on=capacity>0 and source~="OFF"
 local rows,standby,batch,craft,mining={},0,0,0,0
 for i,d in ipairs(P.defs) do
  local q=h[i];local l=q and q.level or 0
  local s=d[1]*l;local b=q and q.left>0 and d[2]*l or 0
  rows[i]={level=l,standby=s,batch=b,craft=0,mining=0,slots=0,demand=s+b}
  standby+=s;batch+=b
 end
 for key,j in pairs(a and a.jobs or {}) do
  local i=math.floor(key/10);local r=rows[i]
  if r and r.level>0 and j.left>0 and not j.pause then
   local w=P.defs[i][3]*r.level;r.craft+=w;r.demand+=w;r.slots+=1;craft+=w
  end
 end
 if a and a.run and a.left>0 and rows[18].level>0 then mining=gpuWatts or 0 end
 rows[18].mining=mining;rows[18].demand+=mining
 local demand=standby+batch+craft+mining
 local used=on and demand or 0
 for _,r in ipairs(rows) do r.used=on and r.demand or 0 end
 return {on=on,source=source,capacity=capacity,demand=demand,used=used,available=on and math.max(0,capacity-used) or 0,percent=capacity>0 and used/capacity or 0,overload=demand>capacity,rows=rows,standby=standby,batch=batch,craft=craft,mining=mining}
end
function P.canStart(p,gpuWatts,extra)
 local g=P.snapshot(p,gpuWatts)
 return g.demand+(extra or 0)<=g.capacity
end
function P.color(f)
 return f>1 and {.98,.32,.32,1} or f>=.85 and {.98,.69,.31,1} or {.40,.83,.61,1}
end
function P.sample(history,g)
 history[#history+1]={used=g.used,capacity=g.capacity,percent=g.percent}
 if #history>P.sampleCount then table.remove(history,1) end
end
return P

-- Industrial expansion: data-only recipes, shared backpack journal, one scheduler.
local P=require("@/fieldkit_powergrid")
local Toggle=require("@/fieldkit_toggle_ui")
local I={cycle=600,rate=450,maxEarn=1000000000000,fuelWatts=1800}
-- Stable IDs. Prices are manufacturer launch US MSRPs; rates and watts are
-- fictional in-game simulations, not real Bitcoin mining benchmarks.
-- index, item ID, name, short name, price, MH/s, simulated watts, grams, family
I.gpus={
 {"ind_gpu","Graphics card (Legacy)","Legacy",449,60,140,450,"Legacy"},
 {"ind_gpu_amd_xtx","AMD Radeon RX 7900 XTX","7900 XTX",999,128,250,1850,"AMD"},
 {"ind_gpu_amd_xt","AMD Radeon RX 7900 XT","7900 XT",899,112,225,1550,"AMD"},
 {"ind_gpu_amd_rdna_xt","AMD Radeon RX 9070 XT","9070 XT",599,100,190,1450,"AMD"},
 {"ind_gpu_amd_rdna","AMD Radeon RX 9070","9070",549,86,160,1300,"AMD"},
 {"ind_gpu_amd_mid","AMD Radeon RX 9060 XT 16GB","9060 XT",349,62,115,850,"AMD"},
 {"ind_gpu_intel_arc","Intel Arc B580","B580",249,50,110,950,"Intel"},
 {"ind_gpu_nv_flagship","NVIDIA GeForce RTX 5090","5090",1999,224,440,2200,"NVIDIA"},
 {"ind_gpu_nv_high","NVIDIA GeForce RTX 5080","5080",999,142,275,1950,"NVIDIA"},
 {"ind_gpu_nv_ti","NVIDIA GeForce RTX 5070 Ti","5070 Ti",749,122,225,1500,"NVIDIA"},
 {"ind_gpu_nv_mid","NVIDIA GeForce RTX 5070","5070",549,88,165,1200,"NVIDIA"},
 {"ind_gpu_nv_entry","NVIDIA GeForce RTX 5060 Ti 16GB","5060 Ti",429,68,125,1000,"NVIDIA"},
}
I.gpuColors={Legacy={.65,.69,.71,1},AMD={.96,.36,.32,1},Intel={.33,.73,1,1},NVIDIA={.58,.88,.26,1}}
function I.reward(hash)return math.floor(hash*I.rate/60) end
function I.fuel(watts)return math.max(0,math.ceil(watts/I.fuelWatts)) end
I.maxCycle=0;for _,g in ipairs(I.gpus) do I.maxCycle=math.max(I.maxCycle,12*I.reward(g[5])) end
local function int(v,a,b)return type(v)=="number" and v==math.floor(v) and v>=a and v<=b end
local function level(p,i)local q=p and p.hideout and p.hideout[i];return q and q.level or 0 end
local materials={
 {"scrap","Scrap metal",100,80,100},{"polymer","Polymer",60,60,100},{"parts","Weapon parts",120,250,100},
 {"precision","Precision components",80,600,100},{"frame","Weapon frame",380,900,30},{"electronics","Electronic components",80,250,100},
 {"circuit","Circuit board",100,500,50},{"gpu",I.gpus[1][2],450,I.gpus[1][4],12},{"wire","Copper wire",50,60,100},
 {"fabric","Fabric roll",90,40,100},{"medical","Medical components",60,90,100},{"chemical","Chemical compounds",120,120,100},
 {"mechanical","Mechanical parts",180,120,100},{"alloy","Advanced alloy",140,800,50}
}
I.materials=materials
I.blueprints={{"Common",400},{"Uncommon",1200},{"Rare",3500},{"Epic",0},{"Legendary",0},{"Ascended",0}}
function I.bpId(i)return "ind_bp_"..string.lower(I.blueprints[i][1]) end
local rarityColors={{.72,.76,.74,1},{.37,.85,.48,1},{.33,.66,1,1},{.72,.44,.98,1},{1,.76,.27,1},{.94,.38,.54,1}}
function I.register(B)
 for _,d in ipairs(materials) do
  B.supplies[#B.supplies+1]={id="ind_"..d[1],label=d[2],kind="misc",weight=d[3],price=d[4],sell=math.floor(d[4]*.4),max=d[5],heal=0,art=d[1]=="gpu" and "ind_gpu_icon_legacy" or "rare_kit",industrial=true,category=d[1]=="gpu" and "Graphics cards" or nil,gpu=d[1]=="gpu" and 1 or nil,detail=d[1]=="gpu" and "Legacy GPU / 60 MH/s / 140 W simulated" or "Base of Operations crafting material"}
 end
 for i=2,#I.gpus do
  local d=I.gpus[i]
  B.supplies[#B.supplies+1]={id=d[1],label=d[2],kind="misc",category="Graphics cards",weight=d[7],price=d[4],sell=math.floor(d[4]*.4),max=12,heal=0,art="ind_gpu_icon_"..({AMD="amd",Intel="intel",NVIDIA="nv"})[d[8]],industrial=true,gpu=i,detail=d[5].." MH/s / "..d[6].." W simulated"}
 end
 for i,d in ipairs(I.blueprints) do
  B.supplies[#B.supplies+1]={id=I.bpId(i),label=d[1].." production blueprint",kind="misc",weight=20,price=d[2],sell=math.max(100,math.floor(d[2]*.25)),max=10,heal=0,lootOnly=d[2]==0,industrial=true,art="collectable",detail="Learn permanently in Base of Operations > Industry > Blueprints"}
 end
end
-- Stable numeric IDs, never reorder. Inputs are inventory quantities, not native hashes.
I.recipes={}
local function r(id,m,l,bp,seconds,fuel,out,qty,inputs,weapon)
 I.recipes[id]={id=id,module=m,level=l,bp=bp,seconds=seconds,fuel=fuel,out=out,qty=qty,inputs=inputs,weapon=weapon}
end
r(1,7,1,1,300,1,nil,1,{{"ind_parts",5},{"ind_frame",1},{"ind_scrap",4}},1)
r(2,7,2,2,480,2,nil,1,{{"ind_parts",12},{"ind_frame",1},{"ind_precision",3},{"ind_electronics",2}},3)
r(3,7,3,3,600,3,nil,1,{{"ind_parts",16},{"ind_frame",1},{"ind_precision",6},{"ind_alloy",3}},5)
r(4,7,3,5,900,4,nil,1,{{"ind_parts",25},{"ind_frame",2},{"ind_precision",10},{"ind_alloy",6},{"rare_kit",1}},6)
r(5,7,3,6,900,4,nil,1,{{"ind_parts",24},{"ind_frame",2},{"ind_alloy",6},{"lazarus_mutation",2}},6)
r(10,19,1,0,120,1,"ind_parts",4,{{"ind_scrap",6},{"ind_mechanical",2}})
r(11,19,1,0,120,1,"ind_mechanical",4,{{"ind_scrap",5}})
r(12,19,2,2,180,1,"ind_precision",3,{{"ind_parts",4},{"ind_mechanical",3}})
r(13,7,1,1,150,1,"ind_frame",1,{{"ind_scrap",5},{"ind_polymer",2}})
r(14,7,2,2,180,1,"ind_circuit",2,{{"ind_wire",3},{"ind_electronics",3}})
r(15,13,1,0,150,1,"ammo_cache",5,{{"ind_scrap",3},{"ind_chemical",2}})
r(16,13,3,4,300,2,"rare_kit",1,{{"ind_precision",3},{"ind_alloy",2},{"ind_parts",4}})
r(17,5,1,0,90,1,"bandage",5,{{"ind_fabric",2},{"ind_medical",1}})
r(18,5,1,0,90,1,"splint",3,{{"ind_polymer",2},{"ind_fabric",1}})
r(19,5,2,1,150,1,"tourniquet",3,{{"ind_fabric",2},{"ind_polymer",1}})
r(20,5,2,1,180,1,"medkit",3,{{"bandage",2},{"ind_medical",3}})
r(21,27,2,2,240,2,"blood_pack",2,{{"ind_medical",3},{"ind_chemical",1}})
r(22,27,2,2,300,2,"surgical_kit",2,{{"medkit",1},{"ind_precision",2},{"ind_medical",2}})
r(23,27,3,3,360,2,"prosthetic_kit",1,{{"ind_polymer",3},{"ind_precision",3},{"ind_mechanical",2}})
r(24,17,2,3,360,2,"lazarus_serum",1,{{"lazarus_tissue",3},{"ind_medical",2},{"ind_chemical",2}})
r(25,25,3,6,600,3,"lazarus_mutation",2,{{"lazarus_tissue",5},{"ind_chemical",4}})
r(26,3,1,0,120,1,"water",5,{{"ind_chemical",1}})
r(27,4,1,0,180,1,"ration",4,{{"snack",2},{"water",1}})
r(28,4,2,1,150,1,"electrolyte_gel",3,{{"water",2},{"ind_chemical",1}})
r(29,21,1,0,180,1,"rad_filter",3,{{"ind_fabric",3},{"ind_chemical",1},{"ind_polymer",2}})
r(30,26,2,2,240,2,"antidote",2,{{"lazarus_tissue",1},{"ind_chemical",3},{"water",1}})
r(31,16,2,2,300,1,"ind_bp_rare",1,{{"ind_circuit",2},{"ind_electronics",3},{"collectable",2}})
r(32,22,3,4,480,2,"ind_bp_ascended",1,{{"lazarus_mutation",3},{"ind_bp_legendary",1},{"ind_circuit",2}})
r(33,15,2,2,180,1,"ind_alloy",2,{{"ind_scrap",6},{"ind_chemical",2}})
r(34,11,1,0,150,1,"battery",4,{{"ind_wire",2},{"ind_electronics",1}})
r(35,8,1,0,120,1,"ind_fabric",4,{{"ind_polymer",2}})
r(36,12,1,0,120,1,"ind_medical",3,{{"ind_chemical",2},{"water",1}})
r(37,14,2,2,210,2,"ammo_cache",7,{{"ind_scrap",4},{"ind_chemical",3}})
r(38,2,1,0,180,1,"ind_polymer",4,{{"ind_scrap",2},{"ind_chemical",1}})
r(39,6,2,1,180,1,"ind_wire",5,{{"ind_scrap",3},{"ind_electronics",1}})
r(40,9,1,0,180,1,"snack",4,{{"ration",1}})
r(41,23,2,1,180,1,"electrolyte_gel",4,{{"water",2},{"snack",1}})
I.order={};for id in pairs(I.recipes) do I.order[#I.order+1]=id end;table.sort(I.order)
P.configure(I.recipes,I.gpus)
I.grid=P
function I.template(recipe,e)
 if not recipe or not recipe.weapon or not e or not int(e.hash,1,4294967295) then return false end
 if e.kind~="long" and e.kind~="side" then return false end
 if recipe.id==1 then return e.kind=="side" end
 if recipe.id==2 then return e.kind=="long" and (e.category=="rifles" or e.category=="smgs" or e.category=="shotguns") end
 return true
end
local function blank()return {power=true,run=false,gpus=0,models={},left=0,amount=0,stage=0,earned=0,serial=0,blueprints={},jobs={}} end
local function state(p)return p and p.industry or blank() end
I.state=state
local function ensure(p)if not p.industry then p.industry=blank() end;return p.industry end
function I.power(p)return P.source(p)~="OFF" end
function I.capacity(p)return level(p,18)*4 end
function I.count(p,i)
 local a=p and p.industry;if not a then return 0 end;local models=a.models or {}
 if i~=1 then return models[i] or 0 end
 local typed=0;for k,n in pairs(models) do typed=typed+n end
 return a.gpus-typed
end
function I.rig(p)
 local hash,watts=0,0
 for i,d in ipairs(I.gpus) do local n=I.count(p,i);hash=hash+n*d[5];watts=watts+n*d[6] end
 return hash,watts,I.reward(hash),I.fuel(watts)
end
function I.meter(p)
 local _,watts=I.rig(p);return P.snapshot(p,watts)
end
function I.admit(p,extra)
 local _,watts=I.rig(p);return P.canStart(p,watts,extra)
end
function I.status(p,grid)
 local a=state(p)
 if level(p,18)==0 then return "LOCKED" end
 if a.stage==2 then return "RECEIPT LOCKED" end
 if a.stage==1 then return "PAYOUT PENDING" end
 if not a.run or not I.power(p) or level(p,1)==0 then return "PAUSED" end
 if a.left>0 then return "MINING" end
 if a.gpus==0 then return "NO GPUs" end
 local _,watts,_,fuel=I.rig(p)
 if P.availableEnergy(p)<fuel then return P.source(p)=="BATTERY" and "BATTERY LOW" or "FUEL LOW" end
 if (grid and grid.demand+watts>grid.capacity) or (not grid and not I.admit(p,watts)) then return "POWER LIMIT" end
 return "READY"
end
function I.known(p,i)return i==0 or state(p).blueprints[i]==true end
function I.copy(p,n)
 if not p.industry then return end
 local a=table.clone(p.industry);a.blueprints=table.clone(a.blueprints);a.models=table.clone(a.models or {});a.jobs={}
 for k,j in pairs(p.industry.jobs) do a.jobs[k]=table.clone(j) end;n.industry=a
end
local function jobkey(m,s)return m*10+s end
function I.encode(p,lines)
 local a=p.industry;if not a then return end
 lines[#lines+1]=string.format("IP,%d,%d,%d,%d,%d,%d,%d,%d",a.power and 1 or 0,a.run and 1 or 0,a.gpus,a.left,a.amount,a.stage,a.earned,a.serial)
 for i=2,#I.gpus do local n=I.count(p,i);if n>0 then lines[#lines+1]="IG,"..i..","..n end end
 for i=1,#I.blueprints do if a.blueprints[i] then lines[#lines+1]="IB,"..i end end
 for m=1,28 do for s=1,3 do local j=a.jobs[jobkey(m,s)];if j then
  lines[#lines+1]=string.format("IJ,%d,%d,%d,%d,%d,%d,%d,%d,%d",m,s,j.recipe,j.qty,j.left,j.base,j.keep and 1 or 0,j.pause and 1 or 0,j.repeatJob and 1 or 0)
 end end end
end
function I.decode(p,line)
 if line:sub(1,3)=="IP," then
  local po,run,gpu,left,amt,stage,earned,serial=line:match("^IP,([01]),([01]),(%d+),(%d+),(%d+),(%d+),(%d+),(%d+)$")
  po,run,gpu,left,amt,stage,earned,serial=tonumber(po),tonumber(run),tonumber(gpu),tonumber(left),tonumber(amt),tonumber(stage),tonumber(earned),tonumber(serial)
  if p.industry or not po or not int(gpu,0,12) or not int(left,0,I.cycle) or not int(amt,0,I.maxCycle) or not int(stage,0,2) or not int(earned,0,I.maxEarn) or not int(serial,0,1000000000) then return false end
  if amt==0 and (left~=0 or stage~=0) or amt>0 and ((left>0 and stage~=0) or (left==0 and stage==0) or gpu==0) then return false end
  local a=blank();a.power=po==1;a.run=run==1;a.gpus=gpu;a.left=left;a.amount=amt;a.stage=stage;a.earned=earned;a.serial=serial;p.industry=a;return true
 end
 local a=p.industry;if not a then return false end
 if line:sub(1,3)=="IG," then
  local k,n=line:match("^IG,(%d+),(%d+)$");k,n=tonumber(k),tonumber(n)
  if not int(k,2,#I.gpus) or not int(n,1,12) or a.models[k] then return false end
  a.models[k]=n;return true
 end
 if line:sub(1,3)=="IB," then local i=tonumber(line:match("^IB,(%d+)$"));if not I.blueprints[i] or a.blueprints[i] then return false end;a.blueprints[i]=true;return true end
 local m,s,id,q,t,h,k,pau,rep=line:match("^IJ,(%d+),(%d+),(%d+),(%d+),(%d+),(%d+),([01]),([01]),([01])$")
 m,s,id,q,t,h,k,pau,rep=tonumber(m),tonumber(s),tonumber(id),tonumber(q),tonumber(t),tonumber(h),tonumber(k),tonumber(pau),tonumber(rep)
 local d=I.recipes[id];if not d or d.module~=m or not int(s,1,3) or not int(q,1,d.weapon and 1 or 5) or not int(t,0,d.seconds*q) or not int(h,0,4294967295) or (d.weapon and h==0 or not d.weapon and h~=0) or (d.weapon and rep==1) or (not d.weapon and k==1) then return false end
 local key=jobkey(m,s);if a.jobs[key] then return false end
 a.jobs[key]={recipe=id,qty=q,left=t,base=h,keep=k==1,pause=pau==1,repeatJob=rep==1};return true
end
function I.validate(p)
 local a=p.industry;if not a then return true end
 if not int(a.gpus,0,I.capacity(p)) or a.run and level(p,18)<1 or (a.amount>0 and a.gpus<1) then return false end
 local total=0;for k,n in pairs(a.models or {}) do
  if not int(k,2,#I.gpus) or not int(n,1,12) then return false end;total=total+n
 end
 if total>a.gpus then return false end
 local _,_,reward=I.rig(p)
 if a.amount>0 and a.amount~=reward then return false end
 for key,j in pairs(a.jobs) do local d=I.recipes[j.recipe];if not d or level(p,d.module)<d.level or key%10>level(p,d.module) or not I.known(p,d.bp) or level(p,1)<1 then return false end end
 return true
end
function I.quote(p,d,q)
 local l=level(p,d.module);local seconds=math.max(30,math.floor(d.seconds*q/(1+.3*math.max(0,l-1)+.1*math.max(0,level(p,1)-1))))
 local fuel=math.max(1,d.fuel-(level(p,20)>=2 and 1 or 0))*q
 return seconds,fuel
end
function I.learn(p,B,i)
 if not p or p.pending or not I.blueprints[i] or I.known(p,i) then return nil,"Blueprint already learned or unavailable" end
 local n=B.copy(p);if not B.take(n,"supply",I.bpId(i),1) then return nil,"Find or purchase a blueprint first" end
 ensure(n).blueprints[i]=true;return n
end
function I.gpu(p,B,install,i)
 i=i or 1;local d=I.gpus[i];if not d then return nil,"Invalid graphics card" end
 if not p or p.pending or level(p,18)<1 then return nil,"Build the Bitcoin Farm" end
 local a=state(p);if a.amount>0 then return nil,"Finish the current mining cycle first" end
 local n=B.copy(p);local t=ensure(n)
 if install then
  if t.gpus>=I.capacity(p) or not B.take(n,"supply",d[1],1) then return nil,"No GPU available or rack full" end
  t.gpus=t.gpus+1;if i>1 then t.models[i]=(t.models[i] or 0)+1 end
 else
  if I.count(p,i)==0 or not B.add(n,"supply",d[1],1) then return nil,"No GPU installed or backpack full" end
  t.gpus=t.gpus-1;if i>1 then local count=t.models[i]-1;t.models[i]=count>0 and count or nil end
 end
 return n
end
function I.start(p,B,id,q,base,keep,verify,repeatJob)
 local d=I.recipes[id]
 if not p or p.pending or not d or not int(q,1,d.weapon and 1 or 5) then return nil,"Invalid recipe or storage unavailable" end
 if level(p,1)<1 or not I.power(p) then return nil,"Generator power required" end
 if level(p,d.module)<d.level then return nil,"Facility level "..d.level.." required" end
 if not I.known(p,d.bp) then return nil,"Learn the "..I.blueprints[d.bp][1].." blueprint first" end
 if d.weapon and (not verify or not verify(d,base)) then return nil,"Weapon template is not verified" end
 local a=state(p);local slot
 for i=1,level(p,d.module) do if not a.jobs[jobkey(d.module,i)] then slot=i;break end end
 if not slot then return nil,"All facility production slots are occupied" end
 local seconds,fuel=I.quote(p,d,q)
 local n=B.copy(p);local t=ensure(n)
 if not P.reserve(n,fuel) then return nil,"Not enough generator fuel or battery charge" end
 for _,x in ipairs(d.inputs) do if not B.take(n,"supply",x[1],x[2]*q) then return nil,"Missing "..B.byId[x[1]].label end end
 t.jobs[jobkey(d.module,slot)]={recipe=id,qty=q,left=seconds,base=d.weapon and base or 0,keep=d.weapon and keep==true or false,pause=false,repeatJob=not d.weapon and repeatJob==true or false}
 if not I.admit(n) then return nil,"Generator capacity exceeded; upgrade Power plant" end
 return n
end
function I.collect(p,B,key,craft)
 local a=state(p);local j=a.jobs[key];if not p or p.pending or not j or j.left>0 then return nil,"Production is not ready" end
 local d=I.recipes[j.recipe];local n,identity
 if d.weapon then
  if not craft then return nil,"Weapon delivery unavailable" end
  n,identity=craft(p,j.base,d.weapon)
  if not n then return nil,identity end
 else
  n=B.copy(p)
  if not B.add(n,"supply",d.out,d.qty*j.qty) then return nil,"Backpack full; completed output retained" end
 end
 ensure(n).jobs[key]=nil
 if j.repeatJob then
  local again=I.start(n,B,j.recipe,j.qty,0,false,nil,true);if again then n=again end
 end
 return n,identity,j.keep
end
function I.salvage(p,B,h,protected)
 if not p or p.pending or not p.weaponLoot[h] or p.weaponLoot[h].state~="s" or (p.stashGuns and p.stashGuns[h]) or p.angelic[h] or p.demonic[h] or not protected or protected(h)~=false then return nil,"Equipped, favorite, ascended or unverified weapon protected" end
 local name=B.rarity(p,h):match("^%a+")
 local tier=({STOCK=1,ENHANCED=2,SPECIAL=3,ELITE=4,ASCENDANT=5,LEGENDARY=6})[name] or 1
 local n=B.exchangeGun(p,h,false);if not n then return nil,"Weapon unavailable" end
 if not B.add(n,"supply","ind_parts",tier+1) or not B.add(n,"supply","ind_scrap",2) or (tier>=3 and not B.add(n,"supply","ind_precision",tier-2)) or (tier>=5 and not B.add(n,"supply","ind_alloy",1)) then return nil,"Not enough backpack space; weapon retained" end
 return n
end
-- Add optional materials only while spare ordinary ground-cache capacity exists.
function I.drop(p,B,pos,seed,special,hunt)
 if #p.ground>=B.dropMax-2 then return p end
 local used=0;for _,g in ipairs(p.ground) do if not g.ammo and not (B.byId[g.id] and B.byId[g.id].research) then used=used+1 end end
 if used>=B.lootDropMax-2 then return p end
 local roll=math.abs(math.floor(seed or 0))%100
 local id,qty
 if hunt then id="ind_bp_legendary";qty=1
 elseif special=="boss" and roll<25 then id=roll<5 and "ind_gpu" or "ind_bp_epic";qty=1
 elseif special=="elite" and roll<12 then id="ind_bp_rare";qty=1
 elseif roll<2 then id="ind_gpu";qty=1
 elseif roll<5 then id="ind_bp_uncommon";qty=1
 elseif roll<28 then id="ind_"..materials[(roll%#materials)+1][1];qty=id=="ind_gpu" and 1 or 2
 end
 if not id then return p end
 return B.groundLoot(p,id,qty,pos.x,pos.y,pos.z) or p
end
function I.expedition(p,B,a)
 local id=({[1]="ind_scrap",[2]="ind_parts",[3]="ind_wire",[4]="ind_medical",[5]="ind_mechanical",[6]="ind_electronics",[7]="ind_bp_rare",[8]="ind_precision",[9]="ind_polymer",[10]="ind_alloy"})[a.kind]
 if a.kind==7 and a.seed%10==0 then id="ind_gpu" end
 if id then B.add(p,"supply",id,(id=="ind_gpu" or id:find("ind_bp",1,true)) and 1 or (a.level>=50 and 4 or 2)) end
end
function I.new(B,cb,H)
 local r={section=1,index=1,qty=1,keep=false,elapsed=0,wait=0,confirm=nil,history={},sampleTime=0,refillGrace=0}
 function r:bind(key)
  if self.key~=key then self.key=key;self.elapsed=0;self.wait=0;self.refillGrace=0;self.confirm=nil;self.index=1;self.section=1;self.scope=nil;self.history={};self.sampleTime=0;self.grid=nil;self.gridPack=nil end
 end
 function r:holdRefill() self.refillGrace=10 end
 function r:meter(p)
  if self.gridPack~=p or not self.grid then self.grid=I.meter(p);self.gridPack=p end
  return self.grid
 end
 function r:save(n,why)
  if not n then cb.notice(why or "Action refused");return false end
  if not cb.commit(n) then cb.notice("Save refused; no changes applied");return false end
  return true
 end
 function r:payout(p)
  local a=state(p);if a.stage~=1 or not cb.bank or not cb.credit or not cb.ready() then return end
  local before=cb.bank();if not int(before,0,2147483647) or before+a.amount>2147483647 or a.earned+a.amount>I.maxEarn then return end
  local n=B.copy(p);ensure(n).stage=2
  if not cb.commit(n) then return end
  local amount=a.amount;local after=cb.credit(amount);local read=cb.bank()
  local current=cb.get();if not current or state(current).stage~=2 or state(current).amount~=amount then return end
  n=B.copy(current);local t=ensure(n)
  if after==before+amount and read==after then
   t.earned=t.earned+amount;t.stage=0;t.amount=0;t.left=0
   if cb.commit(n) then cb.notice("Bitcoin Farm deposited $"..amount.." to BUCK ME") else cb.notice("Mining credit confirmed; receipt save uncertain. No repeat payout.") end
  elseif after==before and read==before then
   t.stage=1;cb.commit(n)
  else cb.notice("Mining receipt uncertain; automatic payouts locked") end
 end
 function r:tick(dt,key,allowed,pauseReservations)
  self:bind(key)
  local p=cb.get();if allowed and p then
   self.sampleTime+=math.max(0,math.min(dt,1))
   if self.sampleTime>=P.sampleSeconds then self.sampleTime%=P.sampleSeconds;self.grid=I.meter(p);self.gridPack=p;P.sample(self.history,self.grid) end
  end
  if not allowed or not p or not p.industry or p.pending then return end
  local a=state(p)
  self.wait=math.max(0,self.wait-math.max(0,math.min(dt,1)))
  self.refillGrace=math.max(0,self.refillGrace-math.max(0,math.min(dt,1)))
  if a.stage==1 and self.wait==0 then self.wait=15;self:payout(p);return end
  if not I.power(p) then return end
  if a.run and a.stage==0 and a.amount==0 and a.gpus>0 and level(p,18)>0 and P.availableEnergy(p)>=1 and self.wait==0 and self.refillGrace==0 and not pauseReservations then
   local _,watts,reward,fuel=I.rig(p)
   if level(p,1)>0 and P.availableEnergy(p)>=fuel and I.admit(p,watts) then
   local n=B.copy(p);local t=ensure(n);if not P.reserve(n,fuel) then return end;t.left=I.cycle;t.amount=reward
   self.wait=1;if not cb.commit(n) then return end;cb.notice("Bitcoin Farm reserved "..fuel.." energy for its next cycle");p=cb.get();if not p then return end;a=state(p)
   else self.wait=5 end
  end
  local soon=a.run and a.left>0 and a.left or nil
  for _,j in pairs(a.jobs) do if j.left>0 and not j.pause then soon=math.min(soon or j.left,j.left) end end
  local work=0
  if soon then
   self.elapsed=math.min(30,self.elapsed+math.max(0,math.min(dt,1)));work=math.floor(self.elapsed)
   if work>=math.min(15,soon) then
    local n=B.copy(p);local t=ensure(n)
    if t.run and t.left>0 then t.left=math.max(0,t.left-work);if t.left==0 then t.stage=1 end end
    for _,j in pairs(t.jobs) do if j.left>0 and not j.pause then j.left=math.max(0,j.left-work) end end
    if cb.commit(n) then self.elapsed=self.elapsed-work;p=cb.get();if not p then return end;a=state(p) end
   end
  else self.elapsed=0 end
  if self.wait==0 and self.refillGrace==0 and not pauseReservations then
   for key,j in pairs(a.jobs) do if j.repeatJob and not j.pause and j.left==0 then
    self.wait=2;local n=I.collect(p,B,key,cb.craft);if n then local used=(p.hideoutFuel or 0)-(n.hideoutFuel or 0);if cb.commit(n) and used>0 then cb.notice("Auto-production reserved "..used.." fuel") end end;break
   end end
  end
 end
 local tabs={"BITCOIN FARM","RECIPES","PRODUCTION QUEUE","BLUEPRINTS","DISMANTLE","MODULE BATCHES","POWER GRID"}
 function r:openStation(i)
  self.scope=i;self.section=i==18 and 1 or i==1 and 7 or 6;self.index=1;self.qty=1;self.confirm=nil
  if i and i~=18 then for _,d in pairs(I.recipes) do if d.module==i then self.section=2;break end end end
 end
 function r:overview()
  self.scope=nil;self.section=1;self.index=1;self.qty=1;self.confirm=nil
 end
 local function refillRow(self,p)
  local units,cost=H.refillQuote(p,B,cb.fuelPrice)
  local account=self.confirm and self.refillAccount or "Wallet"
  return {account=account,label="BUY REFILL",sub=units and "$"..cost or (H.tank(p)==H.tankMax and "FULL" or "LOCKED"),paidRefill=true,units=units,cost=units and cost or nil}
 end
 function r:rows(p)
  local a=state(p);local rows={}
  if self.section==1 then
   rows={{label="Generator switch",sub=a.power and "ON" or "OFF"},{label="Automatic mining",sub=a.run and "ON" or "OFF"},{label="Dismiss uncertain receipt",sub=a.stage==2 and "LOCKED" or "—"}}
   if H then
    rows[#rows+1]={label="Insert 1 fuel",sub=tostring(p and p.supplies.hideout_fuel or 0),refuel=1}
    rows[#rows+1]={label="Insert all fuel",sub=(p and p.hideoutFuel or 0).." / "..H.tankMax,refuel=H.tankMax}
    rows[#rows+1]=refillRow(self,p)
   end
   for i,d in ipairs(I.gpus) do
    rows[#rows+1]={label=d[2],sub=(p and p.supplies[d[1]] or 0).." / "..I.count(p,i),gpu=i}
   end
  elseif self.section==2 then
   local pool=cb.pool and cb.pool() or {}
   for _,id in ipairs(I.order) do local d=I.recipes[id]
    if not self.scope or d.module==self.scope then
    if d.weapon then for _,e in ipairs(pool) do if I.template(d,e) then rows[#rows+1]={label=e.label or "Firearm",sub=({"STOCK","ENHANCED","SPECIAL","ELITE","ASCENDANT","LEGENDARY"})[d.weapon],d=d,base=e.hash} end end
    else rows[#rows+1]={label=B.byId[d.out].label,sub="x"..d.qty,d=d,base=0} end
    end
   end
  elseif self.section==3 then
   for k,j in pairs(a.jobs) do local d=I.recipes[j.recipe];if not self.scope or self.scope==d.module then local e=j.base>0 and cb.lookup and cb.lookup(j.base)
    rows[#rows+1]={label=e and e.label or d.out and B.byId[d.out].label or "Crafted weapon",sub=j.left==0 and "READY" or j.pause and "PAUSED" or j.left.."s",key=k,j=j,d=d}
   end end;table.sort(rows,function(a,b)return a.key<b.key end)
  elseif self.section==4 then
   for i,d in ipairs(I.blueprints) do rows[i]={label=d[1].." blueprint",sub=I.known(p,i) and "LEARNED" or "Owned: "..(p and p.supplies[I.bpId(i)] or 0),bp=i} end
  elseif self.section==6 then
   if H then for i,d in ipairs(H.defs) do if not self.scope or self.scope==i then
    local q=p and p.hideout and p.hideout[i];local l=level(p,i)
    rows[#rows+1]={label=d[1],sub=l==0 and "LOCKED" or q.output>0 and (q.left==0 and "READY" or q.left.."s") or "LV "..l,facility=i}
   end end end
  elseif self.section==7 then
   if H then
    rows[1]=refillRow(self,p);local g=self:meter(p);local b=P.bank(p)
    rows[#rows+1]={label="Generator switch",sub=P.generator(p) and "ON" or "OFF",powerAction="generator"}
    rows[#rows+1]={label="Battery expansion",sub=b.count.." / "..P.batterySlots,powerAction="buy"}
    rows[#rows+1]={label="Charge batteries",sub=b.charge.." / "..P.bankCapacity(p),powerAction="charge"}
    rows[#rows+1]={label="Battery backup",sub=b.enabled and "ON" or "OFF",powerAction="backup"}
    for i,d in ipairs(H.defs) do local v=g.rows[i];rows[#rows+1]={label=d[1],sub=v.level==0 and "LOCKED" or v.used.." W",facility=i} end
   end
  else
   for h,g in pairs(p and p.weaponLoot or {}) do if g.state=="s" and not (p.stashGuns and p.stashGuns[h]) then local e=cb.lookup and cb.lookup(g.base);rows[#rows+1]={label=e and e.label or "Trade weapon",sub=B.rarity(p,h),hash=h} end end
   table.sort(rows,function(a,b)return a.hash<b.hash end)
  end
  return rows
 end
 function r:input(X)
  local b=X.bind;local p=cb.get();if not p then return end
  local move=b("left") and -1 or b("right") and 1 or 0
  if move~=0 then self.section=(self.section-1+move)%#tabs+1;self.index=1;self.confirm=nil;self.qty=1;return end
  local rows=self:rows(p);self.index=math.clamp(self.index,1,math.max(1,#rows))
  local step=b("up") and -1 or b("down") and 1 or b("pageup") and -8 or b("pagedown") and 8 or 0
  if step~=0 then self.index=math.clamp(self.index+step,1,math.max(1,#rows));self.confirm=nil;return end
  local row=rows[self.index];if not row then return end
  local confirm,context,remove=b("confirm"),b("context"),b("remove")
  if not (confirm or context or remove) then return end
  if self.section==7 and not row.paidRefill and not row.powerAction then return end
  if not cb.ready() then return end
  if row.paidRefill then if confirm or context then H.confirmRefill(self,p,B,cb) end;return end
  local n,why;local a=state(p)
  if self.section==7 and row.powerAction then
   if not confirm then return end
   if row.powerAction=="generator" then
    if level(p,1)<1 then cb.notice("Build Power plant first");return end
    n=B.copy(p);ensure(n).power=not a.power
   elseif row.powerAction=="buy" then
    local cost;n,cost=P.buyBattery(p,B)
    if not n then self.confirm=nil;cb.notice(cost);return end
    local token="battery:"..P.bank(p).count
    if self.confirm~=token then self.confirm=token;cb.notice("Confirm battery expansion $"..cost);return end
    self.confirm=nil;if cb.purchase then cb.purchase(n,cost,"Battery expansion") end;return
   elseif row.powerAction=="charge" then n,why=P.charge(p,B,true)
   elseif row.powerAction=="backup" then n,why=P.toggleBackup(p,B) end
  elseif self.section==1 then
   if row.gpu then
    if confirm or remove then n,why=I.gpu(p,B,confirm and not remove,row.gpu) end
   elseif row.refuel and confirm and H then n,why=H.refuel(p,B,row.refuel)
   elseif not confirm then return
   elseif self.index==1 then if level(p,1)<1 then cb.notice("Build Power plant first");return end;n=B.copy(p);ensure(n).power=not a.power
   elseif self.index==2 then if level(p,18)<1 then cb.notice("Build Bitcoin Farm first");return end;n=B.copy(p);ensure(n).run=not a.run;if not a.run and a.left>0 and not I.admit(n) then n=nil;why="Generator capacity exceeded; upgrade Power plant" end
   elseif self.index==3 and a.stage==2 then
    if self.confirm~="receipt" then self.confirm="receipt";cb.notice("Confirm dismissing uncertain receipt without another payment");return end
    n=B.copy(p);local t=ensure(n);t.stage=0;t.amount=0;t.left=0;t.run=false
   end
  elseif self.section==2 then
   if context then if row.d.weapon then self.keep=not self.keep else self.qty=self.qty%5+1 end;self.confirm=nil;return end
   if not confirm then return end
   local d=row.d;local token=d.id..":"..row.base..":"..self.qty..":"..tostring(self.keep)
   if self.confirm~=token then self.confirm=token;cb.notice("Confirm recipe and material reservation");return end
   n,why=I.start(p,B,d.id,d.weapon and 1 or self.qty,row.base,self.keep,cb.verify,false)
  elseif self.section==3 then
   if context or remove then n=B.copy(p);local j=ensure(n).jobs[row.key]
    if context then j.pause=not j.pause;if j.left>0 and not j.pause and not I.admit(n) then n=nil;why="Generator capacity exceeded; upgrade Power plant" end elseif not row.d.weapon then j.repeatJob=not j.repeatJob else n=nil;why="Automatic repeat is supply-only" end
   elseif confirm then
    local id,keep;n,id,keep=I.collect(p,B,row.key,cb.craft)
    if not n then cb.notice(id);return end
    if self:save(n) then
     cb.notice("Production collected")
     if keep and id and cb.keep then cb.keep(id) end
    end
    self.confirm=nil;return
   end
  elseif self.section==4 and confirm then n,why=I.learn(p,B,row.bp)
  elseif self.section==6 and H then
   local i=row.facility;local q=p.hideout and p.hideout[i]
   if context or confirm and (level(p,i)==0 or self.confirm=="module:"..i) then
    local nextPack,cost=H.upgrade(p,B,i)
    if not nextPack then cb.notice(cost);self.confirm=nil;return end
    if self.confirm~="module:"..i then self.confirm="module:"..i;cb.notice("Confirm facility upgrade $"..cost);return end
    self.confirm=nil;if cb.purchase then cb.purchase(nextPack,cost,H.defs[i][1].." Lv "..(level(p,i)+1)) end;return
   elseif confirm then
    if q and q.output>0 then n,why=H.claim(p,B,i) else n,why=H.start(p,B,i) end
   end
  elseif self.section==5 and confirm then
   if self.confirm~=row.hash then self.confirm=row.hash;cb.notice("Confirm dismantling this trade weapon");return end
   n,why=I.salvage(p,B,row.hash,cb.protected)
  end
  self.confirm=nil;if n then if self:save(n) then cb.notice("Base of Operations updated") end elseif why then cb.notice(why) end
 end
 function r:draw(rect,txt,pal,lang,fit,thumb)
  local p=cb.get();local a=state(p);local rows=self:rows(p);self.index=math.clamp(self.index,1,math.max(1,#rows))
  local function label(x,y,s,z,col,w,align)txt(x,y,s,fit and fit(s,lang,z,w or 650) or z,col,true,align or 0) end
  rect(60,70,1480,790,pal.background,8);rect(60,70,1480,4,pal.accent,2)
  label(92,91,self.scope and H and ("FIELDKIT / "..H.defs[self.scope][1]) or "FIELDKIT / INDUSTRY",27,pal.accent,810)
  label(1507,97,P.source(p).."  |  FUEL "..(p and p.hideoutFuel or 0).." / 50",16,pal.accent,560,2)
  for i,t in ipairs(tabs) do local x=92+(i-1)*203;rect(x,140,195,43,i==self.section and pal.selected or pal.card,5);label(x+97.5,152,t,14,i==self.section and pal.accent or pal.text,185,1) end
  local first=math.max(1,math.min(self.index-4,#rows-8))
  for i=first,math.min(#rows,first+8) do local v=rows[i];local y=199+(i-first)*63;rect(92,y,645,56,i==self.index and pal.selected or pal.card,5)
   if thumb and v.base and v.base>0 then thumb({type="weapon",hash=v.base,kind="long"},100,y+6,44,pal.accent) end
   if v.gpu then
    local g=I.gpus[v.gpu];rect(103,y+7,4,42,I.gpuColors[g[8]],2)
    if thumb then thumb({id=g[1],kind="misc"},114,y+4,47,I.gpuColors[g[8]]) end
    label(167,y+6,v.label,17,pal.text,400)
    label(167,y+32,g[5].." MH/s  |  "..g[6].." W  |  $"..g[4],13,pal.muted,400)
   else label(v.base and v.base>0 and 152 or 108,y+9,v.label,18,pal.text,430) end
   if v.sub=="ON" or v.sub=="OFF" then Toggle.draw(rect,txt,596,y+11,125,34,v.sub=="ON",lang,fit)
   else label(721,y+15,v.sub or "",14,pal.accent,150,2) end
  end
  rect(756,199,751,567,pal.panel,7)
  local row=rows[self.index]
  if self.section==7 then
   local g=self:meter(p);local color=P.color(g.percent)
   label(780,214,"POWER GRID: "..level(p,1),23,pal.accent,695)
   label(780,243,g.on and (g.overload and "OVERLOAD — EXISTING WORK CONTINUES" or g.source) or "POWER OFF",13,g.overload and pal.warning or pal.muted,695)
   for k,v in ipairs({{"GENERATOR CAPACITY",g.capacity.." W"},{"TOTAL DEMAND",g.demand.." W"},{"AVAILABLE POWER",g.available.." W"}}) do
    local x=780+(k-1)*234;rect(x,265,225,65,pal.dark,4)
    label(x+12,274,v[1],12,pal.muted,201);label(x+12,298,v[2],21,k==2 and color or pal.accent,201)
   end
   label(780,342,"UTILIZATION: "..math.floor(g.percent*100+.5).."%   |   "..g.used.." W",16,color,695)
   rect(780,367,700,12,pal.dark,3);rect(780,367,700*math.clamp(g.percent,0,1),12,color,3)
   label(780,392,"POWER HISTORY / LAST 5 MINUTES",14,pal.muted,690)
   local gx,gy,gw,gh=820,420,658,122
   rect(gx,gy,gw,gh,pal.dark,3)
   for k=0,2 do local y=gy+k*gh/2;rect(gx,y,gw,1,pal.border);label(gx-8,y-5,(100-k*50).."%",10,pal.muted,40,2) end
   local bar=gw/P.sampleCount
   for j,v in ipairs(self.history) do local height=math.max(1,gh*math.clamp(v.percent,0,1));rect(gx+(P.sampleCount-#self.history+j-1)*bar,gy+gh-height,bar-1,height,P.color(v.percent)) end
   if #self.history==0 then label(gx+gw/2,gy+54,"COLLECTING LIVE SAMPLES",14,pal.muted,gw-20,1) end
   label(780,550,"STANDBY: "..g.standby.." W",14,pal.text,340)
   label(1132,550,"BATCHES: "..g.batch.." W",14,pal.text,345)
   label(780,572,"CRAFTING: "..g.craft.." W",14,pal.text,340)
   label(1132,572,"MINING: "..g.mining.." W",14,pal.text,345)
   if row and row.paidRefill then
    rect(780,602,700,84,pal.dark,4)
    label(792,609,row.units and (self.confirm==H.refillToken(row.units,row.cost,row.account) and "CONFIRM REFILL" or "BUY REFILL") or row.sub,18,pal.accent,670)
    label(792,637,"FUEL: "..H.tank(p).." / "..H.tankMax,15,pal.text,670)
    label(792,659,row.units and ("+"..row.units.." → "..H.tankMax.."/"..H.tankMax.." / $"..row.cost.."  |  "..row.account) or "GENERATOR TANK",14,pal.muted,670)
   elseif row and row.powerAction then
    local b=P.bank(p);local cap=P.bankCapacity(p)
    rect(780,602,700,84,pal.dark,4)
    label(792,609,row.label.."  |  "..b.count.."/"..P.batterySlots.."  |  "..b.charge.."/"..cap.." ENERGY",17,pal.accent,670)
    for j=1,P.batterySlots do
     local x=792+(j-1)*67;rect(x,635,62,15,j<=b.count and pal.card or pal.dark,2)
     local q=math.clamp((b.charge-(j-1)*P.batteryUnits)/P.batteryUnits,0,1)
     if q>0 then rect(x,635,62*q,15,pal.accent,2) end
    end
    label(792,659,row.powerAction=="buy" and (self.confirm=="battery:"..b.count and "CONFIRM BATTERY / $"..P.batteryPrice or "BUY BATTERY / $"..P.batteryPrice) or row.powerAction=="charge" and "CHARGE FROM FUEL / 2 ENERGY PER CANISTER" or row.powerAction=="backup" and "AUTO SWITCH WHEN GENERATOR OFF" or "TOGGLE GENERATOR / BATTERY BACKUP",13,pal.muted,670)
   elseif row and row.facility then local v=g.rows[row.facility];local d=P.defs[row.facility]
    rect(780,602,700,84,pal.dark,4)
    label(792,609,row.label.."  /  "..v.used.." W",17,pal.accent,670)
    label(792,637,"STANDBY  "..v.standby.." W  |  BATCH  "..v.batch.." W  |  CRAFTING  "..v.craft.." W",13,pal.text,670)
    label(792,659,row.facility==18 and "MINING  "..v.mining.." W" or "ADDITIONAL BATCH  "..d[2]*v.level.." W  |  PER RECIPE SLOT  "..d[3]*v.level.." W",12,pal.muted,670)
   end
   label(780,699,"LV 1  "..P.tiers[1].." W   /   LV 2  "..P.tiers[2].." W   /   LV 3  "..P.tiers[3].." W",14,pal.text,695)
   label(780,724,"BATTERIES  "..P.bank(p).count.."/"..P.batterySlots.."  |  CHARGE "..P.bank(p).charge.."/"..P.bankCapacity(p).."  |  "..g.source,13,pal.muted,695)
  elseif self.section==1 then
   local hash,watts,reward,fuel=I.rig(p);local status=I.status(p,self:meter(p));if status=="READY" and self.refillGrace>0 then status="REFILL GRACE" end;local capacity=I.capacity(p);local fuelCost=B.byId.hideout_fuel.price
   label(780,216,"BITCOIN FARM  /  LEVEL "..level(p,18),24,pal.accent,460)
   label(780,241,"SIMULATED MINING",11,pal.muted,460)
   label(1480,222,status,15,status=="MINING" and pal.accent or pal.muted,225,2)
   for k,v in ipairs({{"HASH RATE",hash.." MH/s"},{"POWER DRAW",watts.." W"},{"ENERGY / CYCLE",fuel.." UNITS"}}) do
    local x=780+(k-1)*234
    rect(x,257,225,57,pal.dark,5)
    label(x+12,264,v[1],12,pal.muted,203)
    label(x+12,285,v[2],19,pal.accent,203)
   end
   label(780,326,"INSTALLED GPUs  "..a.gpus.." / "..capacity,16,pal.text,690)
   local slot=0
   for i,g in ipairs(I.gpus) do for k=1,I.count(p,i) do
    slot+=1;local x=780+(slot-1)%6*117;local y=350+math.floor((slot-1)/6)*53
    rect(x,y,108,46,pal.dark,4);rect(x+4,y+4,100,3,I.gpuColors[g[8]],2)
    label(x+54,y+10,g[3],14,I.gpuColors[g[8]],102,1)
    label(x+54,y+28,g[5].." MH/s",11,pal.muted,102,1)
   end end
   for i=slot+1,12 do local x=780+(i-1)%6*117;local y=350+math.floor((i-1)/6)*53
    rect(x,y,108,46,pal.dark,4);label(x+54,y+15,i<=capacity and "EMPTY" or "LOCKED",12,pal.muted,101,1)
   end
   label(780,463,"PROJECTED GROSS / HOUR",13,pal.muted,340)
   label(780,483,"$"..reward*6,27,pal.accent,335)
   label(1132,463,"EST. NET / HOUR",13,pal.muted,345)
   label(1132,483,a.gpus>0 and "$"..(reward-fuel*fuelCost)*6 or "$0",24,pal.text,345)
   label(780,524,"NEXT BUCK ME CREDIT   $"..a.amount,17,pal.text,695)
   rect(780,550,700,8,pal.dark,3);if a.amount>0 then rect(780,550,700*(1-a.left/I.cycle),8,pal.accent,3) end
   label(780,567,a.stage==2 and "RECEIPT LOCKED — CHECK BUCK ME" or a.stage==1 and "PAYOUT PENDING" or a.left>0 and status.."  "..a.left.."s" or status.."  /  10 MIN CYCLE",15,pal.muted,690)
   label(780,594,"CONFIRMED LIFETIME DEPOSITS  $"..a.earned,17,pal.accent,690)
   rect(780,625,700,118,pal.dark,5)
   if row and row.paidRefill then
    label(792,634,row.units and (self.confirm==H.refillToken(row.units,row.cost,row.account) and "CONFIRM REFILL" or "BUY REFILL") or row.sub,18,pal.accent,675)
    label(792,660,"FUEL: "..H.tank(p).." / "..H.tankMax,15,pal.text,675)
    label(792,686,row.units and ("+"..row.units.." → "..H.tankMax.."/"..H.tankMax.." / $"..row.cost.."  |  "..row.account) or "GENERATOR TANK",15,pal.muted,675)
    label(792,710,row.account.." / CONFIRM TWICE",14,pal.accent,675)
   elseif row and row.gpu then
    local g=I.gpus[row.gpu];local color=I.gpuColors[g[8]]
    label(792,634,g[2],18,color,675)
    label(792,660,"$"..g[4].."  |  "..g[5].." MH/s  |  "..g[6].." W  |  $"..(I.reward(g[5])*6).."/h",15,pal.text,675)
    label(792,686,"BACKPACK "..(p and p.supplies[g[1]] or 0).."   /   INSTALLED "..I.count(p,row.gpu),15,pal.muted,675)
    label(792,710,a.amount>0 and "FINISH CURRENT CYCLE TO CHANGE CARDS" or "ENTER/A INSTALL   |   X/DEL REMOVE",14,a.amount>0 and pal.warning or pal.accent,675)
   else
    label(792,636,"GPU RACK / SIMULATED MINING",17,pal.accent,675)
    label(792,662,"Select a GPU row. Buy cards and fuel from Wrench.",15,pal.text,675)
    label(792,686,"BACKPACK / INSTALLED counts in the list.",14,pal.muted,675)
    label(792,710,"Fuel or battery energy reserved per cycle. Credits go to BUCK ME.",14,pal.muted,675)
   end
  elseif row and (self.section==2 or self.section==3) then
   local d=row.d;local q=d.weapon and 1 or row.j and row.j.qty or self.qty
   label(780,222,row.label,25,pal.accent,698)
   label(780,267,"FACILITY "..d.module.." / LEVEL "..d.level.."   |   "..(I.known(p,d.bp) and "BLUEPRINT READY" or "BLUEPRINT LOCKED"),16,pal.text,695)
   local seconds,fuel=I.quote(p,d,q)
   label(780,305,"BATCH x"..q.."   |   "..seconds.."s   |   "..fuel.." FUEL",18,pal.text,690)
   for i,v in ipairs(d.inputs) do local have=p and p.supplies[v[1]] or 0;local y=348+(i-1)*39
    label(780,y,B.byId[v[1]].label,16,pal.text,470);label(1480,y,have.." / "..v[2]*q,16,have>=v[2]*q and pal.accent or pal.warning,180,2)
   end
   if row.j then label(780,594,row.j.left==0 and "OUTPUT READY" or row.j.pause and "PAUSED" or row.j.left.." SECONDS REMAINING",19,pal.accent,695);label(780,632,"AUTO REPEAT: "..(row.j.repeatJob and "ON" or "OFF"),15,Toggle.color(row.j.repeatJob),695)
   else label(780,594,d.weapon and ("DESTINATION: "..(self.keep and "KEEP (NATIVE DELIVERY)" or "TRADE")) or "QUANTITY: "..q,19,pal.accent,695);label(780,632,self.confirm and "CONFIRM TO RESERVE MATERIALS" or "Select and confirm twice to start",15,pal.muted,695) end
  elseif row and self.section==4 then
   label(780,222,row.label,25,pal.accent,695);label(780,275,row.sub,20,pal.text,695)
   label(780,325,"Learning consumes one blueprint and permanently unlocks recipes.",17,pal.muted,690)
   label(780,370,"Purchase common to rare; higher blueprints come from loot or research.",15,pal.muted,690)
  elseif row and self.section==6 and H then
   local i=row.facility;local d=H.defs[i];local l=level(p,i);local q=p and p.hideout and p.hideout[i]
   local qty,seconds,fuel=H.quote(p,i)
   label(780,222,d[1].."  /  LV "..l.."/3",25,pal.accent,690)
   label(780,269,"FACILITY BATCH",17,pal.muted,690)
   label(780,302,"OUTPUT: "..qty.." x "..B.byId[d[6]].label,20,pal.text,690)
   label(780,340,"FUEL: "..fuel.."   |   "..seconds.."s",16,pal.text,690)
   if d[9] then label(780,376,"INPUT: "..d[10].." x "..B.byId[d[9]].label,16,pal.text,690) end
   label(780,418,l<3 and "UPGRADE  $"..H.price(i,l+1) or "MAX LEVEL",18,pal.accent,690)
   for j,req in ipairs(d[8]) do local need=math.min(3,math.max(req[2],l))
    label(780,451+(j-1)*26,H.defs[req[1]][1].." Lv "..need,15,level(p,req[1])>=need and pal.muted or pal.warning,690)
   end
   label(780,543,q and q.output>0 and (q.left==0 and "OUTPUT READY" or "RUNNING / "..q.left.."s") or "IDLE",20,pal.accent,690)
   if q and q.output>0 then rect(780,578,700,10,pal.dark,3);rect(780,578,700*(1-math.clamp(q.left/seconds,0,1)),10,pal.accent,3) end
   label(780,624,self.confirm and "CONFIRM UPGRADE" or l==0 and "ENTER/A BUILD" or q and q.output>0 and (q.left==0 and "ENTER/A COLLECT" or "PRODUCTION RUNNING") or "ENTER/A START BATCH",18,pal.text,690)
   label(780,661,"Y/RMB UPGRADE  |  Uses existing facility production",15,pal.muted,690)
  elseif row then
   label(780,222,row.label,25,pal.accent,695);label(780,269,row.sub,20,pal.text,695)
   label(780,325,"Recover weapon parts, scrap and higher-tier components.",17,pal.muted,690)
   label(780,365,"Only trade weapons are eligible. Equipped, favorites and ascended weapons are protected.",15,pal.muted,690)
   label(780,420,self.confirm and "CONFIRM PERMANENT DISMANTLING" or "Confirm twice to dismantle",18,pal.warning,690)
  else label(1132,450,"NO ENTRIES",22,pal.muted,690,1) end
  label(92,789,self.section==7 and "LEFT/RIGHT SECTION  |  UP/DOWN SELECT  |  ENTER/A ACTION" or self.section==1 and "LEFT/RIGHT SECTION  |  UP/DOWN SELECT  |  ENTER/A INSTALL OR TOGGLE  |  X/DEL REMOVE GPU" or "LEFT/RIGHT SECTION  |  UP/DOWN SELECT  |  ENTER/A ACTION  |  Y/RMB CONTEXT  |  X/DEL REPEAT",13,pal.muted,1410)
 end
 return r
end
function I.codex(rect,txt,p,pack)
 txt(96,230,"INDUSTRIAL PRODUCTION / BLUEPRINTS",27,p.accent,true)
 local rows={{"Power","Select Power plant then X/Del for rated watts, station loads and a five-minute graph. Buy up to 10 batteries and charge with fuel; switch generator off to use battery energy."},{"Bitcoin Farm","Buy 11 GPU models from Wrench; install from backpack. Simulated hash rate drives Buck Me payouts; watts determine prepaid fuel."},{"Recipes","Choose an exact verified weapon template or supply recipe. Facility level and learned blueprints unlock jobs."},{"Queue","Up to three jobs per upgraded facility. Inputs and fuel reserved once. Pause or collect; supply jobs can auto repeat."},{"Dismantle","Trade weapons only. Equipped, favorite, ascended and unverified weapons are protected."},{"Materials","Find parts from infected and hostile loot, expeditions, Wrench or other existing vendors. Collect and learn blueprints."}}
 for i,x in ipairs(rows) do local y=270+(i-1)*63;rect(96,y,1408,57,p.panel,5);txt(112,y+7,x[1],18,p.accent,true);txt(112,y+31,x[2],14,p.text) end
 for i,x in ipairs(I.blueprints) do local col=rarityColors[i];local xx=96+(i-1)*236;rect(xx,662,226,82,p.card,5);rect(xx,662,226,4,col,2);txt(xx+113,679,x[1],18,col,true,1);txt(xx+113,710,I.known(pack,i) and "LEARNED" or "UNDISCOVERED",13,p.text,true,1) end
end
return I

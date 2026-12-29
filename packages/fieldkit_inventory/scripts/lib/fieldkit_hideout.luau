-- Original FieldKit virtual base: facility dependency graph, bounded batch
-- production, real backpack inputs/outputs, shared character cash and saves.
local H={tankMax=50}
local I=require("@/fieldkit_industry")
-- title, group, base investment, seconds, fuel, output, quantity, prerequisite
-- facilities {index,minLevel}, optional consumed material and count.
H.defs={
 {"Power plant",1,5000,180,1,"battery",3,{}},
 {"Ventilation",1,6000,180,1,"rad_filter",1,{{1,1}}},
 {"Water purifier",2,4000,120,1,"water",3,{{1,1}}},
 {"Mess hall",2,6000,180,1,"ration",4,{{3,1}}},
 {"Infirmary",3,8000,240,1,"medkit",2,{{3,1}},"bandage",2},
 {"Perimeter",4,10000,240,1,"ammo_cache",2,{{1,1}}},
 {"Workshop",4,12000,300,2,"rare_kit",1,{{1,1},{6,1}},"battery",2},
 {"Supply depot",2,8000,180,1,"snack",3,{{3,1}}},
 {"Bunkroom",2,4500,180,1,"ration",2,{{4,1}}},
 {"Heating",1,5000,150,1,"snack",3,{{1,1}}},
 {"Lighting",1,4500,150,1,"battery",2,{{1,1}}},
 {"Sanitation",3,6000,150,1,"bandage",4,{{3,1}}},
 {"Armory",4,14000,240,2,"ammo_cache",4,{{7,1}}},
 {"Training range",4,18000,300,2,"ammo_cache",3,{{13,1},{6,2}}},
 {"Equipment rack",4,9000,210,1,"rad_filter",2,{{7,1}}},
 {"Intelligence hub",5,20000,360,2,"collectable",2,{{11,1},{6,1}}},
 {"Biolab",3,28000,420,2,"lazarus_tissue",3,{{5,2},{16,1}},"medkit",1},
 {"Bitcoin Farm",5,40000,600,3,"hideout_chip",1,{{16,2},{1,2}}},
 {"Salvage office",5,15000,300,1,"marked_bills",3,{{6,1},{16,1}}},
 {"Solar array",1,60000,360,1,"battery",4,{{1,3},{11,2}}},
 {"Air filtration",3,18000,240,1,"rad_filter",3,{{2,2},{15,1}}},
 {"Archive",5,25000,360,2,"lazarus_tissue",2,{{16,1},{17,1}}},
 {"Fitness room",2,12000,300,1,"electrolyte_gel",2,{{9,1},{4,1}}},
 {"Trophy gallery",5,14000,240,1,"collectable",3,{{16,1}}},
 {"Anomaly chamber",3,85000,600,3,"lazarus_mutation",1,{{17,3},{22,2}},"lazarus_tissue",3},
 {"Distillery",2,14000,240,2,"antidote",1,{{3,2},{5,1}},"water",2},
 {"Field clinic",3,30000,360,2,"surgical_kit",1,{{5,2},{12,2}},"medkit",1},
 {"Seasonal cache",2,10000,240,1,"snack",4,{{4,1},{8,1}}},
}
H.groups={"POWER","SUPPLIES","MEDICAL","SECURITY","RESEARCH"}
H.colors={{.95,.73,.35,1},{.48,.84,.56,1},{.98,.49,.67,1},{.39,.70,.93,1},{.71,.55,.94,1}}
H.goods={
 {id="hideout_fuel",label="Generator fuel canister",kind="misc",weight=800,max=50,price=300,sell=100,heal=0,detail="Transfer into the Hideout generator tank before starting production"},
 {id="hideout_chip",label="Encrypted mining chip",kind="valuable",weight=25,max=50,price=0,sell=2500,heal=0,lootOnly=true,detail="Trade for in-game cash. No real cryptocurrency."}
}
function H.register(B)for _,d in ipairs(H.goods) do B.supplies[#B.supplies+1]=d end;I.register(B) end
local function int(v,a,b)return type(v)=="number" and v==math.floor(v) and v>=a and v<=b end
function H.level(p,i)local a=p and p.hideout and p.hideout[i];return a and a.level or 0 end
function H.tank(p)return p and p.hideoutFuel or 0 end
function H.copy(p,n)
 I.copy(p,n)
 n.hideoutFuel=H.tank(p)
 if p.powerBank then n.powerBank=table.clone(p.powerBank) end
 if not p.hideout then return end
 n.hideout={};for i,a in pairs(p.hideout) do n.hideout[i]=table.clone(a) end
end
function H.encode(p,lines)
 I.encode(p,lines)
 if p.powerBank then local b=p.powerBank;lines[#lines+1]=string.format("HB,%d,%d,%d",b.count,b.charge,b.enabled and 1 or 0) end
 if H.tank(p)>0 then lines[#lines+1]="HF,"..H.tank(p) end
 for i=1,#H.defs do local a=p.hideout and p.hideout[i]
  if a then lines[#lines+1]=string.format("HO,%d,%d,%d,%d",i,a.level,a.left,a.output) end
 end
end
function H.decode(p,line)
 if line:sub(1,3)=="HB," then
  local n,q,e=line:match("^HB,(%d+),(%d+),([01])$");n,q,e=tonumber(n),tonumber(q),tonumber(e)
  if p.powerBank or not int(n,1,I.grid.batterySlots) or not int(q,0,n*I.grid.batteryUnits) or e==nil then return false end
  p.powerBank={count=n,charge=q,enabled=e==1};return true
 end
 if line:sub(1,2)=="IP" or line:sub(1,2)=="IB" or line:sub(1,2)=="IJ" or line:sub(1,2)=="IG" then return I.decode(p,line) end
 if line:sub(1,3)=="HF," then
  local f=tonumber(line:match("^HF,(%d+)$"))
  if p.hideoutFuel~=nil or not int(f,1,H.tankMax) then return false end
  p.hideoutFuel=f;return true
 end
 local i,l,t,o=line:match("^HO,(%d+),(%d+),(%d+),(%d+)$");i,l,t,o=tonumber(i),tonumber(l),tonumber(t),tonumber(o)
 local d=H.defs[i]
 if not d or not int(l,1,3) or not int(t,0,d[4]) or not int(o,0,d[7]*l) or (t>0 and o==0) then return false end
 p.hideout=p.hideout or {};if p.hideout[i] then return false end
 p.hideout[i]={level=l,left=t,output=o};return true
end
function H.validate(p)return I.validate(p) and I.grid.validBank(p) end
function H.requirements(p,i,l)
 local d=H.defs[i]
 for _,q in ipairs(d[8]) do local need=math.min(3,math.max(q[2],l-1));if H.level(p,q[1])<need then return false,H.defs[q[1]][1].." Lv "..need end end
 return true
end
function H.price(i,l)return H.defs[i][3]*l*l end
function H.fuel(p,i)
 local d=H.defs[i];return math.max(1,d[5]-(H.level(p,20)>=2 and 1 or 0))
end
function H.quote(p,i)
 local l=math.max(1,H.level(p,i));local d=H.defs[i]
 return d[7]*l,math.max(30,math.floor(d[4]/(1+.3*(l-1)+.1*math.max(0,H.level(p,1)-1)))),H.fuel(p,i)
end
function H.carry(p)return H.level(p,8)*5000 end
function H.expeditionBoost(p)return H.level(p,16)*.10 end
function H.upgrade(p,B,i)
 if not p or p.pending or not H.defs[i] then return nil,"Storage unavailable" end
 local l=H.level(p,i)+1;if l>3 then return nil,"Facility fully upgraded" end
 local old=p.hideout and p.hideout[i];if old and old.output>0 then return nil,"Collect the current batch first" end
 local ok,why=H.requirements(p,i,l);if not ok then return nil,"Requires "..why end
 local n=B.copy(p);n.hideout=n.hideout or {};n.hideout[i]={level=l,left=0,output=0}
 return n,H.price(i,l)
end
-- Canisters are purchased in the ordinary Shop and transferred without a
-- second monetary debit. Both sides of the transfer publish in one ledger.
function H.refuel(p,B,amount)
 if not p or p.pending then return nil,"Storage unavailable" end
 if H.level(p,1)<1 then return nil,"Build the power plant first" end
 if not int(amount,1,H.tankMax) then return nil,"Invalid fuel amount" end
 local space=H.tankMax-H.tank(p)
 if space<=0 then return nil,"Generator tank full" end
 local units=math.min(amount,space,p.supplies.hideout_fuel or 0)
 if units<=0 then return nil,"No fuel canisters in backpack" end
 local n=B.copy(p)
 if not B.take(n,"supply","hideout_fuel",units) then return nil,"Fuel unavailable" end
 n.hideoutFuel=H.tank(p)+units;return n,units
end
-- Direct purchase bypasses the backpack, not the existing cash/save transaction.
function H.refillQuote(p,B,priceFn)
 if not p or p.pending then return nil,"Storage unavailable" end
 if H.level(p,1)<1 then return nil,"Build the power plant first" end
 local units=H.tankMax-H.tank(p)
 if units<=0 then return nil,"Generator tank full" end
 local item=B.byId.hideout_fuel
 local price=priceFn and priceFn(item) or item.price
 if not int(price,1,2147483647/H.tankMax) then return nil,"Fuel price unavailable" end
 return units,units*price
end
function H.refillToken(units,cost,account)return "fuel:"..units..":"..cost..":"..(account or "Wallet") end
function H.refillAccount(cb,cost)
 if cb.fuelAccount then return cb.fuelAccount(cost) end
 return true,"Wallet"
end
function H.confirmRefill(ui,p,B,cb)
 local units,cost=H.refillQuote(p,B,cb.fuelPrice)
 if not units then ui.confirm=nil;cb.notice(cost);return false end
 if not cb.purchase then ui.confirm=nil;cb.notice("Purchase unavailable");return false end
 local wallet,account=H.refillAccount(cb,cost)
 local token=H.refillToken(units,cost,account)
 ui.refillAccount=account
 if ui.holdRefill then ui:holdRefill() end
 if ui.confirm~=token then
  ui.confirm=token;cb.notice("Confirm refill: $"..cost.." / "..units.." fuel / "..account);return false
 end
 ui.confirm=nil
 local n=B.copy(p);n.hideoutFuel=H.tankMax
 if not cb.purchase(n,cost,"Generator fuel x"..units,wallet) then return false end
 if ui.holdRefill then ui:holdRefill() end
 local actual=cb.get and cb.get() or nil
 if cb.get and (not actual or H.tank(actual)~=H.tankMax) then
  cb.notice("Refill purchase saved; tank readback uncertain. Reopen before buying again.");return false
 end
 cb.notice("Generator full: "..H.tankMax.." / "..H.tankMax.." | +"..units.." fuel | $"..cost)
 return true
end
function H.start(p,B,i)
 local l=H.level(p,i);if l<=0 or p.pending then return nil,"Build the facility first" end
 local a=p.hideout[i];local d=H.defs[i]
 if a.output>0 then return nil,"Production already queued" end
 if H.level(p,1)<1 then return nil,"Build the power plant first" end
 if not I.power(p) then return nil,"Switch generator power on" end
 local qty,seconds,fuel=H.quote(p,i)
 local n=B.copy(p)
 if not I.grid.reserve(n,fuel) then return nil,"Not enough generator fuel or battery charge" end
 if d[9] and not B.take(n,"supply",d[9],d[10]) then return nil,"Missing "..B.byId[d[9]].label end
 n.hideout[i].left=seconds;n.hideout[i].output=qty
 if not I.admit(n) then return nil,"Generator capacity exceeded; upgrade Power plant" end
 return n
end
function H.claim(p,B,i)
 local a=p and p.hideout and p.hideout[i]
 if not a or a.left>0 or a.output<=0 or p.pending then return nil,"Batch not ready" end
 local n=B.copy(p);if not B.add(n,"supply",H.defs[i][6],a.output) then return nil,"Backpack full; production retained" end
 n.hideout[i].output=0;return n
end
function H.new(B,cb)
 local r={index=1,elapsed=0,confirm=nil,fuelFocus=false,fuelAction=1,industryPage=false,industry=I.new(B,cb,H)}
 function r:holdRefill() self.industry:holdRefill() end
 function r:tick(dt,key,allowed,pauseReservations)
  if key~=self.key then self.key=key;self.elapsed=0;self.confirm=nil;self.fuelFocus=false;self.fuelAction=1;self.industryPage=false end
  self.industry:tick(dt,key,allowed,pauseReservations)
  local p=cb.get()
  if not allowed or not p or p.pending or not p.hideout or not I.power(p) then return end
  local soon;for _,a in pairs(p.hideout) do if a.left>0 then soon=math.min(soon or a.left,a.left) end end
  if not soon then self.elapsed=0;return end
  self.elapsed=math.min(30,self.elapsed+math.max(0,math.min(dt,1)));local seconds=math.floor(self.elapsed)
  if seconds<math.min(15,soon) then return end
  local n=B.copy(p);local done={}
  for i,a in pairs(n.hideout) do if a.left>0 then a.left=math.max(0,a.left-seconds);if a.left==0 then done[#done+1]=i end end end
  if cb.commit(n) then self.elapsed=self.elapsed-seconds;for _,i in ipairs(done) do cb.notice(H.defs[i][1].." batch ready") end end
 end
 function r:input(X)
  if X.localTabBind and (X.localTabBind("prev") or X.localTabBind("next")) then
   self.industryPage=not self.industryPage;self.confirm=nil;self.industry:overview();return
  end
  if self.industryPage then self.industry:input(X);return end
  local b=X.bind;local i=self.index
  if b("up") then self.fuelFocus=true;self.fuelAction=1;self.confirm=nil;return end
  if b("down") then self.fuelFocus=false;self.confirm=nil;return end
  local move=b("left") and -1 or b("right") and 1 or b("pageup") and -7 or b("pagedown") and 7 or 0
  if move~=0 then
   if self.fuelFocus then self.fuelAction=math.clamp(self.fuelAction+(move>0 and 1 or -1),1,3) else self.index=(i-1+move)%#H.defs+1 end
   self.confirm=nil;return
  end
  if not self.fuelFocus and b("remove") then
   self.industryPage=true;self.confirm=nil;self.industry:openStation(i)
   if i==18 then self.industry.section=6 end
   return
  end
  local confirm,context=b("confirm"),b("context");if not confirm and not context then return end
  local p=cb.get();if not p or not cb.ready() then return end
  if self.fuelFocus then
   if self.fuelAction==3 then H.confirmRefill(self,p,B,cb);return end
   self.confirm=nil
   local n,amount=H.refuel(p,B,(self.fuelAction==2 or context) and H.tankMax or 1)
   if not n then cb.notice(amount);return end
   cb.notice(cb.commit(n) and ("Generator refueled: +"..amount.." canister(s)") or "Save refused; fuel retained");return
  end
  local l=H.level(p,i);local a=p.hideout and p.hideout[i]
  if context or (confirm and l==0) then
   local n,cost=H.upgrade(p,B,i);if not n then self.confirm=nil;cb.notice(cost);return end
   if self.confirm~=i then self.confirm=i;cb.notice("Confirm facility upgrade $"..cost);return end
   self.confirm=nil;cb.purchase(n,cost,H.defs[i][1].." Lv "..(l+1));return
  end
  if not confirm then return end
  if self.confirm==i then
   self.confirm=nil;local n,cost=H.upgrade(p,B,i);if n then cb.purchase(n,cost,H.defs[i][1].." Lv "..(l+1)) else cb.notice(cost) end;return
  end
  if i==18 and l>0 then
   self.industryPage=true;self.industry:openStation(i);return
  end
  local n,why
  if a and a.output>0 then n,why=H.claim(p,B,i) else n,why=H.start(p,B,i) end
  if not n then cb.notice(why);return end
  cb.notice(cb.commit(n) and (a and a.output>0 and "Batch collected" or "Production started") or "Save refused; no items changed")
 end
 -- 7x4 original overhead base artwork; the room positions, light state,
 -- selector page and all gauges are drawn from the live character ledger.
 function r:draw(rect,txt,pal,lang,fit,drawMap,thumb)
  if self.industryPage then self.industry:draw(rect,txt,pal,lang,fit,thumb);return end
  local p=cb.get();local i=self.index;local d=H.defs[i];local l=H.level(p,i)
  local a=p and p.hideout and p.hideout[i]
  local built,active,ready=0,0,0
  for _,v in pairs(p and p.hideout or {}) do built=built+1;if v.left>0 then active=active+1 elseif v.output>0 then ready=ready+1 end end
  local function label(x,y,t,size,col,width,align,bold)
   local z=fit and fit(t,lang,size,width) or size
   txt(x,y,t,z,col,bold~=false,align or 0)
  end
  local function outline(x,y,w,h,col,thick)
   rect(x,y,w,thick,col);rect(x,y+h-thick,w,thick,col)
   rect(x,y,thick,h,col);rect(x+w-thick,y,thick,h,col)
  end
  rect(60,70,1480,790,pal.background,8);rect(60,70,1480,4,H.colors[1])
  txt(90,91,"FIELDKIT / BASE OF OPERATIONS",27,pal.accent,true)
  txt(1510,97,"BUILT  "..built.."/"..#H.defs.."   |   ACTIVE  "..active.."   |   READY  "..ready,15,pal.text,true,2)
  label(90,117,"BASE OVERVIEW",12,pal.accent,400)
  label(1110,117,"Q/E / LT RT  INDUSTRY / SETTLERS / UPGRADES / TERRITORY / STASH",13,pal.accent,650,2)
  local mx,my,mw,mh=90,202,1022,412
  rect(82,135,1038,486,pal.dark,5);rect(mx,my,mw,mh,pal.card,3)
  for k,g in ipairs(H.groups) do local x=94+(k-1)*203;rect(x,144,8,11,H.colors[k],2);label(x+14,141,g,13,pal.muted,183) end
  local grid=self.industry:meter(p);local color=I.grid.color(grid.percent)
  label(94,162,"POWER GRID: "..grid.used.." W / "..grid.capacity.." W",14,color,530)
  local b=I.grid.bank(p)
  label(1110,162,grid.source.."  |  BATTERIES "..b.count.."/"..I.grid.batterySlots.."  |  "..b.charge.."/"..I.grid.bankCapacity(p),14,color,460,2)
  rect(94,183,1012,10,pal.card,3);rect(94,183,1012*math.clamp(grid.percent,0,1),10,color,3)
  local drawn=false
  if drawMap and not self.mapFailed then drawn=drawMap(mx,my,mw,mh)==true;if not drawn then self.mapFailed=true end end
  local cw,ch=mw/7,mh/4
  for j,f in ipairs(H.defs) do
   local n=H.level(p,j);local v=p and p.hideout and p.hideout[j];local col=H.colors[f[2]]
   local x=mx+(j-1)%7*cw;local y=my+math.floor((j-1)/7)*ch
   -- Darkness is applied to the physical bay, not just the marker. Building
   -- removes the shadow and enables that room's color-coded illuminated frame.
   if drawn then
    rect(x+1,y+1,cw-2,ch-2,n==0 and {.015,.023,.021,.73} or {col[1],col[2],col[3],.075})
   else rect(x+1,y+1,cw-2,ch-2,n==0 and pal.dark or pal.selected,3) end
   outline(x+1,y+1,cw-2,ch-2,n==0 and {.20,.25,.23,.8} or {col[1],col[2],col[3],.72},n==0 and 1 or 2)
   if n>0 then rect(x+4,y+4,24,4,col,1) end
   if j==i and not self.fuelFocus then outline(x+3,y+3,cw-6,ch-6,pal.accent,3) end
   local status=n==0 and "LOCKED" or j==18 and I.status(p,grid) or (v and v.output>0 and (v.left==0 and "READY" or v.left.."s") or "LV "..n)
   local sc=n==0 and pal.muted or v and v.output>0 and v.left==0 and pal.accent or col
   rect(x+7,y+ch-39,cw-14,32,{.018,.027,.025,.93},3)
   label(x+cw/2,y+ch-36,f[1],12,n>0 and pal.text or pal.muted,cw-23,1)
   label(x+cw/2,y+ch-19,status,11,sc,cw-22,1)
   if v and v.left>0 then local _,time=H.quote(p,j);rect(x+7,y+ch-5,(cw-14)*(1-math.clamp(v.left/time,0,1)),3,col,1) end
  end
  -- Generator fuel input: actual persistent tank versus physical purchased
  -- canisters remaining in the player backpack.
  local fx,fy,fw=1132,135,386
  local tank,pack=H.tank(p),p and p.supplies.hideout_fuel or 0
  local pct=tank/H.tankMax
  local fc=tank==0 and pal.warning or pct<=.2 and H.colors[1] or pal.accent
  rect(fx,fy,fw,210,self.fuelFocus and pal.selected or pal.panel,6)
  if self.fuelFocus then outline(fx,fy,fw,210,pal.accent,2) end
  label(fx+15,fy+13,I.grid.generator(p) and "GENERATOR FUEL / ON" or "GENERATOR FUEL / OFF",17,H.colors[1],230)
  label(fx+fw-14,fy+13,tank.." / "..H.tankMax,19,fc,120,2)
  rect(fx+15,fy+44,fw-30,28,pal.dark,4)
  local bw=(fw-36)/10
  for k=1,10 do
   rect(fx+18+(k-1)*bw,fy+48,bw-3,20,{.18,.22,.19,1},2)
   local q=math.clamp(pct*10-(k-1),0,1)
   if q>0 then rect(fx+18+(k-1)*bw,fy+48,(bw-3)*q,20,fc,2) end
  end
  if thumb then thumb({id="hideout_fuel",kind="misc"},fx+16,fy+81,42,H.colors[1]) end
  label(fx+66,fy+82,"FUEL IN BACKPACK",13,pal.muted,230)
  label(fx+66,fy+102,tostring(pack).."  /  "..(H.level(p,1)>0 and "INPUT" or "LOCKED"),16,pal.text,250)
  local enabled=H.level(p,1)>0 and pack>0 and tank<H.tankMax
  local units,cost=H.refillQuote(p,B,cb.fuelPrice)
  local account=self.confirm and self.refillAccount or "Wallet"
  local pending=units and self.confirm==H.refillToken(units,cost,account)
  local buyTitle=pending and "CONFIRM REFILL" or "BUY REFILL"
  for k,t in ipairs({"INSERT 1","INSERT ALL",buyTitle}) do
   local bx=fx+15+(k-1)*120
   local selected=self.fuelFocus and self.fuelAction==k
   local available=k==3 and units~=nil or k~=3 and enabled
   rect(bx,fy+130,115,45,selected and pal.selected or pal.card,4)
   if selected then outline(bx,fy+130,115,45,pal.accent,2) end
   if k==3 then
    rect(bx,fy+130,115,3,H.colors[1],2)
    label(bx+57.5,fy+137,t,12,available and H.colors[1] or pal.muted,105,1)
    label(bx+57.5,fy+154,units and "$"..cost.."  +"..units or (tank==H.tankMax and "FULL" or "LOCKED"),13,available and pal.text or pal.muted,105,1)
   else label(bx+57.5,fy+146,t,13,available and pal.text or pal.muted,105,1) end
  end
  local tip=H.level(p,1)==0 and "BUILD POWER PLANT FIRST" or self.fuelFocus and self.fuelAction==3 and (units and ("+"..units.." → "..H.tankMax.."/"..H.tankMax.."  |  "..account.." / CONFIRM TWICE") or "CONFIRM TWICE") or self.fuelFocus and "ENTER / A TRANSFER" or "UP / D-PAD UP FUEL INPUT"
  label(fx+15,fy+183,tip,12,pal.muted,fw-30)
  -- Selected module detail, simple cost/dependency/recipe card.
  local dx,dy=1132,355
  rect(dx,dy,386,266,pal.panel,5)
  label(dx+15,dy+10,d[1],21,H.colors[d[2]],269)
  label(dx+370,dy+12,"LV "..l.."/3",15,pal.accent,96,2)
  local nl=math.min(3,l+1)
  label(dx+15,dy+40,l==3 and "MAX LEVEL" or "UPGRADE  $"..H.price(i,nl),15,pal.accent,350)
  local reqY=dy+62
  for _,q in ipairs(d[8]) do
   local need=math.min(3,math.max(q[2],nl-1));local t=H.defs[q[1]][1].." Lv "..need
   label(dx+15,reqY,t,13,H.level(p,q[1])>=need and pal.muted or pal.warning,355);reqY=reqY+19
  end
  local qty,time,fuel=H.quote(p,i);local out=B.byId[d[6]].label
  if i==18 then
   local hash,watts,reward,consumption=I.rig(p)
   label(dx+15,dy+105,"GPU RACK "..I.state(p).gpus.." / "..I.capacity(p).."   |   "..I.status(p,grid),15,pal.text,355)
   label(dx+15,dy+128,hash.." MH/s   /   "..watts.." W   /   "..consumption.." FUEL",14,pal.muted,355)
   label(dx+15,dy+151,"PROJECTED GROSS / HOUR  $"..reward*6,14,pal.accent,355)
  else
   label(dx+15,dy+105,qty.." x "..out,16,pal.text,355)
   label(dx+15,dy+128,"Energy: "..fuel.." / batch   |   "..time.."s",14,I.grid.availableEnergy(p)>=fuel and pal.muted or pal.warning,355)
  end
  if d[9] then label(dx+15,dy+151,"Input: "..d[10].." x "..B.byId[d[9]].label,13,pal.muted,355)
  elseif i==1 then label(dx+15,dy+151,"GENERATOR CAPACITY  "..grid.capacity.." W",14,pal.accent,355)
  elseif i==8 then label(dx+15,dy+151,"+5 kg pack capacity per level",13,pal.accent,355)
  elseif i==16 then label(dx+15,dy+151,"+10% expedition speed per level",13,pal.accent,355)
  elseif i==20 then label(dx+15,dy+151,"Lv 2 reduces batch fuel by 1",13,pal.accent,355) end
  if a and a.output>0 then label(dx+15,dy+172,a.left==0 and "OUTPUT READY" or "RUNNING / "..a.left.."s",14,pal.accent,355) end
  local action=self.confirm==i and "CONFIRM UPGRADE" or l==0 and "BUILD FACILITY" or i==18 and "OPEN BITCOIN FARM" or a and a.output>0 and (a.left==0 and "COLLECT OUTPUT" or "PRODUCTION RUNNING") or "START PRODUCTION"
  rect(dx+15,dy+197,175,53,pal.selected,4)
  label(dx+102.5,dy+205,cb.bindName and cb.bindName("confirm") or "ENTER / A",12,pal.muted,161,1)
  label(dx+102.5,dy+224,action,13,pal.accent,165,1)
  rect(dx+197,dy+197,174,53,pal.card,4);rect(dx+197,dy+197,174,3,pal.accent,2)
  label(dx+284,dy+205,cb.bindName and cb.bindName("remove") or "X / DEL",12,pal.muted,160,1)
  label(dx+284,dy+224,i==18 and "BATCH TABLE" or i==1 and "POWER GRID" or "OPEN STATION",14,pal.accent,162,1)
  -- Scrolling seven-module selection rail, independent of the map itself.
  rect(82,634,1436,163,pal.dark,5)
  local first=math.floor((i-1)/7)*7+1
  label(94,642,"MODULES  /  OPEN STATION",15,pal.accent,600)
  label(1505,642,first.."–"..math.min(first+6,#H.defs).." / "..#H.defs,14,pal.muted,220,2)
  for j=first,math.min(first+6,#H.defs) do
   local f=H.defs[j];local n=H.level(p,j);local v=p and p.hideout and p.hideout[j];local col=H.colors[f[2]]
   local x=94+(j-first)*202;local y=669;local sel=j==i and not self.fuelFocus
   rect(x,y,192,114,sel and pal.selected or pal.card,5)
   rect(x+8,y+8,176,3,n>0 and col or pal.border,1)
   if sel then outline(x,y,192,114,pal.accent,2) end
   if thumb then thumb({id=f[6],kind=B.byId[f[6]].kind},x+10,y+19,38,n>0 and col or pal.muted) end
   label(x+58,y+20,"LV "..n.."/3",14,n>0 and col or pal.muted,124)
   local state=n==0 and "LOCKED" or j==18 and I.status(p,grid) or v and v.output>0 and (v.left==0 and "READY" or v.left.."s") or "IDLE"
   label(x+58,y+40,state,12,n>0 and pal.text or pal.muted,124)
   label(x+96,y+72,f[1],15,n>0 and pal.text or pal.muted,178,1)
   for k=1,3 do rect(x+10+(k-1)*58,y+97,52,5,k<=n and col or pal.dark,2) end
  end
  label(94,791,"Q/E / LT RT INDUSTRY  |  LEFT/RIGHT MODULES  |  UP FUEL / DOWN MODULES  |  ENTER/A ACTION  |  X/DEL STATION  |  Y/RMB UPGRADE",14,pal.muted,1410)
 end
 return r
end
return H

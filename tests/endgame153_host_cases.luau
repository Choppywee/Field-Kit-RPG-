do
 local H,E,V,L=mod("fieldkit_hideout"),mod("fieldkit_expedition"),mod("fieldkit_vendors"),mod("fieldkit_weapon_loot")
 local function copy(p)return assert(B.decode(B.encode(p))) end
 local p=B.new()
 expect(#H.defs==28 and #E.defs==10 and #V.list==9,"complete registries")
 for i,d in ipairs(H.defs) do
  expect(B.byId[d[6]] and (not d[9] or B.byId[d[9]]),"valid production item "..d[1])
  for _,q in ipairs(d[8]) do expect(H.defs[q[1]] and i~=q[1],"real dependency") end
 end
 expect(not H.upgrade(p,B,2),"locked dependency")
 local price;p,price=H.upgrade(p,B,1);expect(price==5000 and H.level(p,1)==1,"power plant cost")
 expect(not H.start(p,B,1),"fuel required")
 expect(B.add(p,"supply","hideout_fuel",4),"fuel catalog")
 expect(H.tank(copy(p))==0 and copy(p).supplies.hideout_fuel==4 and not H.start(p,B,1),"old save preserves physical fuel; requires transfer")
 p=assert(H.refuel(p,B,1));expect(H.tank(p)==1 and p.supplies.hideout_fuel==3,"single insertion")
 p=assert(H.refuel(p,B,50));expect(H.tank(copy(p))==4 and (p.supplies.hideout_fuel or 0)==0 and not H.refuel(p,B,1),"fill from backpack and persist")
 p=assert(H.start(p,B,1));expect(H.tank(p)==3 and (p.supplies.hideout_fuel or 0)==0 and p.hideout[1].left==180 and p.hideout[1].output==3,"exact batch")
 expect(not H.start(p,B,1) and not H.upgrade(p,B,1) and not H.claim(p,B,1),"no duplicate or active upgrade")
 local commits,notice,refuse=0,0,false
 local r=H.new(B,{get=function()return p end,commit=function(n)if refuse then return false end;p=copy(n);commits+=1;return true end,notice=function()notice+=1 end})
 for j=1,15 do r:tick(1,"a",false) end
 expect(commits==0,"paused production")
 refuse=true;for j=1,15 do r:tick(1,"a",true) end;expect(p.hideout[1].left==180,"save refusal retains batch")
 refuse=false;r:tick(1,"a",true)
 expect(p.hideout[1].left==164 and H.tank(p)==3,"persist elapsed only")
 r=H.new(B,{get=function()return p end,commit=function(n)p=copy(n);return true end,notice=function()notice+=1 end})
 for j=1,164 do r:tick(1,"a",true) end
 expect(p.hideout[1].left==0 and notice==1,"resumed batch reached ready")
 local full=B.copy(p);full.supplies.battery=B.byId.battery.max
 expect(not H.claim(full,B,1) and full.hideout[1].output==3,"full stack retains output")
 p=assert(H.claim(p,B,1));expect(p.supplies.battery==3 and not H.claim(p,B,1),"exact one claim")
 -- All prerequisite chains can be built in dependency order and every output starts.
 local all=B.new()
 local upgrades=0
 for pass=1,84 do
  for i=1,#H.defs do
   if H.level(all,i)<3 then local n=H.upgrade(all,B,i);if n then all=n;upgrades+=1 end end
  end
  if upgrades==84 then break end
 end
 expect(upgrades==84,"all facility upgrades reachable")
 expect(H.carry(all)==15000 and math.abs(H.expeditionBoost(all)-.3)<.001,"actual bonuses")
 for i,d in ipairs(H.defs) do
  local v=B.copy(all);v.supplies.hideout_fuel=10;if d[9] then v.supplies[d[9]]=d[10] end
  v=assert(H.refuel(v,B,50));v=assert(H.start(v,B,i));expect(v.hideout[i].output==d[7]*3 and H.fuel(v,i)==math.max(1,d[5]-1),"all recipes and solar")
  expect(copy(v).hideout[i].output==d[7]*3,"every batch persists")
 end
 expect(not B.decode(B.encode(p).."\nHO,1,4,0,0"),"corrupt facility rejected")
 local tank=B.copy(all);tank.supplies.hideout_fuel=50
 tank=assert(H.refuel(tank,B,49));tank.supplies.hideout_fuel=10
 tank=assert(H.refuel(tank,B,50));expect(H.tank(tank)==50 and tank.supplies.hideout_fuel==9 and not H.refuel(tank,B,1),"tank limit without losing excess")
 expect(not H.refuel(B.new(),B,1) and not H.refuel(p,B,0),"unbuilt and invalid transfer rejected")
 expect(not B.decode(B.encode(tank).."\nHF,1") and not B.decode(B.encode(B.new()).."\nHF,51") and not B.decode(B.encode(B.new()).."\nHF,1"),"invalid tank records rejected")
 local missing=B.copy(tank);missing.supplies.battery=nil;expect(not H.start(missing,B,7) and H.tank(missing)==50,"missing ingredient spends no fuel")
 local legacy=B.copy(p);legacy.hideout[1].left=10;legacy.hideout[1].output=3;legacy.hideoutFuel=0
 expect(copy(legacy).hideout[1].left==10,"active pre-tank jobs compatible")
 local rp=assert(H.upgrade(B.new(),B,1));rp.supplies.hideout_fuel=3
 local okWrite=false;local msg
 local ui=H.new(B,{get=function()return rp end,commit=function(n)if not okWrite then return false end;rp=copy(n);return true end,ready=function()return true end,notice=function(t)msg=t end})
 local function key(k)ui:input({bind=function(v)return v==k end})end
 key("up");key("confirm");expect(H.tank(rp)==0 and rp.supplies.hideout_fuel==3 and msg:find("refused"),"refill save refusal")
 okWrite=true;key("right");key("confirm");expect(H.tank(rp)==3 and (rp.supplies.hideout_fuel or 0)==0,"fill all input")
 key("down");key("pagedown");expect(ui.index==8 and not ui.fuelFocus,"bottom selector paging")
 local drawnMap,lit,dim,gauge,selector=false,0,0,false,false
 local c={1,1,1,1};local pal={background=c,panel=c,accent=c,text=c,muted=c,selected=c,card=c,dark=c,warning=c,border=c}
 ui:draw(function(x,y,w,h,color)if w>100 and h>100 and h<115 then if color[4]==.075 then lit+=1 elseif color[4]==.73 then dim+=1 end end end,
 function(_,_,t)if t=="3 / 50" then gauge=true elseif t=="8–14 / 28" then selector=true end end,pal,1,nil,function()drawnMap=true;return true end)
 expect(drawnMap and lit==1 and dim==27 and gauge and selector,"live room illumination, gauge and selector")
 print("PASS 1.5.4 generator: saved tank, fill single/all, capacity, ingredient/refill rollback, old active jobs, actual rendering states and paging")
 print("PASS 1.5.3 hideout: 28 facilities, all 84 level prerequisites, every recipe, cash quotes, atomic input/fuel, full-pack retention, save refusal and reload, solar and capacity")

 p=all;local cash=1000;local writes=0;local removed=0;local refuseCredit=false;local uncertain=false
 local party={active=true,store={ready=true,members={[1]={state="A",level=100,model=1}},verify=function()return true end},tier=function()return 3 end,canExpedition=function()return true end,sendAway=function()removed+=1 end}
 local serial=5000
 local loot=L.new({joaat=function()serial+=1;return serial end},B,{pool=function()return {{hash=cat.weapons[1].hash}} end,lookup=function()end,registered=function()return false end})
 local cb={get=function()return p end,commit=function(n)p=copy(n);return true end,ready=function()return true end,notice=function()end,
  weapons=function(p,a,n)return loot:expeditionRewards(p,a,n) end,
  balance=function()return cash,1,"WALLET" end,read=function()return cash end,credit=function(_,n)if refuseCredit then return cash end;cash+=n;writes+=1;return uncertain and nil or cash end}
 local e=E.new(B,party,cb)
 expect(e:dispatch(1,8) and removed==1 and e:away(1) and not e:dispatch(1,1),"dispatch and duplicate guard")
 local remaining=p.expeditions[1].left
 expect(remaining<1200 and not e:claim(1),"intel reduces time, no early reward")
 for i=1,remaining do e:tick(1,"a",true) end
 expect(not e:away(1) and p.expeditions[1].left==0,"returned")
 refuseCredit=true;expect(not e:claim(1) and p.expeditions[1].stage==1 and writes==0,"cash refusal retains weapon stage")
 local weapons=0;for _,v in pairs(p.weaponLoot) do expect(v.state=="s","trade reward");weapons+=1 end
 expect(weapons==3,"exact weapons")
 refuseCredit=false;local expected=E.quote(8,100,3);expect(e:claim(1) and cash==1000+expected and writes==1 and not (p.expeditions and p.expeditions[1]) and not e:claim(1),"once-only cash after reload")
 expect(e:dispatch(1,1),"repeatable")
 p.expeditions[1].left=0;uncertain=true
 -- Force an unconfirmed readback rather than the Lua and/or nil idiom.
 cb.credit=function(_,n)cash+=n;writes+=1;return nil end
 expect(not e:claim(1) and p.expeditions[1].stage==2 and not e:claim(1),"uncertain cash receipt locked")
 expect(copy(p).expeditions[1].stage==2,"persistent lock")
 local tiers={};for seed=1,1000 do local a={seed=seed,level=1,tier=1,kind=1};tiers[E.roll(a,1)]=true end
 local cnt=0;for _ in pairs(tiers) do cnt+=1 end;expect(cnt>=5,"reward rarity varies")
 print("PASS 1.5.3 expeditions: ten assignments, actor departure, intel speed, return, real unique trade weapons, exact cash, refused and uncertain receipts, repeatability and rarity")

 local v=B.new();expect(V.points(v,2)==0 and V.rank(v,2)==1,"old save zero rep")
 for i=1,100 do V.add(v,2,9000) end
 expect(V.points(v,2)==400 and V.points(v,1)==400 and V.points(v,3)==0 and V.rank(v,2)==4 and V.salePrice(v,2,1000)==1075,"rank and separate specialist")
 expect(V.points(copy(v),2)==400 and not B.decode(B.encode(v).."\nVR,2,1"),"persistent rep and corrupt duplicate")
 local x
 for i=1,80 do local k,z=debug.getupvalue(tickfn,i);if k=="X" then x=z;break end;if not k then break end end
 expect(x~=nil,"unified runtime")
 -- Re-open in English, then select actual specialist via controller.
 unloadfn("removed");stored.settings_v1.language=1;reload();for i=1,45 do step() end
 for i=1,80 do local k,z=debug.getupvalue(tickfn,i);if k=="X" then x=z;break end;if not k then break end end
 step(stored.settings_v1.bindKeys.inventory);step("TAB");expect(x.store.gallery and has("Rourke") and has("Father Ash"),"actual portraits directory: "..tostring(x.screen.tab).." "..table.concat(drawn," / "):sub(1,500).." LOG "..table.concat(log," | "):sub(-1000))
 step("RIGHT");step("ENTER");expect(x.store.vendor==2 and not x.store.gallery,"actual arms vendor")
 for _,row in ipairs(x.store.rows) do expect(row.specialist==2,"weapons-only merchandise") end
 step(nil,"B");expect(x.store.gallery and x.store.vendorCursor==2,"controller gallery return")
 for i=1,5 do step("RIGHT") end;step("ENTER");expect(x.store.vendor==7,"Wrench selected")
 step("/");x.store.query="GENERATOR FUEL";x.store.search=false;x.store:refresh()
 expect(x.store.rows[1] and x.store.rows[1].id=="hideout_fuel","fuel offer available")
 local key=string.format("fieldkit.pack.%08X",charId)
 local old=assert(B.decode(storyBlobs[key]));local oldPoints=V.points(old,7);local oldFuel=old.supplies.hideout_fuel or 0
 local oldBank=bank;bank=100000;step("ENTER");step("ENTER")
 local new=assert(B.decode(storyBlobs[key]));expect(new.supplies.hideout_fuel==oldFuel+1 and V.points(new,7)>oldPoints,"real successful fuel purchase earns vendor reputation")
 step("ESCAPE");expect(x.store.gallery and x.store.vendorCursor==7,"return after transaction")
 bank=oldBank
 for i=1,8 do step("RIGHT") end;step("ENTER");expect(x.store.vendor==9 and x.store.section==4,"priest goes directly to extraction")
 step("ESCAPE");expect(x.store.gallery and x.store.vendorCursor==9,"priest back to overview")
 step("ESCAPE");noPage()
 -- The same purchased canister transfers into the saved tank via real page dispatch.
 bank=100000;step("C");expect(x.activateMenu("hideout",false),"open Hideout");step()
 expect(has("BASE OF OPERATIONS") and has("GENERATOR FUEL") and has("MODULES"),"real map page")
 if H.level(new,1)==0 then step("ENTER");step("ENTER") end
 local beforeTank=assert(B.decode(storyBlobs[key]));expect(H.level(beforeTank,1)>0,"actual build power plant")
 step(nil,"DPAD_UP");step(nil,"A")
 local afterTank=assert(B.decode(storyBlobs[key]));expect(H.tank(afterTank)==H.tank(beforeTank)+1 and afterTank.supplies.hideout_fuel==beforeTank.supplies.hideout_fuel-1,"real controller canister transfer persisted")
 step("DOWN");step("ENTER");local batch=assert(B.decode(storyBlobs[key]));expect(batch.hideout[1].output==3 and H.tank(batch)==H.tank(afterTank)-1,"real batch uses saved fuel")
 step("ESCAPE");noPage();bank=oldBank
 print("PASS 1.5.4 actual Hideout: purchased fuel, built room, page rendering, controller insertion, saved batch")
 print("PASS 1.5.4 vendor back: controller and keyboard, preserve selected vendor, priest and close")
 print("PASS 1.5.3 vendors: nine portraits, specialist filter, priest routing, per-character reputation, rank sale benefit, save validation")
end
do
 local I,H=mod("fieldkit_industry"),mod("fieldkit_hideout")
 local function round(p)return assert(B.decode(B.encode(p)),"industrial save round trip") end
 local all=B.new();all.hideout={}
 for i=1,#H.defs do all.hideout[i]={level=3,left=0,output=0} end
 all.hideoutFuel=50
 for i=1,#I.blueprints do
  all.supplies[I.bpId(i)]=1;all=assert(I.learn(all,B,i));expect(not I.learn(all,B,i),"blueprint consumed once")
 end
 all=round(all)
 local total=0
 for _,id in ipairs(I.order) do
  local d=I.recipes[id]
  expect(d.weapon or B.byId[d.out],"recipe output verified "..id)
  local p=B.copy(all)
  for _,v in ipairs(d.inputs) do expect(B.byId[v[1]],"recipe ingredient verified "..v[1]);p.supplies[v[1]]=v[2] end
  local n=assert(I.start(p,B,id,1,d.weapon and 1234 or 0,false,function()return true end,false))
  expect(n.hideoutFuel<p.hideoutFuel,"fuel reservation")
  local key=d.module*10+1
  expect(not I.collect(n,B,key),"premature collect refused")
  n=round(n);n.industry.jobs[key].left=0
  if not d.weapon then
   local before=n.supplies[d.out] or 0
   local finished=assert(I.collect(n,B,key))
   expect((finished.supplies[d.out] or 0)==before+d.qty and not I.collect(finished,B,key),"exact output once")
   local full=B.copy(n);full.supplies[d.out]=B.byId[d.out].max
   expect(not I.collect(full,B,key) and full.industry.jobs[key],"full inventory retains output")
  else
   expect(not I.collect(n,B,key,function()return nil,"unavailable" end) and n.industry.jobs[key],"weapon failure retains reserved job")
  end
  total+=1
 end
 local p=B.copy(all);p.supplies.ind_gpu=2
 p=assert(I.gpu(p,B,true));p=assert(I.gpu(p,B,true));p.industry.run=true
 local balance=0;local credited=0;local refused=false
 local cb={get=function()return p end,commit=function(n)if refused then return false end;p=round(n);return true end,notice=function()end,ready=function()return true end,bank=function()return balance end,credit=function(n)balance+=n;credited+=1;return balance end}
 local r=I.new(B,cb)
 for j=1,60 do r:tick(1,"char",false) end
 expect(p.hideoutFuel==50 and balance==0,"no offline mining")
 for j=1,60 do r:tick(1,"char",true) end
 expect(p.hideoutFuel==49 and p.industry.amount==900 and balance==0,"two GPUs reserve one fuel")
 local old=p.industry.left;p.industry.power=false
 for j=1,30 do r:tick(1,"char",true) end;expect(p.industry.left==old,"master power pauses")
 p.industry.power=true
 for j=1,old+17 do r:tick(1,"char",true) end
 expect(balance==900 and credited==1 and p.industry.earned==900,"verified exact once Buck Me deposit")
 p.industry.run=false;r=I.new(B,cb)
 for j=1,50 do r:tick(1,"char",true) end;expect(credited==1,"restart cannot repeat receipt")
 print("PASS Industry: "..total.." recipe inputs/outputs, blueprints, fuel reservation, restart, full backpack, GPU and confirmed Buck Me mining")
end

do
 local I,H=mod("fieldkit_industry"),mod("fieldkit_hideout")
 local function round(p)return assert(B.decode(B.encode(p))) end
 local p=B.new();p.hideout={};p.packLevel=10
 for i=1,#H.defs do p.hideout[i]={level=3,left=0,output=0} end
 p.hideoutFuel=50
 local vendors={AMD=0,Intel=0,NVIDIA=0}
 for i=2,#I.gpus do
  local g=I.gpus[i];local d=B.byId[g[1]]
  expect(d.gpu==i and d.price==g[4] and not d.lootOnly and d.sell<d.price,"GPU merch registration "..g[2])
  vendors[g[8]]=vendors[g[8]]+1
  expect(B.add(p,"supply",g[1],1),"pack purchase delivery "..g[2])
  p=assert(I.gpu(p,B,true,i));expect(I.count(p,i)==1 and (p.supplies[g[1]] or 0)==0,"exact model installation")
  p=round(p);expect(I.count(p,i)==1,"model persisted")
  p=assert(I.gpu(p,B,false,i));expect(I.count(p,i)==0 and p.supplies[g[1]]==1,"exact model removal")
  p=round(p);expect(B.take(p,"supply",g[1],1),"model preserved")
 end
 expect(vendors.AMD==5 and vendors.Intel==1 and vendors.NVIDIA==5,"requested exact manufacturer counts")
 local legacy=B.copy(p);legacy.supplies.ind_gpu=2;legacy=assert(I.gpu(legacy,B,true));legacy=assert(I.gpu(legacy,B,true))
 legacy.industry.left=100;legacy.industry.amount=900;legacy.industry.run=true
 local old=round(legacy);expect(old.industry.amount==900 and I.count(old,1)==2,"legacy active cycle unchanged")
 expect(not I.gpu(old,B,false,1),"cycle prevents GPU removal")
 expect(not B.decode(B.encode(old).."\nIG,8,3"),"reject too many typed GPUs")
 local id=I.gpus[8][1];p.supplies[id]=12
 for i=1,12 do p=assert(I.gpu(p,B,true,8)) end
 expect(not I.gpu(p,B,true,8),"rack capacity guard")
 local hash,watts,reward,fuel=I.rig(p)
 expect(hash==2688 and watts==5280 and reward==20160 and fuel==3,"flagship rack exact hash, watts and fuel")
 p=round(p);expect(I.count(p,8)==12 and I.count(p,1)==0,"typed rack survives reload")
 expect(not B.decode(B.encode(p).."\nIG,8,1"),"duplicate GPU ledger rejected")
 local balance,calls,notice,refuse=0,0,"",false
 local cb={get=function()return p end,commit=function(n)if refuse then return false end;p=round(n);return true end,ready=function()return true end,notice=function(n)notice=n end,bank=function()return balance end,credit=function(n)balance+=n;calls+=1;return balance end,
 pool=function()return {{label="Verified test pistol",hash=1234,kind="side"}} end}
 local r=I.new(B,cb,H);p.industry.run=true;p.hideoutFuel=2
 for j=1,30 do r:tick(1,"test",true) end
 expect(p.hideoutFuel==2 and p.industry.amount==0 and I.status(p)=="FUEL LOW","insufficient fuel prevents start")
 p.hideoutFuel=50;refuse=true
 for j=1,5 do r:tick(1,"test",true) end
 expect(p.hideoutFuel==50 and p.industry.amount==0,"failed reservation retains fuel")
 refuse=false;r:holdRefill()
 for j=1,9 do r:tick(1,"test",true) end
 expect(p.hideoutFuel==50 and p.industry.amount==0,"post-refill grace preserves full tank before new automatic cycle")
 for j=1,5 do r:tick(1,"test",true) end
 expect(p.hideoutFuel==47 and p.industry.amount==reward,"power draw reserves exact canisters")
 expect(not I.gpu(p,B,false,8),"mixed rack remains immutable during cycle")
 for j=1,I.cycle+20 do r:tick(1,"test",true);if calls>0 then break end end
 expect(balance==reward and calls==1 and p.industry.earned==reward,"confirmed model-based payout")
 p.industry.run=false;r=I.new(B,cb,H);for j=1,30 do r:tick(1,"test",true) end;expect(calls==1,"GPU payout reload once")
 for i=1,#H.defs do
  r:openStation(i);expect(r.scope==i,"station selector")
  r.section=2;for _,row in ipairs(r:rows(p)) do expect(row.d.module==i,"station recipe scope") end
  r.section=3;for _,row in ipairs(r:rows(p)) do expect(row.d.module==i,"station queue scope") end
  r.section=6;local rows=r:rows(p);expect(#rows==1 and rows[1].facility==i,"all facilities have batch tables")
 end
 r:overview();r.section=6;expect(#r:rows(p)==#H.defs,"global batch table")
 r:openStation(1);r.section=6
 local press="confirm";r:input({bind=function(k)return k==press end})
 expect(p.hideout[1].output==9,"station batch uses existing production")
 print("PASS GPU registry: 11 unique models, old active cycle, exact typed transfer, capacity, malformed save, hash, fuel, confirmed payout, no repeat, 28 station tables")
end
do
 local I,H=mod("fieldkit_industry"),mod("fieldkit_hideout")
 local key=string.format("fieldkit.pack.%08X",charId)
 local prior=storyBlobs[key];local origBank,origWallet=bank,wallet
 local p=B.new();p.packLevel=10;p.hideout={}
 for i=1,#H.defs do p.hideout[i]={level=3,left=0,output=0} end
 p.hideoutFuel=30;p.supplies.hideout_fuel=2
 unloadfn("removed");storyBlobs[key]=B.encode(p);bank=1000000;wallet=1000000
 reload();for i=1,45 do step() end
 local x
 for i=1,80 do local k,z=debug.getupvalue(tickfn,i);if k=="X" then x=z;break end;if not k then break end end
 step("C");expect(x.activateMenu("shop",false),"GPU shop opened");step()
 mod("fieldkit_vendors").select(x.store,7);x.store:refresh();step()
 for i=2,#I.gpus do
  local d=I.gpus[i];x.store.query=d[2]:upper();x.store.index=1;x.store:refresh()
  local selected;for j,row in ipairs(x.store.rows) do if row.id==d[1] then selected=j;break end end
  expect(selected,"individual Wrench GPU offer "..d[2]);x.store.index=selected
  local price=x.store.rows[selected].price;local funds=wallet+bank
  step("ENTER");step("ENTER")
  local s=assert(B.decode(storyBlobs[key]))
  expect(s.supplies[d[1]]==1 and wallet+bank==funds-price,"actual shop transaction "..d[2])
 end
 step("ESCAPE");step("ESCAPE");step("C");expect(x.activateMenu("hideout",false),"base management");step()
 x.hideout.index=18;step()
 expect(has("OPEN BITCOIN FARM") and has("BATCH TABLE"),"obvious Bitcoin entry")
 step("ENTER");expect(has("HASH RATE") and has("POWER DRAW") and has("MODULE BATCHES"),"mining dashboard")
 x.hideout.industry.index=4;step("ENTER");expect(assert(B.decode(storyBlobs[key])).hideoutFuel==31,"dashboard fuel input")
 for i,row in ipairs(x.hideout.industry:rows(assert(B.decode(storyBlobs[key])))) do if row.gpu==8 then x.hideout.industry.index=i;break end end;step("ENTER");expect(I.count(assert(B.decode(storyBlobs[key])),8)==1,"actual typed rack install")
 step("DELETE");expect(I.count(assert(B.decode(storyBlobs[key])),8)==0,"actual typed rack removal")
 local before=assert(B.decode(storyBlobs[key]));local savedWallet,savedBank=wallet,bank
 local units,cost=H.refillQuote(before,B,x.talentPrice)
 expect(units==19 and cost==units*x.talentPrice(B.byId.hideout_fuel),"live exact cost quote")
 for i,row in ipairs(x.hideout.industry:rows(before)) do if row.paidRefill then x.hideout.industry.index=i;break end end
 step();expect(has("BUY REFILL") and has("$"..cost),"Bitcoin dashboard paid refill visible")
 wallet=cost-1;bank=cost-1;step("ENTER");step("ENTER")
 expect(wallet==cost-1 and bank==cost-1 and H.tank(assert(B.decode(storyBlobs[key])))==31,"both accounts insufficient; no debit or fill")
 wallet=savedWallet;bank=savedBank
 step("Q");expect(has("BASE OF OPERATIONS"),"return to overview")
 step(nil,"DPAD_UP");step(nil,"DPAD_RIGHT");step(nil,"DPAD_RIGHT")
 expect(x.hideout.fuelAction==3 and has("BUY REFILL"),"controller selects paid generator refill")
 step(nil,"A");expect(wallet==savedWallet and has("CONFIRM REFILL"),"preview does not debit")
 rejectBankPackSave=true;step(nil,"A");rejectBankPackSave=false
 expect(wallet==savedWallet and bank==savedBank and H.tank(assert(B.decode(storyBlobs[key])))==31,"failed generator refill save restores cash")
 step(nil,"Y");step(nil,"Y")
 local filled=assert(B.decode(storyBlobs[key]));expect(H.tank(filled)==50 and wallet==savedWallet-cost and bank==savedBank and filled.supplies.hideout_fuel==before.supplies.hideout_fuel and x.hideout.industry.refillGrace==10,"cash refill exact debit, context routes to paid refill, no backpack change")
 step(nil,"A");step(nil,"A");expect(wallet==savedWallet-cost,"full tank cannot debit again")
 step("DOWN");x.hideout.index=1;step();step("ENTER")
 local batch=assert(B.decode(storyBlobs[key]));expect(H.tank(batch)<50 and batch.hideout[1].left>0,"production uses purchased fuel")
 x.hideout.index=7;step();expect(has("OPEN STATION"),"visible workshop entry")
 step(nil,"X");expect(x.hideout.industryPage and x.hideout.industry.scope==7 and x.hideout.industry.section==2,"controller opens workshop recipes")
 expect(has("Workshop") and has("PRODUCTION QUEUE"),"station title and queue tab rendered")
 step("Q");expect(has("BASE OF OPERATIONS"),"return from station")
 x.hideout.index=1;step();expect(has("POWER GRID") and has("75000 W"),"visible generator rating")
 step("DELETE");expect(x.hideout.industry.section==7 and has("POWER HISTORY") and has("GENERATOR CAPACITY"),"power grid station and graph")
 expect(has("BUY REFILL"),"Power grid paid refill row")
 local v=wallet;local u,c=H.refillQuote(assert(B.decode(storyBlobs[key])),B,x.talentPrice)
 step("ENTER");step("ENTER");expect(wallet==v-c and H.tank(assert(B.decode(storyBlobs[key])))==50,"Power grid refill via keyboard")
 local P=I.grid
 -- Purchase and charge through the shipped Power Grid controls.
 x.hideout.industry.index=3;step("ENTER");local funds=wallet+bank;step("ENTER")
 local n=assert(B.decode(storyBlobs[key]));expect(P.bank(n).count==1 and wallet+bank==funds-P.batteryPrice,"paid battery expansion persisted")
 x.hideout.industry.index=4;step("ENTER");n=assert(B.decode(storyBlobs[key]))
 expect(P.bank(n).charge==5 and H.tank(n)==47,"charge installed battery from fuel")
 x.hideout.industry.index=2;step("ENTER");n=assert(B.decode(storyBlobs[key]));expect(P.source(n)=="BATTERY","generator off selects battery backup")
 x.hideout.industry.index=2;step("ENTER");n=assert(B.decode(storyBlobs[key]));expect(P.source(n)=="GENERATOR","generator resumes")
 print("PASS battery Power Grid UI purchase, charge, persisted bank and source switch")
 step("Q");expect(has("BASE OF OPERATIONS"),"power grid return")
 x.hideout.index=3;step();step("ENTER")
 local s=assert(B.decode(storyBlobs[key]));expect(H.tank(s)<50,"next batch reserves fuel")
 x.hideout.index=18;step();step("ENTER")
 for i,row in ipairs(x.hideout.industry:rows(s)) do if row.paidRefill then x.hideout.industry.index=i;break end end
 local cash=wallet;local miss,price=H.refillQuote(s,B,x.talentPrice)
 local funds=bank;local useBank=stored.settings_v1.payBuckMe
 if useBank then wallet=price-1 end
 step("ENTER");step("ENTER")
 expect(H.tank(assert(B.decode(storyBlobs[key])))==50 and (useBank and bank==funds-price and wallet==price-1 or not useBank and wallet==cash-price),"Bitcoin Farm direct paid refill using selected account if cash insufficient")
 wallet=cash
 step("Q")
 step("ESCAPE");for i=1,80 do step() end
 expect(#x.hideout.industry.history>0,"real simulated gameplay samples recorded")
 step("C");expect(x.activateMenu("hideout",false),"reopen base")
 step("ESCAPE");unloadfn("removed");storyBlobs[key]=prior;bank=origBank;wallet=origWallet;reload();for i=1,45 do step() end
 print("PASS GPU shop: all 11 real simulated vendor transactions, exact payment, mining UI, controller workshop entry, station return")
 print("PASS paid generator refill: controller and keyboard across base, Power Grid and Bitcoin Farm; exact wallet debit, bank isolation, save rollback, full tank guard, preserved backpack, subsequent production")
end

do
 local I,H=mod("fieldkit_industry"),mod("fieldkit_hideout")
 local P=I.grid
 local p=B.new();p.hideout={};p.packLevel=10;p.hideoutFuel=50
 for i,d in ipairs(H.defs) do p.hideout[i]={level=3,left=30,output=d[7]*3} end
 p.industry={power=true,run=true,gpus=12,models={[8]=12},left=600,amount=20160,stage=0,earned=0,serial=0,blueprints={},jobs={}}
 local modules={};for id,d in pairs(I.recipes) do modules[d.module]=id end
 for m,id in pairs(modules) do for j=1,3 do p.industry.jobs[m*10+j]={recipe=id,qty=1,left=30,pause=false} end end
 local g=I.meter(p)
 expect(P.maximum==62025 and g.demand==P.maximum and g.capacity==75000 and g.available==12975,"every existing facility and recipe slot plus max GPU rack fits")
 expect(g.used==g.standby+g.batch+g.craft+g.mining and g.mining==5280,"exact sum of load categories")
 local sum=0;for _,v in ipairs(g.rows) do sum+=v.used end;expect(sum==g.used,"exact station totals")
 local j=p.industry.jobs[71];local before=g.used;j.pause=true;g=I.meter(p)
 expect(g.used==before-P.defs[7][3]*3,"paused production consumes no active slot power")
 j.pause=false;j.left=0;expect(I.meter(p).used==g.used,"ready output draws no active power")
 j.left=30;p.industry.run=false;expect(I.meter(p).used==before-5280,"paused mining draws no GPU power")
 p.industry.run=true;p.industry.power=false;g=I.meter(p)
 expect(g.used==0 and g.available==0 and g.demand==before,"master off retains demand but draws no power")
 p.industry.power=true;p.hideout[1].level=1;g=I.meter(p)
 expect(g.capacity==30000 and g.overload and not I.admit(p),"lower rating detects overload")
 p.hideout[3].left=0;p.hideout[3].output=0
 local n=H.start(p,B,3);expect(not n and p.hideoutFuel==50 and p.hideout[3].output==0,"overload legacy batch rejected before fuel debit")
 p.industry.jobs[31]=nil;p.supplies.ind_chemical=5
 local n=I.start(p,B,26,1,0,false,nil,false);expect(not n and p.hideoutFuel==50 and p.supplies.ind_chemical==5 and not p.industry.jobs[31],"overload recipe rejected before material debit")
 p.industry.left=0;p.industry.amount=0
 local commits=0;local r=I.new(B,{get=function()return p end,commit=function(n)p=n;commits+=1;return true end,ready=function()return true end,notice=function()end},H)
 r:tick(1,"grid",true);expect(commits==0 and p.hideoutFuel==50 and p.industry.amount==0 and I.status(p)=="POWER LIMIT","overload prevents mining reservation")
 for i=1,65 do P.sample(r.history,g) end;expect(#r.history==60,"bounded graph history")
 r:bind("other");expect(#r.history==0,"history isolated by character")
 print("PASS Power grid: full 62025 W peak fits 75000 W, accurate facility totals, paused and ready jobs, no master-off draw, atomic capacity checks, isolated bounded history")
end

do
 local H=mod("fieldkit_hideout")
 local p=assert(H.upgrade(B.new(),B,1));p.hideoutFuel=32
 p.supplies.hideout_fuel=4
 local price,charges,money=300,0,100000
 local ui={};local cb={fuelPrice=function()return price end,notice=function()end,purchase=function(n,cost,label,forceWallet)
  expect(forceWallet and cost>0,"cash payment is explicit")
  charges+=1;money-=cost;p=assert(B.decode(B.encode(n)));return true
 end}
 expect(not H.refillQuote(B.new(),B),"unbuilt plant cannot purchase")
 local u,c=H.refillQuote(p,B);expect(u==18 and c==5400,"base price")
 expect(not H.refillQuote(p,B,function()return 0 end),"bad price rejected")
 H.confirmRefill(ui,p,B,cb);expect(charges==0,"first confirm quote only")
 price=275;H.confirmRefill(ui,p,B,cb);expect(charges==0,"price change requires new confirmation")
 p.hideoutFuel=35;H.confirmRefill(ui,p,B,cb);expect(charges==0,"tank change requires new confirmation")
 expect(H.confirmRefill(ui,p,B,cb) and charges==1 and money==100000-15*275 and H.tank(p)==50 and p.supplies.hideout_fuel==4,"exact missing units delivered and persisted")
 expect(not H.confirmRefill(ui,p,B,cb) and charges==1,"full tank prevents repeat")
 print("PASS paid refill quotes: existing item price, discount, changing tank/price re-confirmation, invalid price and unbuilt/full tank guards")
end

do
 local I,F=mod("fieldkit_intel"),mod("fieldkit_factions")
 local s=I.blank();local a=I.totals(s);expect(a.population>0 and a.healthy==a.population,"new intelligence ledger")
 local n,d=I.advance(s,0);expect(d.cases==0 and d.deaths==0,"zero share no modeled infections")
 n,d=I.advance(s,50);expect(d.cases>0 and I.totals(n).infected>0 and I.totals(s).infected==0,"initial fictional epidemic; source unchanged")
 for j=1,120 do
  local old=I.totals(n);n,d=I.advance(n,100);local t=I.totals(n)
  expect(t.healthy>=0 and t.infected>=0 and t.dead>=old.dead and t.healthy+t.infected+t.dead==t.population,"population conserved")
 end
 expect(I.decode(I.encode(n)).step==121 and not I.decode(I.encode(n).."D 1 1 1\n"),"persist modeled data; reject duplicate district")
 local a1={x=100,y=100,u=.25,v=.75};local a2={x=4100,y=4100,u=.75,v=.25}
 local cal=I.calibration(a1,a2);local u,v=I.project(cal,2100,2100)
 expect(math.abs(u-.5)<.000001 and math.abs(v-.5)<.000001 and not I.calibration(a1,a1) and not I.project(cal,20000,100),"georeference interpolation and bounds")
 local store={};local refuse=false
 local host={storage={get=function(k)return store[k] end,set=function(k,v)if refuse then return false end;store[k]=v;return true end}}
 local f=F.new(host,function()return false end,function()end);f:bind(1)
 f.active=true;f.war=true
 expect(f:commit({rep={},zones={["1:2"]=2}}),"actual claim")
 expect(f:warDeath(1,2),"actual war loss")
 local r=I.new(host,f,function()end);local cfg={enabled=true,outbreak=true,outbreakShare=60};local ob={active=true}
 for i=1,5 do r:tick(1,cfg,ob,true,true,false) end
 expect(r.s.step==1 and #r.history==1,"animated page updates while gameplay paused")
 local rec={role="zombie"};r:observeDeath(rec);r:observeDeath(rec)
 expect(r.s.observed==1 and r.s.deadInfected==1,"confirmed tracked deaths counted once")
 f.sector="3:4";local owner=f:owner(f.sector);f.localCounts={[owner]=4};r:survey()
 local sum=r:summary()
 expect(#sum.sites==2 and sum.counts[2]==1 and sum.losses[1]==1,"verified warfare claims/losses and surveyed sector")
 expect(f:commit({rep={},zones={["1:2"]=3}}),"capture transfers ownership")
 sum=r:summary();expect(sum.counts[2]==0 and sum.counts[3]==1,"capture visible without parallel faction ledger")
 refuse=true;for i=1,5 do r:tick(1,cfg,ob,true,true,false) end;expect(r.s.step==1 and r.saveFailed,"failed storage leaves model unchanged")
 refuse=false;for i=1,5 do r:tick(1,cfg,ob,true,true,false) end
 expect(r.s.step==2 and I.decode(store["fieldkit.intel.v1"]).observed==1,"retry persists observed telemetry")
 cfg.outbreak=false;for i=1,5 do r:tick(1,cfg,ob,true,true,false) end;expect(r.s.step==2,"disabled outbreak freezes model")
 r.section=4;r.mapAvailable=true
 local function press(k,x,y)r:input({bind=function(q)return q==k end},function()return x,y end,false)end
 press("context");r.cursor.u=.25;r.cursor.v=.75;press("confirm",100,100)
 press("context");r.cursor.u=.75;r.cursor.v=.25;press("confirm",4100,4100)
 local saved=I.decode(store["fieldkit.intel.v1"]);expect(saved.a and saved.b and I.calibration(saved.a,saved.b),"map anchors persist")
 local c={1,1,1,1};local p={background=c,panel=c,dark=c,card=c,selected=c,border=c,accent=c,warning=c,text=c,muted=c};local images=0
 for i=1,4 do r.section=i;r.index=1;r:draw(function(x,y,w,h)expect(w>=0 and h>=0 and x>=0 and y>=0 and x+w<=1600 and y+h<=900,"intel rect bounds")end,function()end,p,1,function(_,_,s)return s end,function()images+=1;return true end,function()end,ob,cfg,function(k)return k end) end
 expect(images==4,"all four intelligence views render reference map")
 print("PASS outbreak intelligence: finite conserved model, persistence, actual faction claims and losses, death dedupe, calibration, four views")
end

do
 local S,P,I=mod("fieldkit_character_stats"),mod("fieldkit_progress"),mod("fieldkit_implants")
 local p,pack=P.new(),B.new();local a,b=S.critical(p,pack,0,true)
 expect(a==.05 and b==1.5,"baseline crit")
 p.attrs[6]=1000;pack.implants={[25]=1000};pack.implantActive={[2]=5}
 local c,d=S.critical(p,pack,10000,true);expect(c>a and c<=.35 and d>b and d<=2.5,"bounded crit from marksmanship, weapon, optic")
 local hp,writes=100,0;local shooting,refuse=true,false
 local r=S.new(function(n,s,...)
  if n=="PED::IS_PED_SHOOTING" then return true,shooting end
  if n=="ENTITY::GET_ENTITY_HEALTH" then return true,hp end
  if n=="ENTITY::SET_ENTITY_HEALTH" then if refuse then return false end;local _,v=...;hp=v;writes+=1;return true end
  return false
 end,function()end)
 r:prepare(p,pack,10000,123,"player",true,true,.1,true)
 expect(r:hit("enemy",20,0)>0 and r.hits==1 and hp<100 and writes==1,"confirmed critical applies exact HP loss")
 expect(r:hit("enemy",20,1)==0 and r:hit("player",20,0)==0 and writes==1,"chance and self guard")
 refuse=true;expect(r:hit("enemy",20,0)==0 and r.hits==1,"native refusal not counted")
 refuse=false;hp=2;expect(r:hit("enemy",100,0)==1 and hp==1,"native kill attribution preserved")
 shooting=false;r:prepare(p,pack,10000,123,"player",true,true,2,true)
 expect(r:hit("enemy",20,0)==0,"expired firing evidence")
 r:prepare(p,pack,10000,123,"player",true,false,.1,true)
 expect(r:hit("enemy",20,0)==0,"menu critical disabled")
 print("PASS character critical: actual readback, base and progression formula, caps, source timing, refusal, nonlethal and menu guards")
end

do
 local P=mod("fieldkit_powers");local jumping,falling,vz,writes=false,false,0,0
 local h={native={available=function()return true end,handle_valid=function() return true end,call=function(n,s,...)
  if n=="ENTITY::GET_ENTITY_VELOCITY" then return 0,0,vz end
  if n=="PED::IS_PED_JUMPING" then return jumping end
  if n=="PED::IS_PED_FALLING" then return falling end
  if n=="PED::IS_PED_ON_FOOT" then return true end
  if n=="PED::IS_PED_SWIMMING" or n=="PED::IS_PED_RAGDOLL" then return false end
  if n=="ENTITY::SET_ENTITY_VELOCITY" then local _,_,_,z=...;vz=z;writes+=1;return end
  if n=="PED::_SET_TOTAL_PED_DAMAGE_MODIFIER" then return end
  return nil
 end}}
 local power=P.new(h,function()end);local stat={any=true,armor=.35,jump=12,flight=false,punch=1}
 local input={allowMove=true,jump=false}
 power:update("p",stat,.016,input,false);jumping=true;vz=2;power:update("p",stat,.016,input,false)
 expect(vz==12 and writes==1,"normal jump applies without remapped flight key")
 power:update("p",stat,.016,input,false);expect(writes==1,"one boost for same jump")
 input.allowMove=false;power:update("p",stat,.016,input,false);expect(power.armor==.65,"passive defense retained in menu")
 jumping=false;falling=false;input.allowMove=true;power:update("p",stat,.016,input,false)
 jumping=true;vz=1;power:update("p",stat,.016,input,false);expect(writes==2 and vz==12,"next jump independently boosted")
 print("PASS powered movement: native normal jump one-shot, repeated jump and passive armor in menu")
end

do
 local P=mod("fieldkit_powers")
 local pos={0,0,50};local gravity,ragdoll,frozen,collision=true,true,false,true;local checks=0
 local function native(n,s,...)
  local h,a,b,c=...
  if n=="PED::IS_PED_ON_FOOT" then return true end
  if n=="PED::IS_PED_RAGDOLL" or n=="PED::IS_PED_SWIMMING" or n=="ENTITY::GET_ENTITY_COLLISION_DISABLED" then return false end
  if n=="ENTITY::GET_ENTITY_COORDS" then return pos[1],pos[2],pos[3] end
  if n=="PED::SET_PED_CAN_RAGDOLL" then ragdoll=a;return end
  if n=="ENTITY::SET_ENTITY_HAS_GRAVITY" then gravity=a;return end
  if n=="ENTITY::SET_ENTITY_COLLISION" then collision=a;return end
  if n=="ENTITY::FREEZE_ENTITY_POSITION" then frozen=a;return end
  if n=="CAMERA::GET_GAMEPLAY_CAM_ROT" then return 0,0,0 end
  if n=="ENTITY::GET_ENTITY_HEIGHT_ABOVE_GROUND" then return 10 end
  if n=="SHAPETEST::START_SHAPE_TEST_CAPSULE" then checks+=1;return checks end
  if n=="SHAPETEST::GET_SHAPE_TEST_RESULT" then buffer.writei32(a,0,0);return 2 end
  if n=="ENTITY::SET_ENTITY_COORDS_NO_OFFSET" then pos={a,b,c};return end
  if n=="ENTITY::SET_ENTITY_VELOCITY" or n=="STREAMING::REQUEST_COLLISION_AT_COORD" then return end
 end
 local host={native={available=function()return true end,handle_valid=function()return true end,call=native}}
 local b=B.new();b=assert(B.setUpgrade(b,123,"feet",2,true))
 local stat=P.stats(b,{{type="clothing",kit=123,kind="feet"}})
 expect(stat.flight and stat.jump==12 and not P.stats(b,{{type="clothing",kit=456,kind="feet"}}).flight,"flight tied to verified equipped upgraded kit")
 local power=P.new(host,function()end);local input={allowMove=true,toggleFlight=true,forward=0,right=0,up=1,boost=false}
 power:update("player",stat,.05,input,false);input.toggleFlight=false
 for i=1,10 do power:update("player",stat,.05,input,false) end
 expect(power.flight and not gravity and not ragdoll and frozen and collision and checks>0 and pos[3]>50,"flight acquires locks, rises through native swept path")
 power:reset();expect(not power.flight and gravity and ragdoll and not frozen and collision,"flight teardown restores locks")
 print("PASS flight: per-kit ownership, native collision sweep, lift and release")
end

do
 local S,P,I=mod("fieldkit_character_stats"),mod("fieldkit_progress"),mod("fieldkit_implants")
 local p,pack=P.new(),B.new()
 pack.implants={[35]=1000};pack.implantActive={[3]=5}
 local r=S.new(function()return false end,function()end);r.enabled=true
 r.record={valid=true,mods={maxHealth=2},am={resist=.45,infection=.55},armorApplied=.55,stat={armor=.45,jump=12,punch=2,flight=true},weaponLevel=100,weapon="Test weapon",weaponMultiplier=1.5,body={vestLevel=100,helmetLevel=20},ctx={healthy=true},eq={xp=.1},run=.45}
 local effects={props={[4]={base=200},[2]={capacity=100}},status={[4]="LIVE"},global={}}
 local x={characterIndex=1,progress={ready=true,profile={health=600,maxHealth=600,entityMaxHealth=600,pedMaxHealth=600,stamina=125,maxStamina=150,focusMeter=75,armor=25},effects=effects},
   artifacts={equipped=function()return nil end},gear={setCount=function()return 0 end},med={slow=0,melee=0},effects={active={},time=0},
   radiation={drawMeter=function()end},outbreak={active=true,exposure=20,hunger=87,hydration=66},talentMods={},
   Talent={definitions={}},talentModules=function()return {} end,bindName=function(k)return k end}
 local c={1,1,1,1};local pal={background=c,panel=c,accent=c,text=c,muted=c,selected=c,card=c,dark=c,warning=c,border=c}
 local seen={};local strokes=0
 local function rect(x,y,w,h)expect(x>=0 and y>=0 and w>=0 and h>=0 and x+w<=1600 and y+h<=900,"character detail rectangle bounds") end
 local function stroke(x,y,u,v,c,w)expect(x>=0 and y>=0 and u<=1600 and v<=900 and w>0,"stat icon stroke bounds");strokes+=1 end
 local function txt(x,y,s,z)expect(type(s)=="string" and type(z)=="number","character text and fit size");seen[s]=true end
 for i=1,5 do r.page=i;r.offset=0;r:draw(x,p,pack,{{kind="armor",label="Test vest",kit=42}},{name="Jason"}, {implants=true,trauma=true},rect,txt,function()end,pal,function(s,z,w)return z end,"",stroke) end
 expect(strokes>100,"unique original stat icon geometry rendered")
 expect(seen["600.0 / 600.0  +400.0"] and seen["125.0 / 150.0  +50.0"] and seen["5.0%"] and seen["Undying Engine / Lv 1000"] and seen["Weapon / Sharpened Edge x1"],"live vitals, critical chance, equipped implant and equipment talents rendered")
 r:open();r.page=1;r:input({bind=function(k)return k=="left" end});expect(r.page==5,"detail tab wraps backward")
 r:input({bind=function(k)return k=="right" end});expect(r.page==1,"detail tab wraps forward")
 r:input({bind=function(k)return k=="right" end});expect(r.page==2,"detail input")
 r:input({bind=function(k)return k=="confirm" end});expect(r.focus=="attributes","explicit attribute focus")
 expect(not r:input({bind=function(k)return k=="right" end}),"attribute upgrade input passed through")
 r:input({bind=function(k)return k=="context" end});expect(r.focus=="details","switch back to tabs")
 r:input({bind=function(k)return k=="confirm" end},true);expect(r.focus=="details","protected view remains read only")
 r:input({bind=function()return false end,statsScrollPad=function(k)return k=="next" end});expect(r.offset==12,"controller scrolling")
 print("PASS character detail UI: all five pages, actual values, equipped talents, controller input and bounded layout")
end

-- Independent player entity/ped maximums and Focus availability. Exercise the
-- real progression coordinator and native profile reader with split readbacks.
do
 local P=mod("fieldkit_progress")
 local ped="0x0000000000000001"
 local h,ec,pc=100,100,120
 local meter,enabled=0,false
 local refusals,writes=false,0
 local function call(n,s,...)
  local a,b,c=...
  if n=="ENTITY::GET_ENTITY_MAX_HEALTH" then expect(s=="h,b->i32" and b==false,"entity cap ABI");return true,ec end
  if n=="PED::GET_PED_MAX_HEALTH" then return true,pc end
  if n=="PED::SET_PED_MAX_HEALTH" then pc=b;return true end
  if n=="ENTITY::SET_ENTITY_MAX_HEALTH" then expect(s=="h,i32->","existing cap setter ABI");writes+=1;if not refusals then ec=b;h=math.min(h,100) end;return true end
  if n=="ENTITY::GET_ENTITY_HEALTH" then return true,h end
  if n=="ENTITY::SET_ENTITY_HEALTH" then h=b;return true end
  if n=="PLAYER::IS_SPECIAL_ABILITY_ENABLED" then return enabled~=nil,enabled end
  if n=="PLAYER::_GET_PLAYER_SPECIAL_ABILITY_METER" then return meter~=nil,meter end
  if n=="PLAYER::IS_SPECIAL_ABILITY_ACTIVE" then return true,false end
  if n=="PLAYER::_CHANGE_PED_SPECIAL_ABILITY_METER" then error("locked/unknown Focus must not be written") end
  return false
 end
 local host={native={available=function()return true end,handle_valid=function(v)return v==ped end}}
 local r=P.runtime(host,call,function()end)
 r.player=ped;r.char=0x072B3FF4
 local p=P.new();local mods={maxHealth=2,artifactHP=true}
 r.effects:tick(ped,r.char,p,0,true,true,0,mods)
 expect(ec==300 and pc==300 and h==300 and r.effects.status[4]=="LIVE","separate entity cap corrected; full HP follows actual total")
 r:readProfile(0);expect(r.profile.maxHealth==300 and r.profile.entityMaxHealth==300 and r.profile.pedMaxHealth==300,"linked Character readbacks")
 expect(r.profile.focusMeter==0 and r.profile.focusEnabled==false,"zero Focus meter shown even with locked ability")
 r.effects:tick(ped,r.char,p,0,true,false,0,mods);expect(ec==300 and writes==1,"no repeat or compounding")
 h=70;r.effects:tick(ped,r.char,p,0,true,false,0,{maxHealth=3,artifactHP=true});expect(ec==400 and h==70,"injured HP not filled by upgrades")
 r.effects:reset();expect(ec==100 and pc==120 and h==70,"independent baselines restored on disable")
 refusals=true;r.effects:tick(ped,r.char,p,0,true,false,0,mods)
 expect(ec==100 and r.effects.status[4]=="NOT CONFIRMED","no optimistic success if entity refuses cap")
 r:readProfile(0);expect(r.profile.maxHealth==100 and r.profile.pedMaxHealth==300,"actual cap stays visible beside ped request")
 local count=writes;r.effects:tick(ped,r.char,p,.25,true,false,0,mods);expect(writes==count,"failed write retry throttled")
 refusals=false;r.effects:reset();expect(pc==120 and ec==100,"partial upgrade restored")
 enabled=nil;meter=45;r:readProfile(0);expect(r.profile.focusMeter==45 and r.profile.focusEnabled==nil,"failed enable check does not hide valid meter")
 meter=nil;enabled=true;r:readProfile(0);expect(r.profile.focusMeter==nil and r.profile.focusEnabled==true,"failed meter not confused with locked ability")
 meter=-1;r:readProfile(0);expect(r.profile.focusMeter==nil,"invalid negative measurement not shown as Focus")
 p.attrs[3]=2;enabled=false;meter=20;r.effects:tick(ped,r.char,p,.5,true,true);expect(r.effects.status[3]=="FOCUS LOCKED","locked charge is refused")
 enabled=nil;r.effects:tick(ped,r.char,p,.5,true,true);expect(r.effects.status[3]=="FOCUS AVAILABILITY UNKNOWN","unreadable unlock gate not labelled locked")
 enabled=true;meter=nil;r.effects:tick(ped,r.char,p,.5,true,true);expect(r.effects.status[3]=="FOCUS READBACK UNAVAILABLE","meter failure reported separately")
 print("PASS split health caps and Focus: entity fallback, full/injured HP, restoration, rejected writes, throttling, zero/locked/unknown/unavailable Focus")
end
do
 local H,I=mod("fieldkit_hideout"),mod("fieldkit_industry");local P=I.grid
 local p=B.new();p.hideout={}
 for i=1,#H.defs do p.hideout[i]={level=3,left=0,output=0} end
 p.hideoutFuel=50
 for j=1,10 do local q,c=P.buyBattery(p,B);expect(c==2500,"battery pricing");p=assert(q) end
 expect(not P.buyBattery(p,B) and P.bankCapacity(p)==50,"ten installed battery limit")
 p=assert(P.charge(p,B,true));expect(P.bank(p).charge==50 and H.tank(p)==25,"charge bank at two energy units per canister")
 p=assert(B.decode(B.encode(p)));expect(P.bank(p).count==10 and P.bank(p).charge==50,"battery save roundtrip")
 expect(not B.decode(B.encode(p).."\nHB,1,2,1"),"reject duplicate battery record")
 local n=B.copy(p);n.powerBank.charge=51;expect(not B.decode(B.encode(n)),"reject overflow battery charge")
 p.supplies.ind_gpu=1;p=assert(I.gpu(p,B,true));p.industry.run=true;p.industry.power=false
 expect(P.source(p)=="BATTERY" and not P.charge(p,B,true),"generator not required for use but required for charging")
 local n=assert(H.start(p,B,3));expect(H.tank(n)==25 and P.bank(n).charge==49,"legacy batch uses stored charge instead of fuel")
 n.supplies.ind_chemical=1;local q=assert(I.start(n,B,26,1,0,false,nil,false));expect(P.bank(q).charge==48 and H.tank(q)==25,"recipe uses battery energy")
 p=q;local balance=0
 local cb={get=function()return p end,commit=function(v)p=assert(B.decode(B.encode(v)));return true end,ready=function()return true end,notice=function()end,bank=function()return balance end,credit=function(v)balance+=v;return balance end}
 local r=I.new(B,cb,H)
 for j=1,40 do r:tick(1,"pack",true,true) end
 expect(p.industry.amount==0 and P.bank(p).charge==48,"no automatic new fuel reservations while base open")
 for j=1,15 do r:tick(1,"pack",true) end
 expect(p.industry.amount>0 and P.bank(p).charge==47 and H.tank(p)==25,"mining on battery reserves stored energy")
 p.powerBank.charge=0;local left=p.industry.left
 for j=1,left+30 do r:tick(1,"pack",true) end
 expect(balance>0 and p.industry.amount==0 and H.tank(p)==25,"prepaid mining completes and pays after charge exhausted")
 p=assert(P.toggleBackup(p,B));expect(P.source(p)=="OFF","backup disabled stops battery output")
 expect(not H.start(p,B,4),"depleted bank cannot start new work")
 print("PASS battery ledger: ten slot cap, charge conservation, malformed save rejection, batch/recipe/mining, menu reservation pause, final payout, backup switch")
end
do
 local S=mod("fieldkit_settings");local prior=stored.settings_v1
 for _,device in ipairs({"keyboard","controller"}) do
  unloadfn("removed");stored.settings_v1=S.defaults();reload();for j=1,45 do step() end
  local x
  for j=1,80 do local k,z=debug.getupvalue(tickfn,j);if k=="X" then x=z;break end;if not k then break end end
  expect(x and x.activateMenu("settings",false),"open settings")
  x.pausePage=device=="keyboard" and 5 or 6;local rows=x.pauseRows()
  for j,row in ipairs(rows) do if row[1]=="clearAllBindings" then x.pauseIndex=j;break end end
  for j=1,4 do step() end
  expect(has(device=="keyboard" and "Clear all keyboard controls" or "Clear all controller controls"),"clear button visible")
  step("ENTER");expect(has("CONFIRM CLEAR"),"clear confirmation visible")
  step("ENTER");local own=device=="keyboard" and "bindKeys" or "bindPads"
  for _,a in ipairs(S.actions) do expect(stored.settings_v1[own][a[1]]=="NONE","actual clear all "..a[1]) end
  expect(S.hasAccess(stored.settings_v1),"other device retains access")
 end
 unloadfn("removed");stored.settings_v1=prior;reload();for j=1,45 do step() end
 print("PASS actual keyboard/controller Settings clear-all rows, two-step confirmation and persistence")
end

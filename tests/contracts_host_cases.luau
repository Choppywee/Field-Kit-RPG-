-- Exercise the actual Contracts module against the persistent backpack and
-- deterministic native fixture. World motion, actors and currency are simulated.
do
 local C=mod("fieldkit_contracts")
 local B=mod("fieldkit_backpack")
 local S=mod("fieldkit_settings")
 local F=mod("fieldkit_factions")
 local function check(a,b) expect(a,"Contracts: "..b) end
 local player,enemy,other,survivor,vehicle,driver=string.rep("p",16),string.rep("e",16),string.rep("o",16),string.rep("s",16),string.rep("v",16),string.rep("d",16)
 local function fixture()
  local q={p=B.new(),funds=100,credits=0,save=true,killer=player,positions={},models={},dead={},controlled=false}
  q.positions[player]={x=100,y=200,z=20}
  q.cfg=S.defaults();q.cfg.outbreak=true;q.cfg.outbreakFactions=true;q.cfg.contractMap=false
  q.cfg.contractHUD=true
  local f={active=true,rep=function(_,id)return id==2 and -50 or 20 end,owner=function()return 2 end,hostile=function(_,rec)return rec.faction==2 end,claimContract=function(_,cell,owner)q.claimed=owner;return true end}
  local o={ordered={},records={},active=true,factions=f,response={units={}}}
  function o:contractActor(h)return q.positions[h]~=nil and not q.dead[h] end
  function o:isInfected(h)return self.records[h] and self.records[h].role=="zombie" or false end
  function o:canRecruit(h)return h==survivor end
  function o:detachAlly(h)q.detached=h;self.records[h]=nil;return true end
  function o.response:contractVehicle(v,h)return v==vehicle and h==driver end
  q.o=o
  local host={native={handle_valid=function(h)return q.positions[h]~=nil end}}
  function q.call(n,sig,...)
   local h,x,y,z=...
   if n=="ENTITY::GET_ENTITY_COORDS" then local p=q.positions[h];if p then return true,p.x,p.y,p.z end
   elseif n=="ENTITY::IS_ENTITY_DEAD" then return true,q.dead[h]==true
   elseif n=="ENTITY::GET_ENTITY_MODEL" then return true,q.models[h] or 123
   elseif n=="PED::GET_PED_SOURCE_OF_DEATH" then return true,q.killer
   elseif n=="PATH::GET_APPROX_HEIGHT_FOR_POINT" then return true,20
   elseif n=="PATH::_FIND_CLOSEST_NAVMESH_POINT" then return true,h,x,y
   elseif n=="TASK::TASK_FOLLOW_TO_OFFSET_OF_ENTITY" then q.controlled=true;return true
   elseif n=="TASK::CLEAR_PED_TASKS" then q.controlled=false;return true end
   return false
  end
  q.r=C.newRuntime(host,B,q.call,{get=function()return q.p end,commit=function(p)if not q.save then return false end
   local copy=assert(B.decode(B.encode(p)));q.p=copy;return true end,notice=function(s)q.notice=s end,outdoor=function()return true end,blocked=function()return false end,
   balance=function()return q.funds,1,"Wallet" end,read=function()return q.funds end,credit=function(_,n)q.credits=q.credits+1;if q.refuse then return q.funds end;q.funds=q.funds+n;if q.uncertain then return nil end;return q.funds end})
  function q:tick(gameplay,seconds)
   for i=1,math.max(1,math.floor((seconds or .5)*2)) do self.r:begin(.5,player,"character:1",true,self.cfg,self.o,gameplay~=false);self.r:tick() end
  end
  function q:accept(k)
   self:tick(false);check(self.r:accept(C.offers(C.state(self.p))[k]),"accept type "..k);return self.p.contracts.active[#self.p.contracts.active]
  end
  function q:entry()return self.p.contracts.active[1] end
  function q:move(h,p)self.positions[h]={x=p.x,y=p.y,z=p.z} end
  function q:at(p)self:move(player,p) end
  function q:actor(h,role,special,faction,armed)
   self:move(h,self.positions[player]);local rec={h=h,pos=self.positions[h],role=role,special=special,faction=faction,armed=armed}
   self.o.records[h]=rec;self.o.ordered[#self.o.ordered+1]=rec;return rec
  end
  function q:kill(a,role,special,faction)
   self.r:begin(.5,player,"character:1",true,self.cfg,self.o,true)
   for i=1,a.goal do self.r:death({h=enemy,role=role,special=special,faction=faction,pos=self.positions[player]},self.positions[player]) end
   self.r:flush()
  end
  function q:paid(a)
   self:tick(true,12)
   check(self.p.contracts.completed==1 and #self.p.contracts.active==0 and self.funds==100+a.price and self.credits==1,"exact single payout for "..a.kind)
   self:tick(true,12);check(self.credits==1,"no repeated payout")
  end
  return q
 end
 local q=fixture()
 check(#C.offers(C.new())==10 and C.offer(1,1,99).goal==50 and C.offer(1,5,99).goal==500,"ten offers and difficulty")
 check(B.decode(B.encode(B.new())).contracts==nil,"legacy saves")
 local a=q:accept(1);q.killer=other;q:kill(a,"zombie");check(q:entry().progress==0,"exclude other killer")
 q.killer=player;q:kill(a,"zombie");q:paid(a)
 q=fixture();a=q:accept(2);local rec=q:actor(enemy,"human",nil,2,true);q:tick(true)
 check(q.r.targets[a.id] and q.r.targets[a.id].h==enemy,"mark hostile field commander")
 q.r:death(rec,q.positions[player]);q.r:flush();q:paid(a)
 q=fixture();a=q:accept(3)
 check(not q.r:turnIn(a),"recovery requires site proximity")
 q:at(a.site);check(q.r:turnIn(a),"recover packages")
 local item=({"rare_kit","medkit","ammo_cache"})[a.seed%3+1]
 check(q.p.supplies[item]>=a.goal,"actual supply delivery");q:paid(a)
 q=fixture();a=q:accept(4);q:actor(survivor,"human",nil,3,false);q:tick(true)
 check(q.detached==survivor and q.controlled and q.o.contractProtected==survivor,"protect and follow survivor")
 q:at(a.site);q:move(survivor,a.site);q:tick(true);q:paid(a)
 q=fixture();a=q:accept(5);q:at(a.site);q:kill(a,"zombie");q:tick(true,45);q:paid(a)
 q=fixture();a=q:accept(6)
 check(not q.r:turnIn(a),"missing sample denial")
 check(B.add(q.p,"supply","lazarus_tissue",a.goal),"sample grant")
 local mutant=math.max(0,a.rank-2);if mutant>0 then check(B.add(q.p,"supply","lazarus_mutation",mutant),"mutant grant") end
 check(q.r:turnIn(a) and q.p.supplies.lazarus_tissue==0,"consume sample exactly");q:paid(a)
 q=fixture();a=q:accept(7);q:kill(a,"zombie","boss");q:paid(a)
 q=fixture();a=q:accept(8);q:at(a.site);q:kill(a,"human",nil,2);q:tick(true,45)
 check(q.claimed==2,"territory claim through faction ledger");q:paid(a)
 q=fixture();a=q:accept(9);q:move(vehicle,q.positions[player]);q:move(driver,q.positions[player]);q.o.response.units[vehicle]={v=vehicle,h=driver,kind="military"}
 q:tick(true);for i=1,math.ceil(a.goal/20)+1 do local p={x=100+i*20,y=200,z=20};q:at(p);q:move(vehicle,p);q:tick(true) end
 q:paid(a)
 q=fixture();a=q:accept(10);q:kill(a,"zombie","boss");check(q:entry().stage==0 and not q.r:turnIn(q:entry()),"black ops requires actual materials")
 check(B.add(q.p,"supply","lazarus_mutation",a.rank) and B.add(q.p,"supply","lazarus_core",1),"black ops material grant")
 check(q.r:turnIn(q:entry()),"complete classified objective");q:paid(a)
 print("PASS Contracts: all ten objective handlers, actual pack transactions, confirmed attribution, survivor escort, faction claim, convoy travel, exact cash and no repeat")
 q=fixture();a=q:accept(1);q:kill(a,"zombie");q.save=false;check(not q.r:pay(q:entry()) and q.credits==0,"save before credit")
 q.save=true;q.refuse=true;check(not q.r:pay(q:entry()) and q:entry().stage==1 and q.funds==100,"refused credit retry state")
 q.refuse=false;q.uncertain=true;check(not q.r:pay(q:entry()) and q:entry().stage==2,"ambiguous credit reserve")
 q.p=assert(B.decode(B.encode(q.p)));q:tick(true,30);check(q.credits==2 and q.funds==100+a.price and q:entry().stage==2,"uncertain receipt persisted with no retry")
 check(q.r:abandon(a.id) and q.p.contracts.failed==1,"explicit dismiss")
 q=fixture();for i=1,5 do q:accept(1) end
 check(not q.r:accept(C.offers(C.state(q.p))[1]),"five active limit")
 local good=B.encode(q.p);check(B.encode(assert(B.decode(good)))==good,"all active ledger records roundtrip")
 check(not B.decode(good.."\nCA,1,1,1,1,0,0,0,0,0,0,0"),"reject corrupt extra")
 q.cfg.contracts=false;q:tick(true);check(not q.r.enabled and not q.o.contractActive and #q.p.contracts.active==5,"disabled preserves active contracts")
 print("PASS Contracts: legacy migration, five-active cap, save/receipt reservation, credit refusal, uncertainty across reload, corruption rejection and disabled preservation")
end
-- Actual main menu dispatch, controller selection, persistence and currency bridge.
do
 local C=mod("fieldkit_contracts")
 unloadfn("removed")
 local k=string.format("fieldkit.pack.%08X",charId)
 local p=B.new();p.contracts=C.new()
 local offer=C.offers(p.contracts)[6]
 p.supplies.lazarus_tissue=offer.goal;p.supplies.lazarus_mutation=math.max(0,offer.rank-2)
 storyBlobs[k]=B.encode(p)
 stored.settings_v1.enabled=true;stored.settings_v1.backpack=true;stored.settings_v1.contracts=true
 stored.settings_v1.showCharacter=true;stored.settings_v1.freeRoam=true;stored.settings_v1.payBuckMe=true
 mission=false;extra.cutscene=false;inVehicle=false;falling=false
 reload();for j=1,55 do step() end
 local function menu()
  step("C");step(nil,"LB");for j=1,4 do step() end
  step(nil,"LB");step(nil,"LB");step(nil,"LB");tab("FIELDKIT / CONTRACTS")
 end
 menu()
 for i=1,5 do step(nil,"DPAD_DOWN") end
 local funds=bank;step(nil,"A")
 local saved=assert(B.decode(storyBlobs[k]))
 expect(saved.contracts.active[1].kind==6 and saved.contracts.active[1].price==offer.price,"actual Contracts tab accepts Research with controller")
 step(nil,"A");saved=assert(B.decode(storyBlobs[k]))
 expect(saved.contracts.active[1].stage==1 and saved.supplies.lazarus_tissue==0 and bank==funds,"actual turn-in consumes samples and reserves payout")
 step(nil,"A");saved=assert(B.decode(storyBlobs[k]))
 expect(saved.contracts.completed==1 and #saved.contracts.active==0 and bank==funds+offer.price,"actual cash account credit and completion")
 step("ESCAPE");unloadfn("removed");reload();for j=1,55 do step() end
 menu();expect(has("1 COMPLETE") and bank==funds+offer.price,"actual restart preserves contract completion and cash")
 step("ESCAPE")
 print("PASS Contracts actual main tab: controller accept, inventory turn-in, BUCK ME cash payment, persistence after reload")
end

;(function()
 local C,M,B=mod("fieldkit_colony"),mod("fieldkit_colony_ui"),mod("fieldkit_backpack")
 local p=B.new();local w,b=2000,5000;local calls=0;local fail,saveFail=false,false
 local cb={get=function()return p end,commit=function(n)if saveFail then return false end;local raw=B.encode(n);local v,why=B.decode(raw);if not v then print(raw) end;p=assert(v,why);return true end,balance=function()return w,b end,money=function(i,delta)calls+=1;if fail and i==2 then return end;if i==1 then w+=delta else b+=delta end end}
 local function trade(a,i,n,all)
  local q,f=M.quote(p,100,w,b,a,i,n,all);assert(q,f);return M.transact(B,cb,p,q,f)
 end
 assert(trade(1,1,500) and w==1500 and b==5500 and #p.fx.history==1)
 assert(trade(2,1,100) and w==1600 and b==5400)
 for i=1,3 do
  local start=b;assert(trade(3,i,1000));assert(b==start-1000 and p.fx.currency[i]>0)
  assert(trade(4,i,10,true) and p.fx.currency[i]==0)
 end
 local oldW,oldB=w,b;fail=true;assert(not trade(1,1,50) and w==oldW and b==oldB and not p.fx.pending)
 fail=false;saveFail=true;local before=calls;assert(not trade(1,1,50) and calls==before);saveFail=false
 assert(not M.quote(p,100,w,b,3,1,1000000,false))
 assert(C.rate(1,0)==1/1.0677 and C.rate(2,0)==82 and C.rate(3,0)==7.1355/1.0677 and C.rate(2,5)~=82)
 local q,f=assert(M.quote(p,101,w,b,3,2,100,false));assert(f.day==1)
 p.fx=f;p.fx.pending=q;p=assert(B.decode(B.encode(p)));assert(p.fx.pending.units==q.units)
 p=M.finish(B,p,q);assert(p.fx.currency[2]==q.units and not p.fx.pending)
 print("PASS 1.8 bank: exact wallet/BUCK ME debit-credit, three FX wallets, sale, day rollover, persisted receipts, rollback, refusal without debit")
end)()

;(function()
 local B,C,Map=mod("fieldkit_backpack"),mod("fieldkit_colony"),mod("fieldkit_intel")
 local p=B.new();p.colony=C.newColony(951);local s=p.colony
 assert(#s.people==5 and #s.sites==40)
 local f={};local maxMil,minZ=0,301
 for i,a in ipairs(s.sites) do f[a.owner]=true;if a.owner==1 then maxMil=math.max(maxMil,a.pop) elseif a.owner==6 then minZ=math.min(minZ,a.pop) end;assert(C.siteName(i,s.seed)~=C.siteName(i%40+1,s.seed)) end
 for i=1,6 do assert(f[i],"every faction represented") end
 assert(maxMil<minZ and C.sitePower({owner=1,pop=20})>C.sitePower({owner=6,pop=100}))
 s.levels[1]=10;s.levels[2]=10;s.levels[3]=10;s.people[1].name="Tomas";s.name="Last Haven";s.people[1].armed=true;s.people[1].level=1000;s.people[1].left=6
 local old=C.strength(s);for i=1,6 do C.advance(s,false,function()return false end,false,true,2,Map.districts) end
 assert(s.people[1].left==0 and #s.people==6 and C.strength(s)>old)
 for i=1,100 do C.advance(s,true,function(a,b)return a~=b end,true,true,10,Map.districts) end
 assert(#s.people<=100 and s.radiation>=0 and s.radiation<=100)
 local moved=0;for i,a in ipairs(s.sites) do if a.owner~=C.newColony(951).sites[i].owner then moved+=1 end end;assert(moved>0)
 assert(C.neighbors(1,2,Map.districts) and C.neighbors(1,5,Map.districts) and not C.neighbors(1,37,Map.districts))
 p.companionProfiles={[1]={loyalty=80,morale=75,skill=19,role=3,injury=20,arms=1,missions=9,name="Maya"}}
 p=assert(B.decode(B.encode(p)));assert(p.colony.name=="Last Haven" and p.colony.people[1].name=="Tomas" and p.colony.people[1].level==1000 and p.companionProfiles[1].name=="Maya")
 local corrupt=B.encode(p):gsub("X8W,1,%d+,%d+","X8W,1,99,10");assert(not B.decode(corrupt))
 assert(not B.decode(B.encode(p):gsub("X8P,1,%d+,","X8P,1,1001,")))
 print("PASS 1.8 settlement: five starting settlers, all six factions, 40 locations, housing growth, expeditions, attack and defense, territorial war, character save and malformed rows")
end)()

;(function()
 local B,C=mod("fieldkit_backpack"),mod("fieldkit_colony")
 local p=B.new();assert(B.add(p,"supply","ration",9));assert(B.add(p,"ammo",1001,25))
 local q=assert(C.stashMove(B,p,"supply","ration",5,true));assert(q.supplies.ration==5 and p.supplies.ration==10 and q.stash.ration==5)
 q=assert(C.stashMove(B,q,"ammo",1001,25,true));assert(not q.ammo[1001] and q.stash.a000003E9==25)
 q=assert(B.decode(B.encode(q)));local a=assert(C.stashMove(B,q,"supply","ration",5,false));assert(a.supplies.ration==10 and not a.stash.ration)
 assert(not C.stashMove(B,a,"ammo",1001,26,false));assert(not C.stashMove(B,a,"supply","ration",0,true))
 local full=B.copy(p);full.stash={ration=1999};assert(not C.stashMove(B,full,"supply","ration",2,true))
 print("PASS 1.8 stash: separate capacity, exact partial stack moves, ammo persistence, invalid quantities and limit refusal")
end)()

;(function()
 local G=mod("fieldkit_gear")
 local store={};local falling,air,z,height,damage=false,false,0,0,true
 local function call(n,sig,...)
  if n=="ENTITY::GET_ENTITY_CAN_BE_DAMAGED" then return true,damage end
  if n=="ENTITY::SET_ENTITY_CAN_BE_DAMAGED" then local _,v=...;damage=v;return true end
  if n=="PED::IS_PED_FALLING" then return true,falling end
  if n=="ENTITY::IS_ENTITY_IN_AIR" then return true,air end
  if n=="ENTITY::GET_ENTITY_VELOCITY" then return true,0,0,z end
  if n=="ENTITY::GET_ENTITY_HEIGHT_ABOVE_GROUND" then return true,height end
  if n=="ENTITY::SET_ENTITY_VELOCITY" then local h,x,y,v=...;z=v;return true end
  return false
 end
 local g=G.new({storage={get=function(k)return store[k]end,set=function(k,v)store[k]=v;return true end}},call,function()end,cat,mod("fieldkit_model"))
 g:bind(40);local id=tostring(0x7F010603);g.owned[id]=true;g.equipped.feet=id
 assert(not g:fall(40,true,.1) and damage)
 air=true;z=-80;height=320
 for i=1,100 do assert(g:fall(40,true,.1) and not damage and z>=-7.5);z=-12 end
 air=false;z=0;height=0
 assert(g:fall(40,true,.2) and not damage);assert(not g:fall(40,true,.6) and damage)
 falling=true;assert(g:fall(40,true,.1) and not damage);assert(not g:fall(40,false,.1) and damage)
 damage=false;assert(g:fall(40,true,.1));g:releaseFall();assert(not damage,"preserve pre-existing protection")
 print("PASS 1.8 long fall: missing native falling flag, high descent, speed cap, landing grace, disable and original damage flag")
end)()

;(function()
 local X
 for i=1,100 do local n,v=debug.getupvalue(tickfn,i);if n=="X" then X=v;break end end
 assert(X and X.colony)
 if X.pauseOpen then X.closePause() end
 if X.screen.tab then step("ESCAPE");step() end
 for i=1,35 do step() end
 step("I");assert(X.screen.tab)
 X.activateMenu("finance",false);X.colony.financePage=1;step()
 step("Q");step();assert(X.colony.financePage==3 and has("BUCK ME BANK"),"actual bank renderer and local previous")
 step("E");step();assert(X.colony.financePage==1 and has("FIELDKIT / FINANCE"),"back to existing stock page")
 X.activateMenu("hideout",false);X.colony.basePage=1;X.hideout.industryPage=false
 for i=7,3,-1 do
  step("Q");step();assert(X.colony.basePage==i,"base local tab "..i)
  assert(has("FIELDKIT / BASE OF OPERATIONS") and has(({"","","SETTLERS","UPGRADES","TERRITORY","STASH","FARM"})[i]),"base page renderer "..i)
 end
 X.activateMenu("party",false);X.colony.partyPage=1;X.expedition.page=false;step()
 step("Q");step();assert(X.colony.partyPage==3 and has("COMPANION COMMAND"),"actual companion profile render: "..tostring(X.colony.partyPage).." / "..tostring(X.screen.tab).." / "..table.concat(drawn," | "):sub(1,320))
 local before=stored.settings_v1.partyInvincible
 step("DELETE");step();assert(stored.settings_v1.partyInvincible~=before,"actual invincibility action")
 step("DELETE");step();assert(stored.settings_v1.partyInvincible==before)
 step("ESCAPE")
 print("PASS 1.8 actual main render/input: ATM, existing finance, four settlement pages and Party companion protection switch")
end)()

;(function()
 local S=mod("fieldkit_settings")
 local examples={
  {"FIELDKIT / BUCK ME BANK"},
  {"Deposit wallet to BUCK ME"},
  {"Buy foreign currency / EUR","EUR"},
  {"$100  |  DAY 42","$100","42"},
  {"Assignment: Scavenging"},
  {"LV 1000  /  Settlement defense","1000"},
  {"LV 5 / 10   $25000","5","10","$25000"},
  {"Population 120  |  Defense 850","120","850"},
  {"Relationship: Trusted"},
  {"Confirm: Train specialization"},
  {"Confirm: train +10 / $25000","$25000"},
  {"Steadfast / Medical support"},
  {"Assignments completed: 12  |  PgDn deploy / PgUp claim","12"},
  {"Survivor #5 dispatched: Research missions","5"},
  {"ON EXPEDITION / 4m","4"},
  {"5m  /  $3000  /  2 weapons","5","$3000","2"},
  {"Scavenging  /  REWARDS READY  /  $3000 + 2 weapons","$3000","2"},
  {"Companion specialization purchased for $1500 via BUCK ME","$1500","BUCK ME"},
  {"Settlement captured"},
  {"Stash transfer complete"},
  {"FX DAY 42 | Reference: 28 Dec 2026 | Fictional market fluctuations","42","2026"},
  {"Insufficient Wallet funds"},
 }
 for lang=2,8 do
  for _,sample in ipairs(examples) do
   local raw=sample[1];local t=S.translate(raw,lang)
   assert(t~=raw or lang==3 and raw=="FIELDKIT / BUCK ME BANK",lang..": untranslated "..raw)
   assert(not t:find("{%d+}"),lang..": unresolved variable "..t)
   for i=2,#sample do assert(t:find(sample[i],1,true),lang..": lost value "..sample[i].." in "..t) end
   local size=S.fitLabel(raw,lang,28,250)
   assert(size>0 and S.labelWidth(raw,lang,size)<=250.001,lang..": overflow "..t)
   if t:find("[\128-\255]") then
    local n=0;assert(S.drawLocalized({draw_image=function()return false end,draw_rect=function()n+=1 end},lang,0,0,t,14,{1,1,1,1},0),lang..": unsupported glyph "..t);assert(n>0)
   end
  end
  local cfg=S.defaults({language=lang});assert(cfg.language==lang)
  assert(S.translate("Unrecognized CustomName 938",lang)=="Unrecognized CustomName 938")
 end
 assert(S.translate("FIELDKIT / BUCK ME BANK",1)=="FIELDKIT / BUCK ME BANK")
 print("PASS 1.8.1 eight languages: bank/settlement/companion/expedition exact and dynamic localized labels, preserved variables, width, raster refusal glyph fallback and preference migration")
end)()

;(function()
 local X,cfg
 for i=1,200 do
  local n,v=debug.getupvalue(tickfn,i)
  if n=="X" then X=v elseif n=="cfg" then cfg=v end
  if not n then break end
 end
 assert(X and cfg and X.colony)
 local S=mod("fieldkit_settings")
 local original=cfg.language
 local oldImage=fake.ui.draw_image
 local seen={}
 fake.ui.draw_image=function(path,...)
  if path:find("fieldkit_assets/fonts/",1,true) then seen[path]=true;return true end
  if path:find("fieldkit_assets/hideout/",1,true) then return true end
  return oldImage(path,...)
 end
 local pages={{"finance","financePage",3,"FIELDKIT / BUCK ME BANK"},{"hideout","basePage",3,"FIELDKIT / BASE OF OPERATIONS"},{"hideout","basePage",4,"FIELDKIT / BASE OF OPERATIONS"},{"hideout","basePage",5,"FIELDKIT / BASE OF OPERATIONS"},{"hideout","basePage",6,"FIELDKIT / BASE OF OPERATIONS"},{"hideout","basePage",7,"FIELDKIT / BASE OF OPERATIONS"},{"party","partyPage",3,"FIELDKIT / COMPANION COMMAND"},{"party","partyPage",2,"FIELDKIT / PARTY / EXPEDITION"}}
 for lang=1,9 do
  cfg.language=lang
  for _,page in ipairs(pages) do
   X.activateMenu(page[1],false);X.colony[page[2]]=page[3];X.expedition.page=page[1]=="party" and page[3]==2
   seen={};step()
   local expected=S.translate(page[4],lang)
   if expected:find("[\128-\255]") then
    local count=0;for _ in pairs(seen) do count+=1 end
    assert(count>0,"missing raster draw: "..lang.." / "..page[4])
   else assert(has(expected),"missing text: "..lang.." / "..expected) end
   assert(X.screen.tab==page[1],"unexpected page close")
  end
 end
 cfg.language=original;fake.ui.draw_image=oldImage;X.expedition.page=false;step("ESCAPE")
 print("PASS 1.8.1 actual shared UI mock: 72 page/language render combinations, localized raster path and no menu closure")
end)()

;(function()
 local X,cfg
 for i=1,200 do local n,v=debug.getupvalue(tickfn,i);if n=="X" then X=v elseif n=="cfg" then cfg=v end;if not n then break end end
 local S=mod("fieldkit_settings")
 assert(S.defaults().karmaHud and S.defaults({karmaHud=false}).karmaHud==false)
 cfg.language=1;cfg.karmaHud=true
 assert(X.activateMenu("settings",false))
 X.pausePage=3;X.pauseIndex=#X.pauseRows()
 assert(X.pauseRows()[X.pauseIndex][1]=="karmaHud")
 for i=1,5 do step() end
 local before=X.progress.data and X.progress.data.karma
 step("ENTER")
 assert(cfg.karmaHud==false and stored.settings_v1.karmaHud==false)
 assert(not X.progress.data or X.progress.data.karma==before)
 step();step("ESCAPE");step()
 X.xpHud=true;drawn={};X.renderXP();assert(not has("Good") and not has("Evil"))
 cfg.karmaHud=true;drawn={};X.renderXP();assert(has("Good") and has("Evil"))
 print("PASS Karma HUD settings toggle, persistence, render suppression and progression preservation")
end)()

;(function()
 local B,C,M=mod("fieldkit_backpack"),mod("fieldkit_colony"),mod("fieldkit_colony_ui")
 local p=B.new();p.colony=C.newColony(1234);p.supplies.ammo_cache=1
 local cash,bankCash,account=10000,5000,"Wallet"
 local accept,saveFail=true,false
 local msg,key,purchases="",nil,0
 local function commit(n)if saveFail then return false end;p=assert(B.decode(B.encode(n)));return true end
 local cb={get=function()return p end,ready=function()return true end,notice=function(v)msg=v end,commit=commit,purchase=function(n,cost,label)
  purchases+=1;if not accept or saveFail then return false end
  if account=="Wallet" then if cash<cost then return false end;cash-=cost else if bankCash<cost then return false end;bankCash-=cost end
  return commit(n)
 end}
 local r=M.new(B,cb);r.basePage=3
 local X={bind=function(v)return key==v end,paymentLabel=function()return account end}
 local function press(v)key=v;r:baseInput(X);key=nil end
 local a,d=C.strength(p.colony)
 press("confirm");assert(purchases==0 and not p.colony.people[1].armed and r.settlerQuote.index==1)
 press("down");assert(not r.settlerQuote)
 press("confirm");account="BUCK ME";press("confirm");assert(purchases==0 and not p.colony.people[2].armed)
 press("confirm");assert(bankCash==5000-C.settlerArmCost and cash==10000 and p.colony.people[2].armed and p.supplies.ammo_cache==1)
 local aa,dd=C.strength(p.colony);assert(aa>a and dd>d)
 local before=bankCash
 press("up");press("confirm");accept=false;press("confirm");assert(bankCash==before and not p.colony.people[1].armed)
 accept=true;press("confirm");saveFail=true;press("confirm");assert(bankCash==before and not p.colony.people[1].armed)
 saveFail=false;press("right");assert(r.settlerAction==2);press("confirm");assert(p.colony.people[1].armed and (p.supplies.ammo_cache or 0)==0 and bankCash==before)
 press("down");press("down");press("right");press("confirm");assert(not p.colony.people[3].armed and msg=="Requires mixed ammo cache")
 press("remove");assert(p.colony.people[3].left>0);press("confirm");assert(not p.colony.people[3].armed and msg=="Settler is deployed")
 press("up");press("up");account="Wallet";cash=30000;press("confirm");assert(p.colony.people[1].level==1 and cash==30000);press("confirm");assert(p.colony.people[1].level==11 and cash==19750)
 p.colony.people[1].level=1000;local role=p.colony.people[1].role;press("confirm");assert(p.colony.people[1].level==1000 and p.colony.people[1].role~=role)
 assert(p.colony.people[1].armed and p.colony.people[2].armed)
 print("PASS settler armament: per-settler quote, account changes, wallet/BUCK ME, no repeat charge, payment/save refusal, cache and no-cache paths, deployment, training and serialized armed state")
end)()

;(function()
 local X,cfg
 for i=1,200 do local n,v=debug.getupvalue(tickfn,i);if n=="X" then X=v elseif n=="cfg" then cfg=v end;if not n then break end end
 local B,C=mod("fieldkit_backpack"),mod("fieldkit_colony")
 cfg.language=1;cfg.payBuckMe=false
 assert(X.activateMenu("hideout",false));X.colony.basePage=3;X.colony.settler=1;X.colony.settlerAction=1
 for i=1,5 do step() end
 local initial=X.builder.api.get();assert(initial and initial.colony)
 local n=B.copy(initial);n.colony.people[1].armed=false;n.colony.people[1].left=0;n.colony.people[2].armed=false;n.colony.people[2].left=0;n.colony.people[3].armed=false;n.colony.people[3].left=0;assert(X.builder.api.commit(n))
 wallet=10000;bank=10000
 step();assert(has("BUY WEAPON") and has("$2500") and has("USE AMMO CACHE") and has("CHANGE ROLE"))
 step("ENTER");assert(wallet==10000 and has("CONFIRM PURCHASE"));step();step("ENTER");assert(wallet==7500 and X.builder.api.get().colony.people[1].armed)
 step();assert(has("ARMED") and has("TRAIN SETTLER"));step("ENTER");step();assert(wallet==7500 and X.builder.api.get().colony.people[1].level==1,"extra confirmation after arm only previews training")
 step(nil,"DPAD_DOWN");step();cfg.payBuckMe=true
 step(nil,"A");step();assert(bank==10000 and has("CONFIRM PURCHASE"));step(nil,"A");step()
 assert(bank==7500 and wallet==7500 and X.builder.api.get().colony.people[2].armed)
 step(nil,"DPAD_DOWN");step();step(nil,"A");assert(X.colony.settlerQuote~=nil)
 step();step("ESCAPE");step();assert(not X.colony.settlerQuote)
 assert(X.activateMenu("hideout",false));X.colony.basePage=3;step();step("ENTER");step();assert(bank==7500 and not X.builder.api.get().colony.people[3].armed)
 rejectBankPackSave=true;step("ENTER");rejectBankPackSave=false;step()
 assert(bank==7500 and not X.builder.api.get().colony.people[3].armed,"settler purchase refunds actual bank on save refusal")
 bank=0;step("ENTER");step();step("ENTER");step()
 assert(bank==0 and wallet==7500 and not X.builder.api.get().colony.people[3].armed,"settler insufficient account cannot charge wallet")
 local S=mod("fieldkit_settings")
 local samples={"BUY WEAPON","USE AMMO CACHE","CHANGE ROLE","TRAIN SETTLER","Press confirm again to purchase.","Buy a weapon kit with Wallet.","Buy a weapon kit with BUCK ME.","Settler weapon kit purchased for $2500 via BUCK ME","ARMAMENT UNAVAILABLE ON EXPEDITION"}
 for lang=2,8 do
  for _,sample in ipairs(samples) do assert(S.translate(sample,lang)~=sample,lang..":"..sample) end
  for i=1,4 do assert(S.fitLabel(samples[i],lang,14,148)>=10,lang..":"..samples[i]) end
 end
 cfg.payBuckMe=false;step("ESCAPE");step()
 print("PASS eight-language settler armament labels, dynamic account/purchase templates and action-tile width budgets")
 print("PASS actual Settlers UI: visible purchase row, action tiles, keyboard wallet purchase, controller bank purchase, quote cancel on close and no charge before confirmation")
end)()

;(function()
 local B,C,A=mod("fieldkit_backpack"),mod("fieldkit_colony"),mod("fieldkit_farm")
 local p=B.new();p.colony=C.newColony(1234);local s=p.colony
 assert(A.move(6,1,0)==37 and A.move(37,-1,0)==6 and A.move(1,0,-1)==1 and A.move(72,1,1)==72)
 assert(not s.farm and not A.tile(s,1) and C.valid(p))
 assert(A.plant(s,1,1) and A.plant(s,37,1) and not A.plant(s,1,2) and not A.plant(s,73,1))
 s.food=100;s.water=100
 assert(A.tend(s,1) and not A.tend(s,1));A.tick(p,B,C.stashLimit,C.stashTypes)
 assert(s.farm[1].progress==1 and s.water==99 and s.farm[1].care==0 and s.farm[37].progress==0)
 A.tick(p,B,C.stashLimit,C.stashTypes);assert(s.farm[1].progress==1)
 assert(A.assign(s,1,1) and A.assign(s,37,1))
 assert(A.upgrade(s,1));local wa=s.water
 A.tick(p,B,C.stashLimit,C.stashTypes)
 assert(s.farm[1].progress==2 and s.water==wa-1 and s.food==99,"irrigation saves a water unit, livestock uses feed")
 A.tick(p,B,C.stashLimit,C.stashTypes)
 assert(A.ready(1,s.farm[1]) and A.ready(37,s.farm[37]))
 assert(A.assign(s,37,0));local f=s.food
 assert(A.breed(s,37) and s.farm[37].level==2 and s.food==f-4 and s.farm[37].progress==0)
 local before=s.food;A.tick(p,B,C.stashLimit,C.stashTypes)
 assert(s.food==before+18 and s.farm[1].progress==0)
 s.people[1].left=6;A.tick(p,B,C.stashLimit,C.stashTypes);assert(s.farm[1].progress==0 and not A.assign(s,37,1))
 s.people[1].left=0
 for j=2,6 do assert(A.plant(s,j,2));assert(A.assign(s,j,1)) end
 assert(A.plant(s,7,3) and not A.assign(s,7,1))
 s.water=0;A.tick(p,B,C.stashLimit,C.stashTypes);assert(s.farm[1].progress==0)
 assert(A.plant(s,12,6));s.farm[12].progress=4
 p.stash={bandage=2000};assert(not A.harvest(p,12,B,C.stashLimit,C.stashTypes) and s.farm[12].progress==4)
 p.stash.bandage=1999;assert(A.harvest(p,12,B,C.stashLimit,C.stashTypes) and p.stash.bandage==2000 and s.farm[12].progress==0)
 local old=B.encode(p);local decoded=assert(B.decode(old));assert(decoded.colony.farm[37].level==2 and decoded.colony.farm[1].worker==1 and decoded.stash.bandage==2000)
 local copy=B.copy(decoded);copy.colony.farm[1].progress=2;assert(decoded.colony.farm[1].progress==0)
 local legacy=B.encode(p):gsub("X8Y,[^\n]+\n","");local oldsave=assert(B.decode(legacy));assert(not oldsave.colony.farm and oldsave.colony.name==s.name)
 assert(not B.decode(old:gsub("X8Y,1,%d+,%d+,%d+,%d+,%d+","X8Y,1,1,99,1,1,0")))
 assert(not B.decode(old:gsub("X8Y,1,%d+,%d+,%d+,%d+,%d+","X8Y,1,1,0,100,1,0")))
 for j=1,72 do if not A.tile(s,j) then assert(A.plant(s,j,((j-1)%6)+1)) end end
 assert(C.valid(p) and #B.encode(p)<B.maxBytes)
 local all=assert(B.decode(B.encode(p)));for j=1,72 do assert(A.tile(all.colony,j)) end
 print("PASS 1.9 farm model: 72 slots, separate catalogs, care, irrigation, feed, automatic harvest, breeding, assignment cap, deployment pause, scarcity, full stash, copy isolation, legacy migration, corruption and persistence")
end)()

;(function()
 local X,cfg
 for j=1,200 do local n,v=debug.getupvalue(tickfn,j);if n=="X" then X=v elseif n=="cfg" then cfg=v end;if not n then break end end
 local B,C,A,S=mod("fieldkit_backpack"),mod("fieldkit_colony"),mod("fieldkit_farm"),mod("fieldkit_settings")
 cfg.language=1;cfg.payBuckMe=false
 assert(X.activateMenu("hideout",false));X.colony.basePage=1;X.hideout.industryPage=false
 step();step("Q");step();assert(X.colony.basePage==7 and has("CROP FIELDS") and has("LIVESTOCK PENS"))
 local farm=X.colony.farm
 local n=B.copy(X.builder.api.get());n.colony.farm=nil;n.colony.food=500;n.colony.water=500;n.colony.people[1].left=0;assert(X.builder.api.commit(n))
 wallet=10000;bank=10000
 farm.slot=1;farm:reset()
 step(nil,"A");step();assert(farm.mode=="catalog" and has("SELECT RESOURCE"))
 step(nil,"A");step();assert(wallet==10000 and farm.quote and has("CONFIRM PURCHASE AGAIN"))
 step(nil,"A");step();assert(wallet==9550 and A.tile(X.builder.api.get().colony,1).kind==1 and farm.mode=="grid")
 step(nil,"A");step();assert(farm.mode=="actions")
 step(nil,"DPAD_RIGHT");step();step(nil,"A");step();assert(farm.mode=="worker")
 step(nil,"DPAD_DOWN");step();step(nil,"A");step();assert(A.tile(X.builder.api.get().colony,1).worker==1)
 farm:reset();farm.slot=6;step(nil,"DPAD_RIGHT");step();assert(farm.slot==37)
 cfg.payBuckMe=true
 step(nil,"A");step();step(nil,"A");step();assert(bank==10000)
 rejectBankPackSave=true;step(nil,"A");rejectBankPackSave=false;step()
 assert(bank==10000 and not A.tile(X.builder.api.get().colony,37),"verified debit refunded after save refusal")
 step(nil,"A");step();step(nil,"A");step();assert(bank==9150 and A.tile(X.builder.api.get().colony,37).kind==1)
 farm.slot=38;farm:reset();step(nil,"A");step();step(nil,"A");step();assert(farm.quote)
 step("ESCAPE");step();assert(not farm.quote and farm.mode=="grid")
 assert(X.activateMenu("hideout",false));X.colony.basePage=7;farm.slot=1;step()
 -- Execute the actual settlement tick using the existing commit path.
 step("ESCAPE");step()
 local oldStep=X.builder.api.get().colony.step;X.colony.elapsed=29.95;step()
 assert(X.builder.api.get().colony.step==oldStep+1 and A.tile(X.builder.api.get().colony,1).progress==1,"farm runs in active free roam, not open menu")
 assert(X.activateMenu("hideout",false));X.colony.basePage=7;farm.slot=1;step()
 local samples={"LIVESTOCK PENS","CROP PLOT 2-3","ANIMAL PEN 1-2","Confirm farm purchase","Farm plot purchased for $450 via BUCK ME","Farm plots assigned: 6","Breed: 4 food / 2 water","30s care cycle in free roam","Uses settlement food and water","IRRIGATION UPGRADE","Worker unavailable or at assignment limit"}
 for lang=2,9 do
  for _,raw in ipairs(samples) do
   local translated=S.translate(raw,lang)
   assert(translated~=raw and not translated:find("{%d+}"),"untranslated farm text: "..lang..":"..raw)
   local size=S.fitLabel(raw,lang,18,260)
   assert(size>0 and S.labelWidth(raw,lang,size)<=260.001)
   if translated:find("[\128-\255]") then
    local draws=0;assert(S.drawLocalized({draw_image=function()return false end,draw_rect=function()draws+=1 end},lang,0,0,translated,14,{1,1,1,1},0));assert(draws>0)
   end
  end
 end
 local original=cfg.language
 for lang=1,9 do
  cfg.language=lang
  for _,size in ipairs({{1920,1080},{3440,1440},{1280,720}}) do
   viewportW,viewportH=size[1],size[2];drawOps={};captureDraws=true;step();captureDraws=false
   local count=0
   for _,op in ipairs(drawOps) do
    if op[1]=="I" and op[2]:find("fieldkit_assets/settlement/farm_",1,true) then
     count+=1;assert(op[3]>=0 and op[4]>=0 and op[3]+op[5]<=viewportW and op[4]+op[6]<=viewportH)
    end
   end
   assert(count==84,"expected 72 grid images plus 12 catalog images: "..count)
   assert(X.screen.tab=="hideout")
  end
 end
 cfg.language=original;viewportW,viewportH=1920,1080
 if CAPTURE_PREVIEW then
  local n=B.copy(X.builder.api.get());local s=n.colony;s.name="Last Light";s.food=235;s.water=140
  s.farm={}
  for k=1,24 do
   local j=k%7==0 and k+1 or k
   if j<=36 and not A.tile(s,j) then A.plant(s,j,(j-1)%6+1);local t=A.tile(s,j);t.progress=j%(A.def(j,t)[3]+1);if j<=18 then t.worker=math.floor((j-1)/6)+1 end end
  end
  for k=37,52 do A.plant(s,k,(k-37)%6+1);local t=A.tile(s,k);t.progress=k%(A.def(k,t)[3]+1);if k<=48 then t.worker=math.floor((k-37)/6)+4 end end
  assert(X.builder.api.commit(n));farm.slot=9;farm.mode="actions";farm.action=1;viewportW,viewportH=1600,900
  drawOps={};captureDraws=true;step();captureDraws=false
  for _,op in ipairs(drawOps) do
   local fields={};for j,v in ipairs(op) do fields[j]=tostring(v):gsub("|","¦"):gsub("\n"," ") end
   print("FARM_PREVIEW|"..table.concat(fields,"|"))
  end
  viewportW,viewportH=1920,1080
 end
 print("PASS 1.9 actual Farm UI: keyboard tab wrap, controller plot traversal and assignment, confirmed Wallet/BUCK ME buys, failed-save refund, menu-close cancellation, settlement tick, 27 locale/viewports with 84 in-bounds art draws")
 cfg.payBuckMe=false;step("ESCAPE");step()
end)()

;(function()
 local B,C,A=mod("fieldkit_backpack"),mod("fieldkit_colony"),mod("fieldkit_farm")
 local p=B.new();p.colony=C.newColony(955);local s=p.colony
 assert(not s.farmStock and not A.stock(s).auto and A.stock(s).items[1]==0)
 assert(A.buy(s,1,10)==20 and A.buy(s,2,10)==40 and A.buy(s,3,10)==20 and A.buy(s,4,10)==30)
 assert(A.buy(s,5,1)==nil and A.buy(s,1,101)==nil and A.buy(s,1,-1)==nil)
 s.food=0;s.water=0
 assert(A.plant(s,1,1) and A.assign(s,1,1) and A.plant(s,37,1) and A.assign(s,37,1))
 local d=A.demand(s);assert(d[1]==1 and d[2]==1 and d[3]==2 and d[4]==1)
 A.tick(p,B,C.stashLimit,C.stashTypes);local a=A.stock(s)
 assert(A.ready(1,A.tile(s,1)) and A.tile(s,37).progress==1 and a.items[1]==9 and a.items[2]==9 and a.items[3]==8 and a.items[4]==9)
 assert(s.food==0 and s.water==0)
 a.auto=true;a.account=2;a.min={100,100,100,100}
 local copy=B.copy(p);local orig=A.stock(s).items[3]
 local price=A.restock(copy.colony)
 assert(price==2*92+3*8 and A.stock(copy.colony).items[3]==100 and A.stock(copy.colony).items[4]==17 and a.items[3]==orig)
 assert(A.payment(copy.colony)=="bank")
 local enc=B.encode(copy);local decoded=assert(B.decode(enc));assert(A.stock(decoded.colony).auto and A.stock(decoded.colony).account==2 and A.stock(decoded.colony).items[3]==100)
 local line=enc:match("X8Z,[^\n]+");assert(line and not B.decode(enc:gsub(line,line.."\n"..line,1)))
 assert(not B.decode(enc:gsub("X8Z,[^\n]+","X8Z,1,100001,0,0,0,0,0,0,0,0")))
 assert(not B.decode(enc:gsub("X8Z,[^\n]+","X8Z,1,0,0,0,0,0,0,0,0,3")))
 local old=assert(B.decode(enc:gsub("X8Z,[^\n]+\n","")));assert(not old.colony.farmStock and not A.stock(old.colony).auto)
 a.items[1]=100000;assert(not A.buy(s,1,1))
 s.people[1].left=4;assert(A.restock(s)==0)
 print("PASS 2.1.1 farm stock model: capacity, exact prices, farm-first use, growth bonuses, bounded priority order, deployed pause, copy isolation, legacy save, strict record validation and independent account")
end)()

;(function()
 local X,cfg
 for j=1,200 do local n,v=debug.getupvalue(tickfn,j);if n=="X" then X=v elseif n=="cfg" then cfg=v end;if not n then break end end
 local B,C,A,S=mod("fieldkit_backpack"),mod("fieldkit_colony"),mod("fieldkit_farm"),mod("fieldkit_settings")
 cfg.language=1;cfg.shop=true;cfg.payBuckMe=false
 assert(X.activateMenu("hideout",false));X.colony.basePage=7;local farm=X.colony.farm;farm:reset()
 local n=B.copy(X.builder.api.get());n.colony.farm={};n.colony.farmStock=nil;n.colony.people[1].left=0;n.colony.food=0;n.colony.water=0
 assert(A.plant(n.colony,1,1) and A.assign(n.colony,1,1) and A.plant(n.colony,37,1) and A.assign(n.colony,37,1));assert(X.builder.api.commit(n))
 wallet=10000;bank=10000
 step(nil,"Y");step();assert(farm.mode=="supplies" and has("FARM SUPPLIES") and has("AUTO RESTOCK"))
 step(nil,"DPAD_RIGHT");step();assert(farm.quantity==3)
 step(nil,"A");step();assert(farm.quote and wallet==10000)
 step(nil,"A");step();assert(wallet==9900 and A.stock(X.builder.api.get().colony).items[1]==50)
 step(nil,"DPAD_UP");step();assert(farm.supplyRow==10)
 step(nil,"A");step();step(nil,"A");step();assert(A.stock(X.builder.api.get().colony).account==2 and not cfg.payBuckMe)
 step(nil,"DPAD_DOWN");step();step(nil,"DPAD_DOWN");step();assert(farm.supplyRow==2)
 step(nil,"A");step();rejectBankPackSave=true;step(nil,"A");rejectBankPackSave=false;step()
 assert(bank==10000 and A.stock(X.builder.api.get().colony).items[2]==0)
 step(nil,"A");step();step(nil,"A");step();assert(bank==9800 and A.stock(X.builder.api.get().colony).items[2]==50)
 -- Persist a threshold via actual keyboard action, then toggle with controller.
 farm.supplyRow=7;step("RIGHT");step();assert(A.stock(X.builder.api.get().colony).min[3]==25)
 farm.supplyRow=9;step(nil,"A");step();assert(A.stock(X.builder.api.get().colony).auto)
 -- All nine languages and three aspect ratios, including real raster fallback.
 for lang=1,9 do
  cfg.language=lang
  for _,size in ipairs({{1920,1080},{3440,1440},{1280,720}}) do
   viewportW,viewportH=size[1],size[2];drawOps={};captureDraws=true;step();captureDraws=false
   assert(X.screen.tab=="hideout" and farm.mode=="supplies")
   for _,op in ipairs(drawOps) do if op[1]=="I" then assert(op[3]>=0 and op[4]>=0 and op[3]+op[5]<=viewportW+.01 and op[4]+op[6]<=viewportH+.01) end end
  end
  for _,raw in ipairs({"FARM SUPPLIES","SEEDS","FERTILIZER","FARM WATER","ANIMAL FEED","AUTO RESTOCK","Farm preferences saved","Farm stock full","GLOBAL ACCOUNT","FARM ACCOUNT","LOW STOCK"}) do
   local translated=S.translate(raw,lang);if lang~=1 then assert(translated~=raw,raw..":"..lang) end
   local width=S.fitLabel(raw,lang,16,170);assert(width>0 and S.labelWidth(raw,lang,width)<=170.001)
   if translated:find("[\128-\255]") then assert(S.drawLocalized({draw_image=function()return false end,draw_rect=function()end},lang,0,0,translated,14,{1,1,1,1},0)) end
  end
 end
 cfg.language=1;viewportW,viewportH=1920,1080
 local oldBank=bank;local oldStep=X.builder.api.get().colony.step;X.colony.elapsed=29.95;step();assert(bank==oldBank and X.builder.api.get().colony.step==oldStep,"menu cannot trigger automatic restock")
 farm.supplyRow=1;step(nil,"A");step();assert(farm.quote);step(nil,"Y");step();assert(farm.mode=="grid" and not farm.quote)
 -- A visible real free-roam tick orders once, only after regular settlement save.
 step("ESCAPE");step();local b=bank;X.colony.elapsed=29.95;step()
 local a=A.stock(X.builder.api.get().colony)
 assert(bank<b and a.items[3]==25 and a.items[4]==10 and wallet==9900,"independent automatic bank order")
 local saved=assert(B.decode(B.encode(X.builder.api.get())));assert(A.stock(saved.colony).auto and A.stock(saved.colony).min[3]==25)
 assert(X.activateMenu("hideout",false));X.colony.basePage=7;farm:reset();step(nil,"Y");step()
 if CAPTURE_PREVIEW then
  farm.supplyRow=3;farm.quantity=3;viewportW,viewportH=1600,900
  drawOps={};captureDraws=true;step();captureDraws=false
  for _,op in ipairs(drawOps) do local fields={};for j,v in ipairs(op) do fields[j]=tostring(v):gsub("|","¦"):gsub("\n"," ") end;print("FARM_SUPPLY_PREVIEW|"..table.concat(fields,"|")) end
  viewportW,viewportH=1920,1080
 end
 -- Fund refusal leaves regular tick committed and no phantom stock; cooldown prevents retry spam.
 step("ESCAPE");step()
 local empty=B.copy(X.builder.api.get());empty.colony.farm={};empty.colony.people[1].left=0
 empty.colony.food=0;empty.colony.water=0;local ea=A.ensure(empty.colony);ea.items={0,0,0,0};ea.min={0,0,100,100}
 assert(A.plant(empty.colony,1,6) and A.assign(empty.colony,1,1) and A.plant(empty.colony,37,2) and A.assign(empty.colony,37,1));assert(X.builder.api.commit(empty))
 bank=0;local prevStep=empty.colony.step;X.colony.elapsed=29.95;step()
 local after=X.builder.api.get().colony
 assert(after.step==prevStep+1 and bank==0 and A.stock(after).items[3]==0 and A.stock(after).items[4]==0 and X.colony.farmRetry==4,"auto-buy refusal is isolated from regular tick")
 bank=10000;X.colony.elapsed=29.95;step();assert(bank==10000 and X.colony.farmRetry==3,"refusal cooldown")
 assert(X.activateMenu("hideout",false));X.colony.basePage=7;farm:reset();step(nil,"Y");step()
 farm.supplyRow=9;step(nil,"A");step();assert(not A.stock(X.builder.api.get().colony).auto)
 print("PASS 2.1.1 actual farm supplies UI: controller entry/quantity/purchase/account/back/toggle, keyboard threshold, exact bank refund, independent payment, active tick order and persistence; 27 localized viewports")
 cfg.payBuckMe=false;step("ESCAPE");step()
end)()

;(function()
 local B,C,A,Map=mod("fieldkit_backpack"),mod("fieldkit_colony"),mod("fieldkit_farm"),mod("fieldkit_intel")
 local p=B.new();p.colony=C.newColony(1);local s=p.colony
 local first=C.hirePrice(s);assert(first==1500 and C.hire(s) and C.hirePrice(s)==1650)
 for i=7,10 do assert(C.hire(s)) end;assert(not C.hire(s))
 local q=C.claimQuote(s,1,60);assert(q.odds>C.claimQuote(s,1,-60).odds and q.odds>=5 and q.odds<=95)
 local win,loss
 for seed=1,300 do
  local test=C.newColony(seed);test.sites[1]={owner=3,pop=40}
  local a=C.claimQuote(test,1,60);local ok=C.claim(test,1,60)
  if ok and not win then win=test;assert(test.food==30+a.food and test.water==30+a.water)
  elseif ok==false and not loss then loss=test;assert(test.food==25 and test.water==25 and C.injured(test,1)) end
  if win and loss then break end
 end
 assert(win and loss,"bounded deterministic success/failure")
 p.colony=loss;local saved=assert(B.decode(B.encode(p)));assert(saved.colony.campaign.failures==1 and C.injured(saved.colony,1))
 local enc=B.encode(p);local line=enc:match("X8N,[^\n]+");assert(line and not B.decode(enc:gsub(line,line.."\n"..line,1)))
 assert(A.plant(loss,1,1) and not A.assign(loss,1,1))
 local attack=C.strength(loss);for _=1,12 do C.advance(loss,false,function()return false end,false,true,0,Map.districts) end
 assert(not C.injured(loss,1) and C.strength(loss)>attack)
 p.colony=win;local round=assert(B.decode(B.encode(p)));assert(round.colony.campaign.claimed[1]==3 and C.holdings(round.colony,3)==1)
 assert(C.income(win,function()return 60 end)==4 and C.income(win,function()return -60 end)==2)
 assert(not C.claim(win,1,60));C.territoryLost(win,1);win.sites[1]={owner=3,pop=40}
 local r=C.claimQuote(win,1,60);assert(r.food==0 and r.water==0 and win.campaign.lost==1)
 -- Legacy controlled sites retain ownership and get no retroactive one-time grants.
 local legacy=C.newColony(123);legacy.sites[1].owner=7;C.territoryLost(legacy,1);legacy.sites[1].owner=2
 assert(C.claimQuote(legacy,1,0).food==0);p.colony=legacy;assert(B.decode(B.encode(p)))
 -- Force a hostile neighbor takeover through the existing war tick, not a direct loss helper.
 local retaken=false
 for seed=1,100 do
  local war=C.newColony(seed);for i=1,40 do war.sites[i]={owner=1,pop=300} end;war.sites[1]={owner=7,pop=1}
  for _=1,10 do C.advance(war,true,function(a,b)return b==7 end,false,true,0,Map.districts) end
  if war.sites[1].owner~=7 then assert(war.campaign.lost==1);retaken=true;break end
 end
 assert(retaken)
 print("PASS 2.2.0 campaign model: bounded aligned capture odds, wins and injuries, supply rewards, recovery, recapture protection, passive trade, actual hostile takeover, legacy records, corrupt data and housing caps")
end)()

;(function()
 local X,cfg
 for i=1,200 do local n,v=debug.getupvalue(tickfn,i);if n=="X" then X=v elseif n=="cfg" then cfg=v end;if not n then break end end
 local B,C,S=mod("fieldkit_backpack"),mod("fieldkit_colony"),mod("fieldkit_settings")
 cfg.language=1;cfg.payBuckMe=false;cfg.shop=true;wallet=100000
 local p=B.copy(X.builder.api.get());p.colony=C.newColony(201);assert(X.builder.api.commit(p))
 assert(X.activateMenu("hideout",false));X.colony.basePage=3;X.colony.settler=5;step()
 step(nil,"DPAD_DOWN");step();assert(X.colony.settler==6 and has("HIRE SETTLER"))
 local cash=wallet;step(nil,"A");step();assert(wallet==cash and X.colony.settlerQuote.kind=="hire")
 rejectBankPackSave=true;step(nil,"A");rejectBankPackSave=false;step();assert(wallet==cash and #X.builder.api.get().colony.people==5)
 step(nil,"A");step();step(nil,"A");step();assert(wallet==cash-1500 and #X.builder.api.get().colony.people==6)
 X.colony.settler=7;step()
 local function capture(prefix)
  if not CAPTURE_PREVIEW then return end
  viewportW,viewportH=1600,900;drawOps={};captureDraws=true;step();captureDraws=false
  for _,op in ipairs(drawOps) do local fields={};for j,v in ipairs(op) do fields[j]=tostring(v):gsub("|","¦"):gsub("\n"," ") end;print(prefix.."|"..table.concat(fields,"|")) end
  viewportW,viewportH=1920,1080
 end
 capture("SETTLER220")
 X.colony.basePage=5;X.colony.site=1;step()
 assert(has("CAPTURE CHANCE") and has("REWARD FOOD / WATER"));capture("TERRITORY220")
 local old=B.encode(X.builder.api.get());step(nil,"A");step();assert(X.colony.claimQuote and B.encode(X.builder.api.get())==old)
 rejectBankPackSave=true;step(nil,"A");rejectBankPackSave=false;step();assert(B.encode(X.builder.api.get())==old)
 step(nil,"A");step();step(nil,"A");step();local c=X.builder.api.get().colony;assert(c.campaign and c.campaign.wins+c.campaign.failures==1)
 assert(X.activateMenu("factions",false));step();assert(has("HOLDINGS"));capture("FACTION220")
 assert(X.activateMenu("settings",false));X.pausePage=15;X.pauseIndex=1;X.pauseFirst=1;for _=1,4 do step() end
 assert(#S.tabRows==19 and cfg.tab_character and has("TABS"));step(nil,"A");step();assert(not cfg.tab_character and stored.settings_v1.tab_character==false)
 assert(not X.activateMenu("character",false));assert(S.defaults(stored.settings_v1).tab_character==false)
 capture("TABS220")
 step(nil,"A");step();assert(cfg.tab_character)
 for _,row in ipairs(S.tabRows) do cfg[row[1]]=false end
 assert(X.screen:allowed("settings",cfg) and not X.screen:next(1,cfg))
 for _,row in ipairs(S.tabRows) do assert(not X.screen:allowed(row[1]:sub(5),cfg));cfg[row[1]]=true end
 for lang=1,9 do
  cfg.language=lang
  for _,key in ipairs({"TABS","HIRE SETTLER","CAPTURE CHANCE","REWARD FOOD / WATER","RECOVERING","TERRITORIES LOST","ALLIED TRADE BONUS","Hide this tab without disabling its gameplay."}) do
   local translated=S.translate(key,lang);if lang~=1 then assert(translated~=key,key..":"..lang) end
   local fit=S.fitLabel(key,lang,16,170);assert(fit>0 and S.labelWidth(key,lang,fit)<=170.001)
  end
  for _,size in ipairs({{1920,1080},{3440,1440},{1280,720}}) do
   viewportW,viewportH=size[1],size[2];drawOps={};captureDraws=true;step();captureDraws=false
   assert(X.screen.tab=="settings")
   for _,op in ipairs(drawOps) do if op[1]=="I" then assert(op[3]>=0 and op[4]>=0 and op[3]+op[5]<=viewportW+.01 and op[4]+op[6]<=viewportH+.01) end end
  end
 end
 cfg.language=1;viewportW,viewportH=1920,1080;step("ESCAPE");step()
 print("PASS 2.2.0 actual controller hire, save/refund refusal, territory confirmation and rollback, faction connection, 19 persisted tab switches and Settings recovery, nine locales / 27 viewports")
end)()

;(function()
 local B,C,A,Map,M=mod("fieldkit_backpack"),mod("fieldkit_colony"),mod("fieldkit_farm"),mod("fieldkit_intel"),mod("fieldkit_colony_ui")
 local p=B.new();p.colony=C.newColony(42);local s=p.colony
 for _,v in ipairs(s.people) do v.left=6 end
 local q=C.claimQuote(s,1,0);assert(q.attack==0 and q.odds==0 and C.claim(s,1,0)==nil)
 for _,v in ipairs(s.people) do v.left=0;v.armed=true end
 s.sites[1].owner=7;s.sites[2].owner=7
 local _,d=C.strength(s)
 assert(C.siteDefense(s,1)==C.sitePower(s.sites[1])+math.floor(d/2))
 s.campaign={wins=0,failures=0,lost=0,last=0,claimed={},injured={[1]=3}}
 assert(A.plant(s,1,1));s.farm[1].worker=1;assert(A.status(s,1,s.farm[1])=="RECOVERING")
 assert(A.tend(s,1) and A.status(s,1,s.farm[1])=="CARE QUEUED")
 assert(not A.assign(s,2,1) and not C.territoryLost(s,3))
 s.step=100000000;local f=s.food
 C.advance(s,false,function()return false end,false,true,0,Map.districts)
 assert(s.step==1);for _=1,5 do C.advance(s,false,function()return false end,false,true,0,Map.districts) end
 assert(s.step==6 and not C.injured(s,1) and s.food>=f and B.decode(B.encode(p)))
 print("PASS 2.2.1 no-force chance, displayed/resolved distributed defense, recovering/manual care status, saturated tick rollover, invalid territory loss refusal")

 local pressed,ready,account,purchases,notice=nil,true,"Wallet",0,nil
 local cp=B.new();cp.colony=C.newColony(50)
 local ui=M.new(B,{get=function()return cp end,ready=function()return ready end,notice=function(v)notice=v end,commit=function(n)cp=n;return true end,purchase=function(n,price,label,source)purchases+=1;cp=n;return true end,party={actors={}}})
 local X={bind=function(k)return pressed==k end,paymentLabel=function()return account end}
 local function hit(k)pressed=k;ui:baseInput(X);pressed=nil end
 ui.basePage=3;ui.settler=6
 local copy=B.copy;local copies=0
 B.copy=function(v)copies+=1;return copy(v) end
 for _=1,600 do hit(nil) end
 B.copy=copy;assert(copies==0,"no idle deep copies")
 hit("confirm");assert(ui.settlerQuote and purchases==0)
 ready=false;hit(nil);assert(not ui.settlerQuote);ready=true
 hit("confirm");assert(ui.settlerQuote and purchases==0);hit("left");assert(not ui.settlerQuote)
 hit("confirm");local max=B.maxBytes;B.maxBytes=#B.encode(cp);hit("confirm");B.maxBytes=max
 assert(purchases==0 and #cp.colony.people==5 and notice=="Save refused; original data retained")
 hit("confirm");hit("confirm");assert(purchases==1 and #cp.colony.people==6)
 ui.basePage=4;ui.facility=1;hit("confirm");assert(ui.confirm and purchases==1)
 account="BUCK ME";hit("confirm");assert(ui.confirm.account==account and purchases==1)
 hit("confirm");assert(not ui.confirm and purchases==2 and cp.colony.levels[1]==2)
 print("PASS 2.2.1 no idle pack copies (600 frames), quote invalidation on unavailable state, cancellation, pre-debit save-capacity refusal, account-bound upgrade confirmation")
end)()

;(function()
 local B,C,A,Map=mod("fieldkit_backpack"),mod("fieldkit_colony"),mod("fieldkit_farm"),mod("fieldkit_intel")
 local seq=48271
 local function rand(n)seq=(seq*48271)%2147483647;return seq%n+1 end
 local ticks,claims,rounds,peak=0,0,0,0
 for world=1,36 do
  local p=B.new();p.colony=C.newColony(rand(2147483646));local s=p.colony
  s.levels={10,10,10,3,3,3,6,6};s.food=100000;s.water=100000
  for i=6,100 do assert(C.hire(s)) end
  assert(not C.hire(s))
  for _,a in ipairs(s.people) do a.armed=true;a.level=rand(1000) end
  for i=1,72 do assert(A.plant(s,i,rand(6)) and A.assign(s,i,math.floor((i-1)/6)+1)) end
  local stock=A.ensure(s);stock.items={100000,100000,100000,100000}
  local standing=function(id)return id==6 and -100 or (id%2==0 and -70 or 60) end
  for step=1,240 do
   if step%3==0 then
    local i=rand(40);local site=s.sites[i]
    if site.owner~=7 then
     local a,b=B.copy(p),B.copy(p);local rep=standing(site.owner)
     local x=C.claim(a.colony,i,rep);local y=C.claim(b.colony,i,rep)
     assert(x==y and B.encode(a)==B.encode(b),"deterministic transaction retry")
     C.claim(s,i,rep);claims+=1
    end
   end
   if step%7==0 then local i=rand(100);if s.people[i].left==0 and not C.injured(s,i) then s.people[i].left=6 end end
   C.advance(s,step%2==0,function(a,b)return a~=b and (b~=7 or standing(a)<=-40) end,step%5==0,step%4~=0,2,Map.districts,standing)
   A.tick(p,B,C.stashLimit,C.stashTypes);ticks+=1
   assert(C.valid(p) and #s.people==100 and s.food>=0 and s.food<=100000 and s.water>=0 and s.water<=100000 and s.happiness>=0 and s.happiness<=100 and s.stress>=0 and s.stress<=100)
   if step%12==0 then
    local blob=B.encode(p);peak=math.max(peak,#blob);assert(#blob<=B.maxBytes);local loaded=assert(B.decode(blob))
    assert(loaded.colony.seed==s.seed and loaded.colony.step==s.step and C.holdings(loaded.colony)==C.holdings(s) and C.campaign(loaded.colony).wins==C.campaign(s).wins)
    p=loaded;s=p.colony;rounds+=1
   end
  end
 end
 print("PASS 2.2.1 stress: "..ticks.." settlement/farm ticks, "..claims.." deterministic conquests, "..rounds.." serialized reloads, 100 settlers and 72 plots per world; peak "..peak.." bytes")
end)()

;(function()
 local B,C=mod("fieldkit_backpack"),mod("fieldkit_colony")
 local p=B.new();p.colony=C.newColony(55);p.colony.sites[1].owner=7
 p.colony.campaign={wins=1,failures=1,lost=1,last=1,claimed={[1]=2,[2]=0},injured={[2]=5}}
 local raw=B.encode(p);assert(B.decode(raw))
 local malformed={
  raw:gsub("X8J,1,1,1,1","X8J,100000001,1,1,1"),
  raw:gsub("X8J,1,1,1,1","X8J,1,1,1,4"),
  raw:gsub("X8K,1,2","X8K,41,2"),
  raw:gsub("X8K,1,2","X8K,1,7"),
  raw:gsub("X8N,2,5","X8N,0,5"),
  raw:gsub("X8N,2,5","X8N,2,13"),
  raw:gsub("X8N,2,5","X8N,2,0"),
  raw:gsub("X8N,2,5","X8N,2,5\nX8N,2,5"),
  raw:gsub("X8K,1,2","X8K,1,2\nX8K,1,2"),
  raw:gsub("X8J,1,1,1,1","X8J,1,1,1,1\nX8J,1,1,1,1"),
  raw:gsub("X8J,1,1,1,1\n",""),
  (raw:gsub("X8P,2,1,2,0,0,%-","X8P,2,1,2,0,1,-")),
 }
 -- gsub's count may occupy the final array entry; inspect only explicit blob results.
 for i=1,12 do local ok,v=pcall(B.decode,malformed[i]);assert(ok and not v,"malformed campaign case "..i) end
 print("PASS 2.2.1 campaign corruption: 12 malformed header/claim/injury and inconsistent deployment records rejected without exception")
end)()

;(function()
 local X,cfg
 for i=1,200 do local n,v=debug.getupvalue(tickfn,i);if n=="X" then X=v elseif n=="cfg" then cfg=v end;if not n then break end end
 local B,C,S=mod("fieldkit_backpack"),mod("fieldkit_colony"),mod("fieldkit_settings")
 cfg.language=1;cfg.enabled=true;cfg.backpack=true;cfg.showCharacter=true;cfg.payBuckMe=false
 for _,r in ipairs(S.tabRows) do cfg[r[1]]=true end
 if X.screen.tab then step("ESCAPE");step() end
 local n=B.copy(X.builder.api.get());n.colony=C.newColony(334);assert(X.builder.api.commit(n));wallet=100000
 assert(X.activateMenu("hideout",false));X.colony.basePage=4;X.colony.facility=1;step()
 step(nil,"A");step();assert(X.colony.confirm and wallet==100000)
 step("ESCAPE");step();assert(not X.colony.confirm)
 assert(X.activateMenu("hideout",false));X.colony.basePage=4;step();step(nil,"A");step()
 assert(X.colony.confirm and wallet==100000 and X.builder.api.get().colony.levels[1]==1)
 -- Switching directly to another tab is also a cancellation boundary.
 assert(X.activateMenu("settings",false));assert(not X.colony.confirm)
 assert(X.activateMenu("hideout",false));X.colony.basePage=5;X.colony.site=1
 local deployed=B.copy(X.builder.api.get());for _,p in ipairs(deployed.colony.people) do p.left=6 end;assert(X.builder.api.commit(deployed));step()
 assert(has("0%") and has("No available attack force"))
 step(nil,"A");step();assert(not X.colony.claimQuote)
 local recovered=B.copy(X.builder.api.get())
 for _,p in ipairs(recovered.colony.people) do p.left=0 end
 recovered.colony.campaign={wins=0,failures=1,lost=0,last=2,claimed={},injured={[1]=5}}
 assert(C.farm.plant(recovered.colony,1,1));recovered.colony.farm[1].worker=1
 assert(X.builder.api.commit(recovered))
 X.colony.basePage=7;local farm=X.colony.farm;farm.slot=1;farm.mode="worker";farm.worker=1;step()
 assert(has("RECOVERING"))
 local count=0
 local pages={{"hideout",3},{"hideout",5},{"hideout",7},{"factions",0},{"settings",15}}
 for lang=1,9 do
  cfg.language=lang
  for _,page in ipairs(pages) do
   -- Settings deliberately suspends world-safe state; close and resume before opening a gameplay page.
   if X.screen.tab=="settings" and page[1]~="settings" then step("ESCAPE");step() end
   assert(X.activateMenu(page[1],false),"locale "..lang.." page "..page[1])
   if page[1]=="hideout" then X.colony.basePage=page[2];X.colony.settler=1;X.colony.farm.mode="grid"
   elseif page[1]=="settings" then X.pausePage=15;X.pauseIndex=1;X.pauseFirst=1 end
   for _,wh in ipairs({{1920,1080},{3440,1440},{1280,720}}) do
    viewportW,viewportH=wh[1],wh[2];drawOps={};captureDraws=true;step();captureDraws=false
    assert(X.screen.tab==page[1] and #drawOps>0)
    for _,op in ipairs(drawOps) do if op[1]=="I" then assert(op[3]>=0 and op[4]>=0 and op[3]+op[5]<=viewportW+.01 and op[4]+op[6]<=viewportH+.01,"localized image bounds") end end
    count+=1
   end
  end
 end
 cfg.language=1;viewportW,viewportH=1920,1080;step("ESCAPE");step()
 print("PASS 2.2.1 actual controller facility quote canceled on close/tab switch; 0% force refusal and recovering worker rendered; "..count.." actual nine-locale/three-viewport page combinations")
end)()

;(function()
 local S,T=mod("fieldkit_screen"),mod("fieldkit_settings")
 local cfg=T.defaults({});cfg.enabled=true;cfg.shop=true;cfg.showCharacter=true;cfg.showInventory=true;cfg.showLab=true;cfg.pets=true;cfg.garage=true;cfg.contracts=true
 local seed=1024;local cases=0
 for j=1,512 do
  local visible={};local allowedLabels={}
  for i,t in ipairs(S.tabs) do
   seed=(seed*48271)%2147483647
   local enabled=t.id=="settings" or j==1 or (j~=2 and seed%2==0)
   if t.id~="settings" then cfg["tab_"..t.id]=enabled end
   if enabled then visible[#visible+1]=t.id;allowedLabels[t.label]=true end
  end
  local r=S.new();assert(r:open("settings",false,cfg));cfg.language=(j-1)%9+1
  for _,t in ipairs(S.tabs) do assert(r:allowed(t.id,cfg)==(allowedLabels[t.label]==true)) end
  for i,id in ipairs(visible) do
   assert(r:open(id,false,cfg))
   assert(r:next(1,cfg)==(#visible>1 and visible[i%#visible+1] or nil))
   assert(r:next(-1,cfg)==(#visible>1 and visible[(i-2)%#visible+1] or nil))
  end
  local found=0
  S.header({Screen=S,screen=r},cfg,function(x,y,w,h)assert(x>=0 and y>=0 and x+w<=1600 and y+h<=900)end,function(x,y,label,size)
   if allowedLabels[label] then found+=1;assert(size>0) end
  end,{dark={0,0,0,1},accent={1,1,1,1},card={.1,.1,.1,1},muted={.5,.5,.5,1}})
  assert(found==#visible,"header shows exactly enabled pages")
  cases+=1
 end
 print("PASS 2.2.1 "..cases.." tab visibility combinations, bidirectional wraparound, all-hidden Settings recovery and localized header bounds")
end)()

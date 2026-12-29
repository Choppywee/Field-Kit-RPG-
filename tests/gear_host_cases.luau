(function()
charId=0x072B3FF4;worn={};wardrobe={}
local old=native.call
local zones,night,changes={},false,0
local function total()local n=0;for _,v in pairs(zones) do n=n+v end;return n end
native.call=function(name,sig,...)
    if name=="GRAPHICS::SET_NIGHTVISION" then night=(...);changes=changes+1;return end
    if name=="GRAPHICS::GET_USINGNIGHTVISION" then return night end
    if name=="PED::_GET_PED_TOTAL_ARMOUR" then return total() end
    if name=="PED::_FORCE_SET_PED_ARMOUR_ON_BODY_PART" then
        local ped,v,i,damage=...
        expect(i>=0 and i<=5 and not damage,"zone arguments")
        zones[i]=v;return
    end
    return old(name,sig,...)
end
local function wait(n)for i=1,n do step() end end
wait(25);rowByName["Enable FieldKit inventory"](true);wait(45)
wallet=60000
step("I");step("RMB");expect(has("Rename"),"weapon context")
step("ENTER");step(65);step(66);step(67);step("ENTER");expect(has("ABC"),"rename live")
step("Q");expect(has("Loadout") and has("NVG / SHOP"),"Loadout page")
step("Q");expect(has("NEARBY"),"Nearby")
step("TAB")
local function order(q)
    step("/");for i=1,#q do step(q:byte(i)) end;step("ENTER")
    expect(has("Permanent FieldKit gear"),"shop row "..q.." "..table.concat(drawn," / "):sub(1,380))
    step("ENTER");step("ENTER");wait(6)
    step("E");step("Q")
end
order("NVG");expect(wallet==47500,"NVG order once")
allowLoad=false;order("HELMET");expect(wallet==47500,"rejected stream not charged")
allowLoad=true;order("HELMET");expect(wallet==44000,"helmet purchase")
order("ARMOR");expect(wallet==35500,"vest purchase")
order("RESPONDER");expect(wallet==28000,"respirator purchase")
local save=stored.gear108_072B3FF4
expect(save.owned.nvg and next(save.names) and applyCount==0,"entitlements without outfit changes")
print("PASS Midnight navigation, rename, NVG and native gear shop, refused streaming")
step("ESCAPE");if has("VENDORS / SELECT A SPECIALIST") then step("ESCAPE") end;step();step("I");step("Q");step("RIGHT");step("RIGHT");step("ENTER");wait(3)
expect(night and has("NVG ON"),"native night vision on")
step("ENTER");expect(not night and changes==2,"night vision restored")
step("RIGHT");step("ENTER");expect(has("ARMOR"),"browse armor")
step("ENTER");wait(12)
expect(total()>99 and applyCount==1,"native armor equipped and protected")
zones={};wait(4);expect(total()>99,"restore depleted armor")
step("ENTER");wait(12);zones={};wait(5);expect(total()==0,"no armor restoration after removal")
print("PASS Loadout switch, native green vision on/off, six-zone armor restoration and removal")
step("ESCAPE");step();step("I");step("/");for i=1,#"RESPONDER" do step(("RESPONDER"):byte(i)) end;step("ENTER")
expect(has("Responder gas mask"),"mask visible in actual inventory")
step("ENTER");wait(4)
local mask=mod("fieldkit_radiation").masks[2]
expect(stored.gear108_072B3FF4.equipped.facemask==mask.id,"actual mask equip independent slot")
step("ESCAPE");step();step("I");step("Q")
expect(has("FACE MASK") and has("FILTER 100%"),"new slot and filter status rendered")
step("ESCAPE")
print("PASS actual Shop respirator purchase, inventory equip, saved independent slot and filter status")
local fakeStore={}
local fail=false
local g=mod("fieldkit_gear").new({storage={get=function(k)return fakeStore[k]end,set=function(k,v)if fail then return false end;fakeStore[k]=v;return true end}},function()return false end,function()end,cat,M)
g:bind(1);local row=g:goods({},M.new(),function()return nil end)[1]
local cash=20000
local x={debit=function(n)cash=cash-n;return n end,refund=function(n)cash=cash+n;return true end}
fail=true;expect(not g:buy(row,x) and cash==20000,"refund")
fail=false;expect(g:buy(row,x) and not g:buy(row,x) and cash==7500,"once")
g:bind(2);expect(not g.owned.nvg,"separate character")
g:bind(1);g:toggle();g:tick(.2,P,{clothing=true},M.new(),true);expect(g.tint,"green filter fallback")
g:off();expect(not g.tint,"filter cleanup")
print("PASS character persistence, storage rollback, duplicate prevention and green filter fallback")
cash=20000000
for _,row in ipairs(g:goods({},M.new(),function()end)) do
 if row.named then
  local before=cash
  expect(g:buy(row,x) and not g:buy(row,x) and cash==before-row.price,"named charge "..row.label.." "..row.id)
  expect(g:wear(row,false),"named slot")
 end
end
g:bind(1);expect(math.abs(g:resistance()-(1-.86*.74*.88*.85))<.0001,"stacking named protection")
print("PASS named gear and jewelry purchases, save reload and resistance")
do
 local G,V=mod("fieldkit_gear"),mod("fieldkit_vendors")
 local ids={};local accessories={}
 for _,row in ipairs(G.named) do expect(not ids[row.id],"unique named entitlement");ids[row.id]=true
  if row.set then accessories[#accessories+1]=row;expect(V.category(row,nil,10)==9,"Father Ash jewelry route") end
 end
 expect(#accessories==6 and #M.slots==27,"three independent jewelry slots")
 for _,row in ipairs(accessories) do if row.set=="Eternal Covenant" then expect(g:wear(row,false),"equip actual owned set piece") end end
 local bonuses={};g:mods(bonuses)
 expect(g:setCount("Eternal Covenant")==3 and bonuses.maxHealth==.25 and bonuses.maxStamina==.5,"three-piece bonuses")
 local left=g.equipped.leftRing
 for _,row in ipairs(accessories) do if row.id==left then expect(g:wear(row,true),"unequip ring") end end
 bonuses={};g:mods(bonuses);expect(g:setCount("Eternal Covenant")==2 and bonuses.maxHealth==.25 and not bonuses.maxStamina,"two-piece threshold")
 g:bind(1);expect(g:setCount("Eternal Covenant")==2,"jewelry ownership and selected slots persisted")
 local falling=false;local localg=G.new({storage={get=function(k)return fakeStore[k]end,set=function(k,v)fakeStore[k]=v;return true end}},function(n)if n=="PED::IS_PED_FALLING" then return true,falling end;return false end,function()end,cat,M)
 localg:bind(1);expect(localg.equipped.feet==tostring(0x7F010603),"distinct $1m footwear equipped")
 expect(not localg:fall(P,true,.1),"no normal ground protection")
 falling=true;expect(localg:fall(P,true,.1),"fall-phase protection")
 falling=false;expect(localg:fall(P,true,.1) and not localg:fall(P,true,.7),"bounded landing grace only")
 expect(not localg:fall(P,false,.1),"disabled release")
 print("PASS footwear and jewelry: unique gear IDs, vendor routing, set thresholds, save ownership and scoped falling state")
end
local stations=mod("fieldkit_stations")
local seen={}
local n=0
for _,d in ipairs(B.supplies) do
 expect(not seen[d.id],"duplicate id");seen[d.id]=true
 if d.channel and not d.legacy then
  n=n+1
  local p=B.new();expect(B.add(p,"supply",d.id,10) and not B.add(p,"supply",d.id,1),"stack cap")
  local o={role=d.kind=="medical" and "Medical station" or "Refrigerator",uid=13}
  local q=assert(stations.transfer(B,p,o,d,true,10))
  expect(p.supplies[d.id]==10 and (q.supplies[d.id] or 0)==0,"immutable transfer")
  q=assert(B.decode(B.encode(q)))
  expect(q.boxes[13][d.id]==10 and not stations.transfer(B,q,o,d,false,11),"storage")
  local t=assert(stations.transfer(B,q,o,d,false,10))
  expect(t.supplies[d.id]==10 and not next(t.boxes[13]),"withdraw")
  expect(B.take(t,"supply",d.id,1),"consume")
  local e=B.consumables.new();e:start(d);e:start(d)
  expect(e:bonus(d.channel)==d.power/100 and e.wait[d.id],"no stacking")
  e:tick(d.cooldown);expect(not e.wait[d.id],"cooldown")
  e:tick(d.duration);expect(not next(e.active),"expiry")
  local drop=assert(B.groundLoot(B.new(),d.id,1,1,2,3))
  expect(assert(B.decode(B.encode(drop))).ground[1].id==d.id,"drop")
 end
end
expect(n==160,"catalog count")
print("PASS 160 unique additions, stack bounds, storage, save, withdrawal, consumption ledger, effect expiry and drops")
local S=mod("fieldkit_settings");local cfg=S.defaults()
expect(not cfg.lootMarkers and cfg.outbreakSpawnDistance==60 and S.defaults({lootMarkers=true,outbreakSpawnDistance=25}).lootMarkers and S.defaults({outbreakSpawnDistance=25}).outbreakSpawnDistance==25,"defaults and migration")
local presets=mod("fieldkit_presets").new(fake,S,cfg,function()end)
local pressed="confirm";local ui={gear={},bind=function(k)return pressed==k end}
for i,v in ipairs({20,50,90}) do
 presets.index=i;presets:input(ui,function()end)
 expect(cfg.outbreakShare==v and not cfg.outbreak and cfg.outbreakSpawnDistance==60,"preset")
end
presets.action=2;presets:input(ui,function()end);assert(ui.gear.edit.done("TEST"))
expect(#mod("fieldkit_presets").new(fake,S,cfg,function()end).rows==4,"custom persistence")
print("PASS fresh vs existing settings, three chaos profiles and persistent custom save")
local L=mod("fieldkit_layouts")
local props={{model="A",role="Refrigerator",x=11,y=10,z=3,yaw=25,uid=7,boxes={1}}}
local layout=L.capture(props,10,10,3,5)
local result=L.world(layout[1],0,0,0,90)
expect(not result.uid and not layout[1].boxes and result.y==1 and result.yaw==115,"layout")
local mock={native={handle_valid=function()return true end},storage={get=function()end,set=function()return false end}}
local removed=0
local function call(k)
 if k=="ENTITY::GET_ENTITY_MODEL" then return true,"A" end
 if k=="OBJECT::DELETE_OBJECT" then removed=removed+1 end
 return true,true
end
local b=mod("fieldkit_build").new(mock,call,function()end);b:bind(1)
b.layout={list=layout};b.ghosts={{model="A",h=string.rep("A",16)}};b.active=true
b:layoutTick(function()return true end,1,2,3)
expect(#b.placed==0 and removed==1 and not b.active,"failed blueprint rollback")
print("PASS blueprint relative rotation, storage exclusion, failed-save rollback")
local X
for i=1,100 do local name,v=debug.getupvalue(tickfn,i);if name=="X" then X=v;break end end
assert(X)
;(function()
 local menu=mod("fieldkit_settings")
 local old=menu.defaults({bindKeys={buildD="D"}})
 assert(old.bindKeys.buildD=="H" and old.bindPads.buildD=="RB+LS")
 assert(menu.defaults({bindKeys={buildD="D",buildV="H"}}).bindKeys.buildD=="Z")
 assert(menu.defaults({bindKeys={buildD="Z"}}).bindKeys.buildD=="Z")
 for _,k in ipairs({"W","A","S","D"}) do assert(not menu.setBind(old,"buildD","keyboard",k)) end
 for _,placing in ipairs({true,false}) do
    extra.observedBlocks={}
    assert(X.blockMenu(placing))
    for _,axis in ipairs({"INPUT_MOVE_LR","INPUT_MOVE_UD"}) do assert((extra.observedBlocks[j(axis)]==true)==(not placing)) end
    for _,a in ipairs({"INPUT_ATTACK","INPUT_AIM","INPUT_SPRINT","INPUT_ENTER"}) do assert(extra.observedBlocks[j(a)]) end
 end
 extra.observedBlocks=nil
 print("PASS walking in placement, protected menu axes, suppressed combat, duplicate key migration")
end)()

step("ESCAPE");wait(4);step("I");step("TAB");wait(4)
expect(has("FIELDKIT / SHOP"),"shop")
wallet=200000
for _,d in ipairs(B.consumables.items) do
 local store=X.store
 store:refresh();local found=false
 for i,v in ipairs(store.rows) do
  if v.id==d.id then store.index=i;found=true;break end
 end
 expect(found,"missing "..d.id)
 local before=wallet;store.units=2;store:order();expect(wallet==before,"review only")
 store:order()
 local pack=X.builder.api.get()
 expect(wallet==before-X.talentPrice(d)*2 and pack.supplies[d.id]==2,"purchase "..d.id)
 X.builder.api.use(d.id,false);X.builder.api.use(d.id,false)
 expect(X.builder.api.get().supplies[d.id]==1 and X.effects.active[d.channel].d==d,"consume once "..d.id)
 X.effects:tick(d.duration)
 X.builder.api.use(d.id,false)
 expect((X.builder.api.get().supplies[d.id] or 0)==0,"expiry "..d.id)
end
print("PASS 160 shop orders x2, actual simulated wallet debit, pack delivery, use, cooldown refusal and reuse")
local car,cut,position,rendered,destroyed=false,false,nil,false,false
local function cameraCall(k,s,id,x,y,z)
 if k=="ANIMSCENE::_IS_CUTSCENE_PLAYING" then return true,cut end
 if k=="PED::IS_PED_IN_ANY_VEHICLE" then return true,car end
 if k=="CAMERA::GET_GAMEPLAY_CAM_COORD" then return true,1,2,3 end
 if k=="CAMERA::GET_GAMEPLAY_CAM_ROT" then return true,0,0,0 end
 if k=="CAMERA::GET_GAMEPLAY_CAM_FOV" then return true,55 end
 if k=="CAMERA::CREATE_CAMERA" then return true,15 end
 if k=="CAMERA::SET_CAM_COORD" then position={x,y,z} end
 if k=="CAMERA::RENDER_SCRIPT_CAMS" then rendered=id end
 if k=="CAMERA::DESTROY_CAM" then destroyed=true end
 return true,true
end
local cam=S.camera.new({native={resolve=function()return true end},joaat=function()return 1 end},cameraCall,function()end)
cam:update(cfg,P,true);expect(not rendered,"default native")
cfg.camFoot=true;cfg.camFootFov=65;cam:update(cfg,P,true);expect(rendered and position[3]==3,"foot")
cfg.viseView=true;cam:update(cfg,P,true)
expect(not rendered and not cam.id and cfg.camFootFov==65,"yield without losing FOV")
cam:update(cfg,P,true);expect(not rendered,"no camera reacquisition")
cfg.viseView=false;cam:update(cfg,P,true);expect(rendered,"resume saved view")
print("PASS camera ownership, release and restore")
car=true;cam:update(cfg,P,true);expect(not rendered and destroyed,"vehicle handoff")
cfg.camCar=true;cfg.camCarHeight=50;cfg.camCarDistance=100;cam:update(cfg,P,true)
expect(rendered and position[3]==3.5 and position[2]==1,"offset")
cut=true;cam:update(cfg,P,true);expect(not rendered and not cam.id,"cutscene")
print("PASS simulated camera opt-in, vehicle handoff, relative offsets, cutscene teardown")
local storage={}
mock.storage={get=function(k)return storage[k] end,set=function(k,v)storage[k]=v;return true end}
local builder=mod("fieldkit_build").new(mock,call,function()end)
builder:bind(1);builder.placed=props;builder.zones={{x=11,y=10,z=3,name="Alpha",marker=true}}
builder.seq=7;builder:save();builder:save()
expect(storage[builder.key.."_backup"].seq==7,"backup")
builder:bind(2);expect(#builder.placed==0,"character isolation")
builder:bind(1);expect(builder.placed[1].uid==7 and builder.zones[1].name=="Alpha" and builder.zones[1].marker,"base reload")
builder.api={get=function()return {boxes={[7]={water=2}}} end}
expect(builder:full(builder.placed[1]),"protected")
print("PASS character base save, backup, switch, shelter label, marker state, occupied box protection")
step("ESCAPE");if has("VENDORS / SELECT A SPECIALIST") then step("ESCAPE") end;wait(3);step("F6");wait(4);step(nil,"X")
expect(has("Bodycam FPS") and has("Chest-mounted rig"),"camera settings")
step();eventCallbacks["fieldkit.view.off"]();step(nil,"A");expect(has("Checking VISE"),"direct camera request")
eventCallbacks["fieldkit.view.on"]();step();expect(has("First-Person View") and stored.settings_v1.viseView,"VISE confirmation")
step(nil,"DPAD_LEFT");eventCallbacks["fieldkit.view.off"]();step()
print("PASS FieldKit camera request and VISE confirmation callbacks")
step(nil,"DPAD_DOWN");step(nil,"A");step(nil,"A");expect(stored.settings_v1.viseView and S.defaults(stored.settings_v1).viseView,"VISE handoff saved")
step(nil,"DPAD_DOWN");step(nil,"A");expect(stored.settings_v1.bodycam==true and has("Bodycam FPS"),"controller bodycam enable persists")
step(nil,"DPAD_LEFT");expect(stored.settings_v1.bodycam==false,"controller bodycam explicit off persists")
print("PASS Bodycam settings controller input and saved desired mode")
step(nil,"DPAD_DOWN");step(nil,"DPAD_DOWN");expect(has("Bodycam profile"),"bodycam profile selector scroll")
step(nil,"DPAD_RIGHT");expect(stored.settings_v1.bodycamRig and stored.settings_v1.bodycamFov==95 and stored.settings_v1.bodycamForward==50 and not stored.settings_v1.bodycam,"tactical profile persists without enabling")
step(nil,"DPAD_RIGHT");expect(not stored.settings_v1.bodycamRig and not stored.settings_v1.bodycam,"native first person profile persists")
step(nil,"DPAD_RIGHT");expect(stored.settings_v1.bodycamRig and stored.settings_v1.bodycamForward==42,"bodycam profile restores")
print("PASS Bodycam profiles applied through controller settings")


step(nil,"Y");expect(has("CAMERA   /   PRESETS"),"camera presets")
step(nil,"B");step(nil,"X");step(nil,"Y");expect(has("Placement guide"),"builder settings")
step(nil,"Y");for i=1,6 do step("E") end;step(nil,"Y")
expect(has("OUTBREAK   /   PRESETS"),"outbreak presets")
print("PASS controller access to camera, construction and Outbreak preset menus")
end)()

;(function()
local cfg=mod("fieldkit_settings").defaults()
expect(cfg.bindKeys.wallGrip=="J" and cfg.bindPads.wallGrip=="RB+X","grip defaults")
local z,wall,blocked,rag=0,true,false,false
local vel={}
local host={native={available=function()return true end,handle_valid=function()return false end}}
function host.native.call(name,sig,...)
    if name=="ENTITY::GET_ENTITY_COORDS" then return 0,0,z end
    if name=="CAMERA::GET_GAMEPLAY_CAM_ROT" then return 0,0,0 end
    if name=="SHAPETEST::START_SHAPE_TEST_CAPSULE" then return math.abs(select(6,...)-select(3,...))>.1 and 2 or 1 end
    if name=="SHAPETEST::GET_SHAPE_TEST_RESULT" then
        local id,h,p,n=...
        if (id==1 and wall) or (id==2 and blocked) then
            buffer.writei32(h,0,1);buffer.writef32(p,4,.45);buffer.writef32(n,4,-1)
        end
        return 2
    end
    if name=="ENTITY::SET_ENTITY_VELOCITY" then table.insert(vel,{...});return end
    return rag
end
local r=mod("fieldkit_powers").new(host,function()end)
local function tick(t,s)r:grip("hero",t,s)end
for _,stop in ipairs({true,false}) do
    vel={};wall=true;blocked=stop;z=0
    tick(0,1);tick(.06,1);expect(#vel==1 and vel[1][4]>0,"grip up")
    tick(.12,0);tick(.18,-1);expect(vel[2][4]==0 and vel[3][4]<0,"hold and descend")
    z=.6;tick(.24,1);wall=false;tick(.30,1);tick(.36,1)
    expect((vel[#vel][3]>0)==(not stop),"ledge clearance")
    local count=#vel;tick(.42,1);tick(.48,1);expect(#vel==count,"no air climb or repeated launch")
end
wall=true;rag=true;local n=#vel;tick(1,1);tick(1.06,1);expect(#vel==n,"ragdoll guard")
print("PASS grip ascent, hold, descent, ledge clearance, air and ragdoll guards")
end)()

;(function()
local B=mod("fieldkit_backpack")
local F=mod("fieldkit_finance")
local S=mod("fieldkit_settings")
local key,gen,p,bank="fieldkit.pack.12345678",8,B.new(),3000
local blob={["fieldkit.fin.12345678"]="FK1|8|0|MSFT:100000000"}
local host={gameui={save_get=function(k)return gen,blob[k] end}}
local corrupt=false
local function make()
 local api={balance=function()return 0,bank end,move=function(v)bank=bank+v;return bank end,day=function()return 8 end,ready=function()return true end}
 return F.new(F.portfolio(api,host,B,function()return key,gen,p end,function(q)
  blob[key]=corrupt and "bad" or B.encode(q);corrupt=false;p=q;return true
 end))
end
local f=make();f:refresh();expect(f.p[2]==1e8 and p.portfolio~=nil,"finance migration")
f:trade();f:trade();expect(bank==2654,"buy with verified readback")
p=assert(B.decode(blob[key]));gen=9;f=make();f:refresh()
expect(f.p[1]==1e8 and f.p[2]==1e8,"new session keeps portfolio")
f:trade();corrupt=true;f:trade();expect(bank==2654 and B.decode(blob[key]).portfolio==p.portfolio,"readback mismatch restores")
local other=p;key="fieldkit.pack.00000007";p=B.new();f:refresh()
expect(not f.p[1] and not f.p[2],"separate character")
local P=mod("fieldkit_progress")
local old=P.new();old.xp=P.threshold[3];old.attrs[9]=nil
local obj=assert(P.decode(P.encode(old)))
expect(obj.attrs[9]==1,"old attribute upgrade")
local c=S.defaults({language=4,autoGuns=0,civDensity=130,wallCost=false})
expect(c.language==4 and c.civDensity==100 and c.autoGuns==0 and not c.wallCost and S.defaults().autoGuns==1,"new settings migration")
for i=2,6 do expect(S.translate("Inventory",i)~="Inventory" and S.translate("Unmapped",i)=="Unmapped","language fallback") end
print("PASS old finance import, actual backpack codec across generations, readback rollback, character isolation, old stats and language keys")
end)()

;(function()
 local b=mod("fieldkit_build")
 local handle=string.rep("O",16);local me=string.rep("P",16)
 local model="0x00000000000000AB"
 local calls,queries,modelReads,logs=0,0,0,0
 local live=false
 local function call(k,s,h)
  calls=calls+1
  if k=="VISE::_POOL_SNAPSHOT" or k=="VISE::_POOL_SNAPSHOT_AT" then error("bulk object scan prohibited") end
  if k=="VISE::_POOL_FIND_NEAREST" then queries=queries+1;expect(s=="i32,f32,f32,f32,f32,h->h" and h==2,"SDK signature");return true,handle end
  if k=="ENTITY::DOES_ENTITY_EXIST" then return true,h==me or (h==handle and live) end
  if k=="ENTITY::IS_ENTITY_AN_OBJECT" then return true,h==handle and live end
  if k=="ENTITY::GET_ENTITY_COORDS" then expect(h==me,"no object coordinate dereference");return true,0,0,0 end
  if k=="ENTITY::GET_ENTITY_MODEL" then expect(live and h==handle,"cannot query dead/non-object");modelReads=modelReads+1;return true,model end
  return true,false
 end
 local r=b.new({native={resolve=function()return true end,handle_valid=function(h)return h==me or h==handle end},mm3_64=function()return "invalid" end,log=function()logs=logs+1 end},call,function()end)
 r.ped=me
 local menu={localTabBind=function()return false end,bind=function()return false end,buildPad=function()return false end}
 r:menu(menu,function()error("passive menu closed")end);expect(calls==0 and r.catalog~=nil,"building must not discover on entry")
 r:menu(menu,function()end);expect(calls==0,"building idle must remain native-free")
 r:discover();expect(queries==1 and modelReads==0,"reject stale handle")
 r:discover();expect(queries==1,"throttle discovery")
 r.clock=1;live=true;r:discover()
 expect(queries==2 and modelReads==1 and logs>0,"verified live object")
 r:cycle();expect(r.model==model and r.names[1],"world props fallback")
 print("PASS safe Building entry, no automatic object-pool query, explicit nearest prop, stale handle rejection, throttle and placement compatibility")
end)()

;(function()
local B=mod("fieldkit_backpack")
local clock={now=function()return 100 end}
local p=B.new();local e=B.consumables.new();local d=B.byId.chicken_burrito
e:record(p,d,B,clock)
p=assert(B.decode(B.encode(B.copy(p))))
clock.now=function()return 110 end
e:restore(p,B,clock)
expect(e:bonus(d.channel)>0 and e.active[d.channel].finish==d.duration-10,"restore remaining duration")
e:tick(d.duration-10);expect(e:bonus(d.channel)==0,"verified expiration")
local storage={}
local g=mod("fieldkit_gear").new({storage={get=function(k)return storage[k]end,set=function(k,v)storage[k]=v;return true end}},function()end,function()end,{clothing={}},M)
local t=mod("fieldkit_gear").named[1]
g:bind(1);g.owned[t.id]=true
local state={clothes={[t.hash]=t}}
expect(g:transfer(t,B,state,5,5,1) and not g.owned[t.id],"gear drop")
g:bind(1);local rows={};g:cache(rows,B,5,5,1)
expect(#rows==1 and not g:transfer(rows[1],B,state,30,5,1),"range")
expect(g:transfer(rows[1],B,state,5,5,1) and not g:transfer(rows[1],B,state,5,5,1),"once only")
print("PASS timed effects across saves, named armor cache, pickup range and duplicate guard")
end)()

;(function()
 local energy=10;local last;local speed
 local h={native={available=function()return true end,handle_valid=function()return false end}}
 function h.native.call(k,s,...)
   if k=="ENTITY::GET_ENTITY_COORDS" or k=="CAMERA::GET_GAMEPLAY_CAM_ROT" then return 0,0,0 end
   if k=="SHAPETEST::START_SHAPE_TEST_CAPSULE" then return 1 end
   if k=="SHAPETEST::GET_SHAPE_TEST_RESULT" then
    local id,hit,p,n=...;buffer.writei32(hit,0,1);buffer.writef32(p,4,.48);buffer.writef32(n,4,-1);return 2
   end
   if k=="PED::_GET_PED_STAMINA" then return energy end
   if k=="PED::_GET_STAMINA_DEPLETION_MULTIPLIER" then return 1 end
   if k=="PED::CHANGE_PED_STAMINA" then energy=energy+select(2,...);return true end
   if k=="ENTITY::SET_ENTITY_VELOCITY" then last={...};return end
   if k=="ENTITY::GET_ENTITY_VELOCITY" then return 4,0,0 end
   if k=="PED::SET_PED_MOVE_RATE_OVERRIDE" then speed=select(2,...);return end
   if k=="PED::_CLEAR_PED_MOVE_RATE_OVERRIDE" then speed=nil;return end
   return false
 end
 local r=mod("fieldkit_powers").new(h,function()end)
 r:pace("p",.2,true,.1);energy=9;r:pace("p",.2,true,.1)
 expect(speed==1.1 and r.runCost==5,"run and measured drain")
 r:pace("p",.01,false,0);expect(not speed,"clear running override")
 local function tick(t,f,on)r:grip("p",t,f,.8,on,.1)end
 tick(0,1,true);tick(.1,1,true);expect(energy==8.5 and last[4]>0,"up, across and native stamina")
 tick(.2,0,true);expect(energy==8.5,"no drain at rest")
 last=nil;energy=0;tick(.3,1,true);expect(not last,"stop exhausted")
 tick(.4,1,false);tick(.5,1,false);expect(last and last[4]>0,"no stamina restriction")
 print("PASS native mock running, speed cleanup, lateral grip, measured stamina, hold, exhaustion and opt-out")
end)()

;(function()
 local menu=mod("fieldkit_settings")
 for i=1,9 do
  local cfg=menu.defaults({language=2,autoAmmo=false})
  local req=i..":"..string.rep("a",32)
  assert(menu.applyLocaleRequest(cfg,req) and cfg.language==i and cfg.autoAmmo==false)
  cfg.language=i%9+1
  cfg=menu.defaults(cfg)
  assert(not menu.applyLocaleRequest(cfg,req) and cfg.language==i%9+1)
  assert(not menu.applyLocaleRequest(cfg,"keep") and not menu.applyLocaleRequest(cfg,"0:"..string.rep("b",32)))
  assert(menu.applyLocaleRequest(cfg,i..":"..string.rep("b",32)) and cfg.language==i)
 end
 print("PASS installer language: nine choices, override once, keep settings, invalid request, reapply")
end)()


;(function()
 local P=mod("fieldkit_progress"); local p=P.new(); p.karma=-251
 assert(P.karmaPath(p)=="Angelic" and P.decode(P.encode(p)).karma==-251)
 p.karma=250;assert(P.karmaPath(p)=="Demonic" and P.copy(p).karma==250)
 assert(P.decode(P.encode(P.new())).karma==0 and not P.karmaPath(P.new()))
 local b=mod("fieldkit_backpack");local h=0x7F010101
 local n=assert(b.setUpgrade(b.new(),h,"helmet",10000,false))
 assert(b.decode(b.encode(n)).upgrades[h].level==10000)
 local s=mod("fieldkit_settings")
 assert(s.translate("Inventory",6)=="Инвентарь" and s.translate("Inventory",2)=="物品栏")
 assert(utf8.len(s.trim("你好世界俄语",5))==5)
 print("PASS karma round trip and alignment thresholds, helmet cap, Russian/Chinese Unicode clipping")
end)()

;(function()
 -- Run against the actual main-script instances with the mock VISE host.
 local X
 for i=1,100 do local name,v=debug.getupvalue(tickfn,i);if name=="X" then X=v;break end end
 assert(X)
 local epoch=1800000000
 fake.time.now=function()return epoch end
 local oldHP,oldMax=hp,maxHpLive
 local char=X.progress.char
 assert(char and X.progress.ready and X.progress.data.talents)
 local a=X.artifacts
 local original=a.state
 local owned=table.clone(original.owned);owned[1]=1
 local slots=table.clone(original.slots);slots[char]=1
 local cool=table.clone(original.cool);cool[char]=nil
 assert(a:save({owned=owned,slots=slots,cool=cool,drops=original.drops}))
 a:bind(char,true)
 hp=10;maxHpLive=100
 a:tick(.34,P,true,{},false)
 assert(hp==100 and a.state.cool[char]==epoch+300,"actual main artifact instance uses VISE time with native heal")
 assert(a:save(original))
 -- Last Stand used the same unavailable os.time API. Verify the actual main
 -- handler retains its existing 90-second cooldown and 8-second effect.
 local oldMods=X.talentMods
 local t=X.Talent:copy(X.progress.data.talents);t.cooldown=0
 assert(X.progress:saveTalent(t,false))
 X.talentMods={lastStand=1};X.talentHealthClock=0;hp=10
 X.talentHealthTick(.6,true)
 assert(X.progress.data.talents.cooldown==epoch+90 and X.talentStandUntil==X.talentSession+8)
 X.talentMods=oldMods;hp=oldHP;maxHpLive=oldMax
 fake.time.now=nil
 print("PASS main recovery wiring: actual artifact instance native heal and persisted cooldown; Last Stand uses VISE clock without changing duration")
end)()

;(function()
 local X
 for i=1,100 do local n,v=debug.getupvalue(tickfn,i);if n=="X" then X=v;break end end
 assert(X)
 if X.pauseOpen then X.closePause() end
 if X.screen and X.screen.tab then step("ESCAPE") end
 step("F6");for i=1,20 do step() end
 assert(X.pauseOpen,"Settings opens for language selector")
 X.pausePage=13;X.pauseIndex=1;X.pauseFirst=1
 for i=1,8 do step("LEFT");step() end
 assert(stored.settings_v1.language==1,"left reaches English")
 for i=1,7 do step("RIGHT");step() end
 assert(stored.settings_v1.language==8,"right reaches Hong Kong/Macau")
 step(nil,"DPAD_LEFT");step()
 assert(stored.settings_v1.language==7,"controller left reaches Taiwan")
 step(nil,"DPAD_RIGHT");step()
 assert(stored.settings_v1.language==8,"controller right returns to Hong Kong/Macau")
 step(nil,"DPAD_RIGHT");step();assert(stored.settings_v1.language==9,"controller right reaches Korean")
 step("LEFT");step();assert(stored.settings_v1.language==8,"keyboard left returns to Hong Kong/Macau")
 for i=1,7 do step("LEFT");step() end
 assert(stored.settings_v1.language==1,"restore English fixture")
 X.closePause()
 print("PASS actual settings language selector: keyboard and controller left/right, saved independent locale choices")
end)()

;(function()
 local B=mod("fieldkit_backpack")
 local p=B.new()
 p.hideout={[8]={level=3,left=0,output=0}}
 local oldCarry,oldTalent,oldAmmo=B.artifactCarry,B.talentCarry,B.talentAmmo
 B.artifactCarry=500000;B.talentCarry=80000;B.talentAmmo=200
 -- Fill using the actual permitted add API, not an invalid manufactured save.
 for h=1,43 do
  assert(B.add(p,"ammo",1000+h,500))
  assert(B.add(p,"ammo",1000+h,200))
 end
 assert(B.weight(p)>595000 and B.weight(p)<=B.capacityNow(p))
 local pending=assert(B.beginTransfer(p,"deposit",1044,100,0))
 local encoded=B.encode(pending)
 -- Modifiers may be disabled when loading or reconciling a reserved transfer.
 B.artifactCarry=0;B.talentCarry=0;B.talentAmmo=0
 local loaded,reason=B.decode(encoded)
 assert(loaded,"valid combined Hideout/artifact/talent capacity refused on reload: "..tostring(reason))
 local done,state=assert(B.finishTransfer(loaded,0,true))
 assert(state=="success" and done.ammo[1044]==100)
 assert(B.decode(B.encode(done)))
 local bad=B.copy(done);bad.hideout={}
 assert(not B.decode(B.encode(bad)),"unearned permanent capacity must not be accepted")
 assert(B.room(done,"ammo",1044)==0,"no extra live capacity granted")
 B.artifactCarry=oldCarry;B.talentCarry=oldTalent;B.talentAmmo=oldAmmo
 print("PASS QA: combined Hideout, artifact and talent capacity reload, reserved deposit completion, invalid capacity rejection, live limits")
end)()

;(function()
 local B=mod("fieldkit_backpack")
 local p=B.new()
 p.hideout={[8]={level=3,left=0,output=0}};p.portfolio="FK1|1234|0|AAPL:100000000"
 p.supplies.ration=2;p.ammo[12345]=30
 local raw=B.encode(p)
 local seed=159
 local function rng(n)seed=(seed*48271)%2147483647;return seed%n+1 end
 local payloads={"", "broken", string.rep("x",B.maxBytes+1), "FIELDKIT_BACKPACK_10\nHO,8,999,0,0\n", "FIELDKIT_BACKPACK_10\nIM,0,1,1\n", "FIELDKIT_BACKPACK_10\nCT,9999,9999\n"}
 for i=1,350 do
  local at=rng(#raw)
  local s
  if i%3==0 then s=raw:sub(1,at-1)..string.char(rng(255))..raw:sub(at+1)
  elseif i%3==1 then s=raw:sub(1,at)
  else s=raw:sub(1,at-1)..raw:sub(at+1) end
  payloads[#payloads+1]=s
 end
 for i,s in ipairs(payloads) do
  local ok,v=pcall(B.decode,s)
  assert(ok,"corrupt saved backpack raised a runtime error in case "..i..": "..tostring(v))
  if v then assert(B.decode(B.encode(v)),"accepted save cannot roundtrip: "..i) end
 end
 local S=mod("fieldkit_settings")
 local c=S.defaults({language=0/0,civDensity=math.huge,frHealth=-math.huge,bindKeys="broken",bindPads={inventory={}},musicZones={{x=0/0,y=1,z=1}}})
 assert(c.language==1 and c.civDensity==100 and c.bindKeys.inventory=="I" and c.bindPads.inventory=="LB+Y" and #c.musicZones==0)
 print("PASS QA: 356 deterministic malformed/truncated save cases, accepted-state roundtrip, invalid settings and nonfinite numeric guards")
end)()

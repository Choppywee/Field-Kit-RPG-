-- Deterministic source simulation. No game process or GPU is involved.
package.preload.fieldkit_bodycam=function()return dofile("scripts/lib/fieldkit_bodycam.luau")end
package.preload.fieldkit_camera=function()return dofile("scripts/lib/fieldkit_camera.luau")end
package.preload.fieldkit_fracture_config=function()return dofile("scripts/lib/fieldkit_fracture_config.luau")end
math.clamp=math.clamp or function(x,a,b)return math.max(a,math.min(b,x))end
math.round=math.round or function(x)return math.floor(x+.5)end
table.find=table.find or function(t,v)for i,x in ipairs(t)do if x==v then return i end end end
table.clone=table.clone or function(t)local o={} for k,v in pairs(t)do o[k]=v end return o end
buffer={create=function()return {v=0} end,readi32=function(b)return b.v end,writei32=function(b,i,v)b.v=v end}
local C=require("fieldkit_camera")
local B=C.body
package.preload.fieldkit_hant=function()return dofile("scripts/lib/fieldkit_hant.luau")end
package.preload.fieldkit_locale180=function()return dofile("scripts/lib/fieldkit_locale180.luau")end
package.preload.fieldkit_locale180_art=function()return dofile("scripts/lib/fieldkit_locale180_art.luau")end
package.preload.fieldkit_toggle_ui=function()return dofile("scripts/lib/fieldkit_toggle_ui.luau")end
local S=dofile("scripts/lib/fieldkit_settings.luau")
local function assertEqual(a,b,m) assert(a==b,m or (tostring(a).." ~= "..tostring(b))) end
local function fixture(saved)
 local c=S.defaults(saved);local f={events={},writes=0,sends={},calls={},now=0,visible=false,id=0,car=false,unsafe=false,heading=0,bone=true,px=11,pz=5,look=0,notices={},draws={},refuse=false}
 local host={native={resolve=function(n)return (f.wall or not n:find("SHAPETEST",1,true)) and (not f.missing or n~=f.missing) end},
  joaat=function(s)return ({SKEL_Spine3=22,SKEL_Head=23,SKEL_L_UpperArm=24,SKEL_R_UpperArm=25,SKEL_L_Forearm=26,SKEL_R_Forearm=27})[s] or 123 end,time={now=function()return 1798336800 end},
  events={on=function(n,fn)f.events[n]=fn end,emit=function(n)f.sends[#f.sends+1]=n;return not f.refuse end}}
 local function call(n,s,...)
  f.calls[n]=(f.calls[n] or 0)+1
  local args={...}
  if n=="PED::IS_PED_IN_ANY_VEHICLE" then return true,f.car
  elseif n=="PED::IS_PED_RAGDOLL" or n=="PED::IS_PED_SWIMMING" or n=="PED::IS_PED_FALLING" or n=="PED::IS_PED_CLIMBING" then return true,f.unsafe
  elseif n=="ENTITY::GET_ENTITY_BONE_INDEX_BY_NAME" or n=="PED::GET_PED_BONE_INDEX" then return true,f.bone and args[2] or -1
  elseif n=="ENTITY::GET_WORLD_POSITION_OF_ENTITY_BONE" then
    local q=f.pose and f.pose[args[2]]
    if q then return true,f.px+q[1],12+q[2],f.pz+1+q[3] end
    return true,f.px,12,f.pz+1
  elseif n=="WEAPON::IS_PED_ARMED" then return true,f.armed==true
  elseif n=="SHAPETEST::START_SHAPE_TEST_CAPSULE" then f.probes=(f.probes or 0)+1;return true,f.probes
  elseif n=="SHAPETEST::GET_SHAPE_TEST_RESULT" then args[2].v=f.obstacle and 1 or 0;return true,f.pendingRay and 1 or 2
  elseif n=="ENTITY::GET_ENTITY_COORDS" then return true,f.px,12,f.pz
  elseif n=="ENTITY::GET_ENTITY_HEADING" then return true,f.heading
  elseif n=="CAMERA::GET_GAMEPLAY_CAM_ROT" then return true,f.pitch or 0,0,f.look
  elseif n=="CAMERA::CREATE_CAMERA" then f.id=f.id+1;return true,f.id
  elseif n=="CAMERA::SET_CAM_COORD" then f.pos={args[2],args[3],args[4]};return not f.coordFail
  elseif n=="CAMERA::SET_CAM_ROT" then f.rot={args[2],args[3],args[4]};return true
  elseif n=="CAMERA::SET_CAM_FOV" then f.fov=args[2];return true
  elseif n=="CAMERA::SET_CAM_ACTIVE" then return true
  elseif n=="CAMERA::RENDER_SCRIPT_CAMS" then f.visible=args[1];return true
  elseif n=="CAMERA::DOES_CAM_EXIST" then return true,true
  elseif n=="CAMERA::DESTROY_CAM" then f.destroyed=(f.destroyed or 0)+1;return true
  elseif n=="ENTITY::GET_ENTITY_SPEED" then return true,3
  elseif n=="PED::IS_PED_SHOOTING" then return true,f.shooting==true
  elseif n=="ANIMSCENE::_IS_CUTSCENE_PLAYING" then return true,false
  end
  error("unexpected native "..n.." "..s)
 end
 f.a=C.new(host,call,function(m)f.notices[#f.notices+1]=m end)
 C.connect(f.a,host,c,S,function()f.writes=f.writes+1 end)
 f.c=c
 function f:tick(dt,safe,menu,aim)
  self.now=self.now+(dt or .1);self.a:poll(self.now,false)
  self.a:update(c,"player",safe~=false,menu==true,aim==true,self.now)
 end
 function f:steps(n,safe,menu,aim) for i=1,n do self:tick(.1,safe,menu,aim) end end
 function f:receive(name) assert(self.events["fieldkit.view."..name]);self.events["fieldkit.view."..name]() end
 function f:enable() self.a:bodyAction(self.now,1);self:steps(5);assertEqual(self.sends[#self.sends],"fieldkit.view.read") end
 function f:draw(show)
  self.a:drawBody(c,{available=function()return true end,viewport_size=function()return 1920,1080 end,
   draw_rect=function(...)self.draws[#self.draws+1]={"rect",...} end,
   draw_image=function(...)self.draws[#self.draws+1]={"image",...} end,
   draw_text_px=function(...)self.draws[#self.draws+1]={"text",...} end},show)
 end
 return f
end
local f=fixture()
assert(not f.c.bodycam and f.c.bodycamRig and f.c.bodycamFov==110)
f:steps(5);assertEqual(#f.sends,0);assert(next(f.calls)==nil)
f:draw(true);assertEqual(#f.draws,0)
f:enable();assert(not f.visible);f:receive("off");f:tick()
assert(f.visible and f.a.mode=="body" and f.a.body.active)
assertEqual(f.fov,110);assert(math.abs(f.pos[2]-12.42)<.0001 and math.abs(f.pos[3]-6.08)<.0001)
f.px=12;f.look=1;f:tick(.025);assert(f.pos[1]<11.8);assert(math.abs(f.rot[3]-1)<.12)
assertEqual(f.calls["ENTITY::GET_ENTITY_BONE_INDEX_BY_NAME"],6)
f.c.bodycamFov=120;f:tick();assertEqual(f.fov,120);assertEqual(f.calls["CAMERA::SET_CAM_FOV"],2)
f:draw(true);assert(#f.draws>=4);local count=#f.draws;f:draw(false);assertEqual(#f.draws,count)
f:tick(.1,true,false,true);assert(not f.visible and not f.a.body.active and f.destroyed==1)
f:tick(.1,true,false,false);assert(f.visible and f.a.body.active)
f:tick(.1,true,true);assert(not f.visible and not f.a.body.active)
f:tick();assert(f.visible)
f.car=true;f:tick();assert(not f.visible);f.car=false
f:steps(5);assertEqual(f.sends[#f.sends],"fieldkit.view.read");f:receive("off");f:tick();assert(f.visible)
f:tick(.1,false);assert(not f.visible and not f.a.body.active)
f.a:bodyAction(f.now,-1);f:tick();assert(not f.c.bodycam and not f.a.id)
print("PASS Bodycam chest rig: default disabled, verified bone mount, lag, live FOV, timestamp/optics, aim/menu/vehicle/mission teardown, reset")
-- Existing VISE FPS is borrowed, not disabled or saved as a new preference.
f=fixture();f:enable();f:receive("on");f:tick();assert(not f.a.id and f.a.body.active and not f.a.body.owned and not f.c.viseView)
f.a:bodyAction(f.now,-1);f:tick();assertEqual(#f.sends,1);assert(not f.a.body.active)
-- True FPS mode is controlled by the shared VISE bridge and restores off.
f=fixture({bodycamRig=false});f:enable();f:receive("off");f:tick();assertEqual(f.sends[#f.sends],"fieldkit.view.enable")
f:receive("on");f:tick();assert(f.a.body.active and f.a.body.owned and not f.a.id)
f:tick(.1,false);assertEqual(f.sends[#f.sends],"fieldkit.view.disable");f:receive("off");f:tick(.1,false);assert(not f.a.body.owned)
f:steps(5);assertEqual(f.sends[#f.sends],"fieldkit.view.read")
f.a:bodyAction(f.now,-1);f:receive("off");f:tick();assert(not f.a.body.active)
print("PASS Bodycam VISE FPS ownership: confirmed activation, external FPS preserved, mission suspend, restored prior view")
-- Bad bone and failed transforms fall back without creating a competing camera.
f=fixture();f.bone=false;f:enable();f:receive("off");f:tick();assert(not f.a.id and f.sends[#f.sends]=="fieldkit.view.enable")
f:receive("on");f:tick();assert(f.a.body.active)
f=fixture();f.coordFail=true;f:enable();f:receive("off");f:tick();assert(not f.a.id and f.destroyed==1 and f.sends[#f.sends]=="fieldkit.view.enable")
f=fixture({bodycamRig=false});f:enable();f:receive("off");f:tick()
f.a:bodyAction(f.now,-1);f:receive("on");f:tick();assertEqual(f.sends[#f.sends],"fieldkit.view.disable");f:receive("off");f:tick();assert(not f.a.body.owned)
f=fixture({bodycamRig=false});f:enable();f:receive("off");f:tick()
f:receive("failed");f:tick();assertEqual(f.sends[#f.sends],"fieldkit.view.read");f:receive("on");f:tick();assert(f.a.body.owned)
f.a:bodyAction(f.now,-1);f:tick();assertEqual(f.sends[#f.sends],"fieldkit.view.disable")
f:receive("unavailable");f:tick();assertEqual(f.sends[#f.sends],"fieldkit.view.read")
f:receive("failed");f:tick();local total=#f.sends;f:steps(20);assertEqual(#f.sends,total)
f.a:bodyAction(f.now,-1);f:tick();assertEqual(f.sends[#f.sends],"fieldkit.view.disable")
f:receive("off");f:tick();assert(not f.a.body.owned)
f=fixture();f:enable();f:receive("unavailable");f:steps(20);assertEqual(#f.sends,1);assert(not f.visible)
assertEqual(B.utc(1709164800),"2024-02-29  00:00:00 UTC");assert(not B.utc(nil))
local p,r,h=B.rotation({p=0,h=3.13},0,0,-3.13,.016,{bodycamLag=120,bodycamShake=0},0,0,0,false)
assert(math.abs(h)>3)
p,r,h=B.rotation({p=0,h=0},.2,0,1,.016,{bodycamLag=120,bodycamShake=100},1,4,1,true)
assert(math.abs(p-.2)<.0001 and math.abs(h-1)<.0001)
local d=S.defaults({bodycam=true,bodycamFov=999,bodycamLag=-5,bodycamGrain=25})
assert(d.bodycam and d.bodycamFov==120 and d.bodycamLag==0 and d.bodycamGrain==25);C.reset(d);assert(not d.bodycam and d.bodycamFov==110)
print("PASS Bodycam fallbacks, partial failure, uncertain readback, bounded retry, disabled overhead, angle wrapping, UTC, and settings migration")

-- Pose clearance, exposure to rapid turns, settings and collision fallback.
f=fixture({bodycamShake=0,bodycamLag=0});f:enable();f:receive("off");f:tick()
f.armed=true;f.pose={[24]={0,.40,.10}};f:tick()
assert(f.pos[2]>12.60 and f.pos[2]<12.77,"arm clearance")
f.pose=nil;f.armed=false;f:tick();assert(f.pos[2]>12.42,"bounded retreat")
f:steps(10);assert(math.abs(f.pos[2]-12.42)<.001)
f.look=math.rad(100);f:tick();assert(not f.visible)
f.look=math.rad(80);f:tick();assert(not f.visible,"angle hysteresis")
f.look=math.rad(65);f:tick();assert(f.visible)
f.c.bodycamSide=10;f.c.bodycamHeight=20;f.c.bodycamFov=85;f.look=0;f:tick()
assert(math.abs(f.pos[1]-(f.px+.1))<.001 and math.abs(f.pos[3]-6.2)<.001 and f.fov==85)
f=fixture();f.wall=true;f:enable();f:receive("off");f:tick();assert(not f.visible)
f:tick();assert(f.visible);f.obstacle=true;f:steps(3);assert(not f.visible)
f.obstacle=false;f:steps(3);assert(f.visible);assert(f.probes<=8)
f=fixture();local original=f.c.bodycam;assert(B.profileIndex(f.c)==1)
f.a:profileAction(1);assert(B.profileIndex(f.c)==2 and f.c.bodycam==original and f.c.bodycamFov==95)
f.a:profileAction(1);assert(B.profileIndex(f.c)==3 and not f.c.bodycamRig and f.c.bodycam==original)
f.a:profileAction(1);assert(B.profileIndex(f.c)==1)
f.c.bodycamSide=5;assert(B.profileIndex(f.c)==0)
local new=S.defaults({bodycam=true,bodycamRig=true,bodycamForward=999,bodycamHeight=-99,bodycamSide=99,bodycamFov=70})
assert(new.bodycam and new.bodycamForward==65 and new.bodycamHeight==-15 and new.bodycamSide==25 and new.bodycamFov==85)
print("PASS Bodycam 1.5.7 adaptive mount, arm clearance, look hysteresis, adjustable lens, wall sweep, profile and migration")

local remap=S.defaults()
for _,id in ipairs({"tabNext","tabPrev","talentOpen","talentPrev","talentNext","talentFilter","talentRespec","talentPrestige","questConfirm","questCancel","shopSort","shopTextSearch","shopAmmoDown","buildScan","buildFavorite","buildF4"}) do
 assert(remap.bindKeys[id] and remap.bindPads[id],id)
end
assert(S.setBind(remap,"talentFilter","keyboard","F3"))
assert(S.setBind(remap,"talentFilter","controller","RB+Y"))
assert(S.setBind(remap,"tabNext","keyboard","HOME"))
assert(not S.setBind(remap,"talentPrestige","keyboard","HOME"))
assert(not S.setBind(remap,"shopTextSearch","controller","DPAD_UP"))
assert(S.setBind(remap,"buildF4","keyboard","F5"))
assert(S.setBind(remap,"buildF4","controller","BACK"))
local reload=S.defaults(remap)
assert(reload.bindKeys.tabNext=="HOME" and reload.bindKeys.talentFilter=="F3" and reload.bindPads.talentFilter=="RB+Y" and reload.bindKeys.buildF4=="F5" and reload.bindPads.buildF4=="BACK")
assert(reload.bindKeys.partyMenu=="P" and reload.bindPads.partyMenu=="RB+DPAD_DOWN")
assert(S.padMatch(reload.bindPads.talentFilter,function(k)return k=="Y" end,function(k)return k=="RB" end))
print("PASS contextual keyboard/controller remap, collision guards, old shortcut preservation, and config roundtrip")

-- 1.5.8 defaults and one-time legacy shortcut migration; controls in other contexts stay intact.
do
 local c=S.defaults()
 assert(c.bindKeys.inventory=="I" and c.bindPads.inventory=="LB+Y" and c.bindKeys.buildI=="I" and c.bindKeys.boost=="SHIFT")
 for _,old in ipairs({"B","SHIFT"}) do
  c=S.defaults({bindKeys={inventory=old},bindPads={inventory="RB+Y"},language=6})
  assert(c.bindKeys.inventory=="I" and c.bindPads.inventory=="RB+Y" and c.language==6 and c.inventoryKey158)
 end
 c=S.defaults({bindKeys={inventory="B",trade="I"}})
 assert(c.bindKeys.inventory=="B" and c.bindKeys.trade=="I") -- never steal an active binding
 c=S.defaults({bindKeys={inventory="F5"},language=2})
 assert(c.bindKeys.inventory=="F5" and c.language==2)
 assert(S.setBind(c,"inventory","keyboard","SHIFT"))
 assert(S.defaults(c).bindKeys.inventory=="SHIFT") -- explicit post-update remap
 print("PASS 1.5.8 inventory I default, one-time B/Shift migration, conflict safety, custom binds and controller preservation")
end
do
 for _,lang in ipairs({2,6}) do
  for _,s in ipairs({"FIELDKIT / TALENT TREE","CURRENT RANK","FIELDKIT / LAZARUS IMPLANTS","Build / Post guard","Main tab next","Normal artifact drop (%)"}) do
   assert(S.translate(s,lang)~=s,s)
   local n=S.fitLabel(s,lang,18,94)
   assert(S.labelWidth(s,lang,n)<=94.01 and n>0)
  end
  assert(S.translate("RANK 5 / 10",lang)==S.translate("RANK",lang).." 5 / 10")
  assert(S.translate("WALLET $400",lang)==S.translate("WALLET",lang).." $400")
  assert(S.translate("Unnamed custom item",lang)=="Unnamed custom item")
  assert(S.defaults({language=lang}).language==lang)
  local c={255,255,255,255}
  local image=false
  assert(S.drawLocalized({draw_image=function(path) image=path:match("label_%d+%.png")~=nil;return true end},lang,0,0,S.translate("FIELDKIT / TALENT TREE",lang),15,c,0) and image)
  local px
  assert(S.drawLocalized({load_font=function(_,p)px=p;return 100 end,push_font=function()return true end,pop_font=function()end,draw_text=function()end},lang,0,0,S.translate("RANK 5 / 10",lang),19.5,c,0))
  if px then assert(px<=19.5) end
 end
 print("PASS 1.5.8 Chinese/Russian exact and dynamic labels, fitted widths, raster and font fallback, language save")
end

do
 assert(S.defaults({language=2}).language==2 and S.defaults({language=6}).language==6)
 for lang=7,8 do
  assert(S.defaults({language=lang}).language==lang)
  assert(S.translate("Inventory",lang)=="物品欄")
  assert(S.translate("RANK 5 / 10",lang)==S.translate("RANK",lang).." 5 / 10")
  assert(S.translate("Unmapped custom name",lang)=="Unmapped custom name")
  local p;assert(S.drawLocalized({draw_image=function(path)p=path;return true end},lang,0,0,S.translate("Inventory",lang),18,{255,255,255,255},0))
  assert(p:find(lang==7 and "hant_TW_" or "hant_HK_",1,true))
 end
 assert(S.translate("Controller",7)=="控制器" and S.translate("Controller",8)=="手掣")
 assert(S.badge("language",7)~=S.badge("language",8))
 print("PASS independent Taiwan and Hong Kong/Macau Traditional locales, dialect labels, regional artwork, persistence and dynamic text")
end

do
 local c=S.defaults({bindKeys={trade="I",flight="F9"}})
 assert(c.bindKeys.trade=="I" and c.bindKeys.inventory=="B")
 assert(c.bindKeys.flight=="F9" and c.bindKeys.camReset=="NONE")
 assert(not S.recoveryKey(c,"F9","camReset"))
 assert(S.recoveryKey(S.defaults(),"F9","camReset"))
 c=S.defaults({bindKeys={inventory="I",trade="I",camReset="F9",flight="F9"},inventoryKey158=true})
 assert(c.bindKeys.trade=="I" and c.bindKeys.inventory=="B" and c.bindKeys.flight=="F9" and c.bindKeys.camReset=="NONE")
 c=S.defaults({bindKeys={inventory="NONE",settings="NONE",tabNext="NONE",trade="I"},bindPads={inventory="NONE",settings="NONE",tabNext="NONE"}})
 for _,id in ipairs({"inventory","settings","tabNext"}) do assert(c.bindKeys[id]=="NONE" and c.bindPads[id]=="NONE",id) end
 assert(c.bindKeys.character=="C" and S.hasAccess(c))
 assert(c.bindKeys.trade=="I" and S.defaults(c).bindKeys.trade=="I")
 local old=S.defaults({bindKeys={inventory="F5"},bindPads={inventory="RB+Y"},language=8})
 assert(old.bindKeys.inventory=="F5" and old.bindPads.inventory=="RB+Y" and old.language==8)
 print("PASS QA: partial/legacy default collisions, customized-key preservation, last-access recovery and explicit camera-reset ownership")
end
do
 for _,s in ipairs({string.char(224,128,128),string.char(237,160,128),string.char(240,128,128,128),string.char(244,144,128,128)}) do assert(S.trim(s,3)=="?") end
 assert(S.trim("測試界面",3)=="...")
 assert(S.trim("Русский",10)=="Русский")
 local popped=0
 local ui={load_font=function()return 71 end,push_font=function()return true end,pop_font=function()popped=popped+1 end,draw_text=function()return false end}
 local text=S.translate("RANK 5 / 10",8)
 assert(not S.drawLocalized(ui,8,0,0,text,21,{255,255,255,255},0) and popped==1)
 ui.draw_text=function()error("renderer unavailable")end
 assert(not S.drawLocalized(ui,8,0,0,text,21,{255,255,255,255},0) and popped==2)
 print("PASS QA: reject invalid UTF-8 scalars and release font on refusal/throw so fallback renders")
end
do
 local c=S.defaults()
 for _,id in ipairs({"inventory","settings","partyMenu","lab"}) do
  assert(S.setBind(c,id,"keyboard","NONE"));assert(S.setBind(c,id,"controller","NONE"))
 end
 assert(S.setBind(c,"character","controller","NONE"))
 assert(not S.setBind(c,"character","keyboard","NONE"))
 local d=S.defaults(c);assert(d.bindKeys.character=="C" and d.bindPads.character=="NONE")
 for _,id in ipairs({"inventory","settings","partyMenu","lab"}) do assert(d.bindKeys[id]=="NONE" and d.bindPads[id]=="NONE") end
 print("PASS optional shortcuts: only Character C enabled, reload preserved, final opener protected")
end

do
 for _,name in ipairs({"fieldkit_glyph_renderer","fieldkit_glyphs_sc","fieldkit_glyphs_tw","fieldkit_glyphs_hk"}) do
  package.preload[name]=function()return dofile("scripts/lib/"..name..".luau")end
 end
 local G=require("fieldkit_glyph_renderer")
 for _,lang in ipairs({2,6,7,8}) do
  local color={1,1,1,1}
  for _,key in ipairs({"RANK 5 / 10","Inventory","Clear all keyboard controls","Battery expansion"}) do
   local value=S.translate(key,lang)
   local w=assert(G.width(value,lang,20))
   local rects=0
   local ui={draw_image=function()return false end,load_font=function()error("native atlas not needed")end,
    draw_rect=function(x,y,rw,rh)assert(x>=100-w-2 and x<103 and y>=30 and rw>0 and rh>0);rects=rects+1 end}
   assert(S.drawLocalized(ui,lang,100,30,value,20,color,2) and rects>0,key)
  end
  local c=S.defaults({language=lang});assert(S.defaults(c).language==lang)
 end
 assert(S.safeFallback("Inventory","库存",2)=="Inventory")
 assert(S.safeFallback("未知𠮷","未知𠮷",2):find("U+",1,true))
 print("PASS font-independent Chinese/Russian dynamic and failed-image rendering, regional glyphs, aligned bounds and visible fallback")
end
do
 for _,device in ipairs({"keyboard","controller"}) do
  local cfg=S.defaults();local other=device=="keyboard" and "bindPads" or "bindKeys";local own=device=="keyboard" and "bindKeys" or "bindPads"
  local saved=table.clone(cfg[other])
  assert(S.clearBindings(cfg,device))
  for _,a in ipairs(S.actions) do assert(cfg[own][a[1]]=="NONE" and cfg[other][a[1]]==saved[a[1]],a[1]) end
  assert(not S.clearBindings(cfg,device=="keyboard" and "controller" or "keyboard"))
  local reloaded=S.defaults(cfg)
  for _,a in ipairs(S.actions) do assert(reloaded[own][a[1]]=="NONE",a[1]) end
 end
 print("PASS clear-all keyboard/controller, independent bindings, selection guard and saved blank controls")
end
do
 local cfg=S.defaults();local toggles=0
 local palette={selected={.1,.2,.1,1},card={.1,.1,.1,1},panel={.2,.2,.2,1},accent={.6,.8,.4,1},dark={.05,.05,.05,1},muted={.5,.5,.5,1},text={.9,.9,.9,1},warning={.9,.7,.3,1}}
 local all={}
 for _,rows in ipairs(S.groups) do for _,row in ipairs(rows) do all[#all+1]=row end end
 local function render(row)
  local labels,rects={},{}
  local X={pausePage=1,pauseIndex=1,pauseFirst=1,fracture={},pauseRows=function()return {row} end}
  S.panel(X,cfg,function(x,y,s,z,c)labels[s]=c end,function(x,y,w,h,c,r)rects[#rects+1]={x=x,y=y,w=w,h=h,c=c}end,palette,S.trim)
  return labels,rects
 end
 for _,row in ipairs(all) do
  local k=row[1]
  if type(cfg[k])=="boolean" and not row[4] and not row[7] and not S.Fracture.actions[k] and k~="musicScore" and k~="musicCal" and k~="musicZone" and k~="musicReset" then
   local prior=cfg[k]
   for _,on in ipairs({true,false}) do
    cfg[k]=on;local labels,rects=render(row);local expected=on and "ON" or "OFF";local color=S.Toggle.color(on)
    assert(labels[expected]==color,k.." toggle color")
    assert(on and color[2]>color[1] or not on and color[1]>color[2],k.." red/green")
    local knob=rects[#rects]
    assert(knob.w==12 and knob.h==12 and knob.c==color,k.." visible knob")
    assert(knob.x==(on and 1428 or 1406),k.." knob direction "..knob.x)
    assert(cfg[k]==on,k.." render does not mutate config")
   end
   cfg[k]=prior;toggles=toggles+1
  end
 end
 for _,row in ipairs(all) do
  if row[1]=="musicScore" then local labels=render(row);assert(labels["N/A"]==palette.muted and not labels["OFF"]) end
  if row[1]=="musicReset" then local labels=render(row);assert(labels["ENTER / A"]==palette.accent and not labels["OFF"]) end
  if row[1]=="frDefaults" then local labels=render(row);assert(labels["ENTER / A"]==palette.accent and not labels["OFF"]) end
 end
 assert(toggles>100,toggles)
 print("PASS "..toggles.." settings switches render green ON/right knob, red OFF/left knob, with neutral unavailable/action controls and unchanged settings")
end

-- Original FieldKit wearable-camera mode. SDK 1.2 BodyRig signatures and
-- existing scripted-camera calls only; no renderer hooks or guessed effects.
local B={}
B.rows={
 {"bodycam","Bodycam FPS","Enter / A toggles. Close settings to activate in safe free roam."},
 {"bodycamRig","Chest-mounted rig","Experimental upper-torso camera. Off uses VISE First-Person View."},
 {"bodycamProfile","Bodycam profile","Left / right or Enter / A applies a bodycam profile without enabling it.",nil,nil,nil,true,"Bodycam"},
 {"bodycamForward","Bodycam forward offset (cm)","Distance in front of the upper torso; larger values clear more of the arms.",30,65,1},
 {"bodycamHeight","Bodycam height (cm)","Vertical offset above or below the upper spine.",-15,30,1},
 {"bodycamSide","Bodycam shoulder offset (cm)","Negative left, zero centre, positive right.",-25,25,1},
 {"bodycamClearance","Adaptive body clearance","Adjust the mount around sampled head and upper-arm bones."},
 {"bodycamFov","Wide lens / camera FOV","Scripted chest camera only; native VISE FPS uses its own lens.",85,120,1},
 {"bodycamLag","Rotation lag (ms)","Small bounded look delay; disabled while aiming.",0,120,5},
 {"bodycamShake","Camera motion (%)","Footsteps, breathing and recoil response. Zero for stable view.",0,100,5},
 {"bodycamAimSafe","Use native aim camera","Temporary chest-rig release while aiming. Safer alignment and scopes."},
 {"bodycamLens","Lens edges (%)","Soft vignette, faint smudges and optical edge tint.",0,100,5},
 {"bodycamGrain","Sensor grain (%)","Subtle simulated digital sensor noise. Zero disables it.",0,100,5},
 {"bodycamHUD","Bodycam timestamp","Simulated live feed indicator and UTC timestamp; no recording."}
}
function B.defaults(c)
 c.bodycam=false;c.bodycamRig=true;c.bodycamFov=110;c.bodycamLag=45;c.bodycamShake=25
 c.bodycamAimSafe=true;c.bodycamLens=45;c.bodycamGrain=15;c.bodycamHUD=true
 c.bodycamForward=42;c.bodycamHeight=8;c.bodycamSide=0;c.bodycamClearance=true
end
local function finite(v) return type(v)=="number" and math.abs(v)<1000000 end
local function wrap(a) return (a+math.pi)%(2*math.pi)-math.pi end
local function clamp(v,a,b) return math.max(a,math.min(b,v)) end
-- These apply optical/rig settings only. Never turn the mode on or change
-- other camera or VISE ownership preferences just by choosing a profile.
B.profiles={
 {name="Bodycam",data={bodycamRig=true,bodycamFov=110,bodycamForward=42,bodycamHeight=8,bodycamSide=0,bodycamLag=45,bodycamShake=25,bodycamAimSafe=true,bodycamClearance=true}},
 {name="Tactical FPS",data={bodycamRig=true,bodycamFov=95,bodycamForward=50,bodycamHeight=18,bodycamSide=8,bodycamLag=10,bodycamShake=5,bodycamAimSafe=true,bodycamClearance=true}},
 {name="Immersive FPS",data={bodycamRig=false,bodycamFov=100,bodycamForward=42,bodycamHeight=8,bodycamSide=0,bodycamLag=0,bodycamShake=0,bodycamAimSafe=true,bodycamClearance=true}}
}
function B.profileIndex(c)
 for i,v in ipairs(B.profiles) do
  local same=true;for k,n in pairs(v.data) do if c[k]~=n then same=false;break end end
  if same then return i end
 end
 return 0
end
function B.applyProfile(c,i)
 local v=B.profiles[i];if not v then return false end
 for k,n in pairs(v.data) do c[k]=n end
 return true
end
-- Look-direction mount rather than a fixed body-heading mount. When the
-- native view points through the rear of the torso or steeply down/up,
-- yield instead of forcing weapon aim or clipping through the character.
-- Hysteresis avoids repeated release/recreate at the same angle.
function B.clearAngle(p,yaw,heading,paused)
 local maxYaw=math.rad(paused and 74 or 88)
 return math.abs(wrap(yaw-heading))<=maxYaw and p>=math.rad(paused and -43 or -55) and p<=math.rad(paused and 64 or 76)
end
-- Estimate clearance from actual animation samples. Never move bones or
-- hide body parts. Resolve only nearby head/upper arm volumes, not hands
-- or the held weapon, so normal weapon presentation remains visible.
function B.mount(c,yaw,armed,pose,last,dt)
 local fx,fy=-math.sin(yaw),math.cos(yaw)
 local rx,ry=math.cos(yaw),math.sin(yaw)
 local side=clamp(c.bodycamSide or 0,-25,25)/100
 local z=clamp(c.bodycamHeight or 8,-15,30)/100
 local forward=clamp(c.bodycamForward or 42,30,65)/100
 if c.bodycamClearance~=false and armed then forward=forward+.045;z=z+.025 end
 local need=forward
 if c.bodycamClearance~=false then
  -- Two bounded passes handle neighbouring volumes without iteration over
  -- any other entities. A conservative estimate, not a mesh intersection.
  for _=1,2 do
   for _,q in ipairs(pose or {}) do
    local along=q.x*fx+q.y*fy
    local lateral=q.x*rx+q.y*ry-side
    local vertical=q.z-z
    local radius=q.radius+.085
    local off=lateral*lateral+vertical*vertical
    if off<radius*radius and along-need<.27 and along+radius>need then
     need=math.max(need,along+math.sqrt(radius*radius-off)+.025)
    end
   end
  end
 end
 if need>.76 then return nil end
 -- Clear forward instantly, then ease only the additional offset back.
 -- Never smooth the actual position behind the moving skeleton.
 local distance=math.max(need,(last or need)-clamp(dt or .016,.001,.1)*.6)
 return fx*distance+rx*side,fy*distance+ry*side,z,distance
end
local bones={
 {"SKEL_Head",31086,.17},
 {"SKEL_L_UpperArm",45509,.13},{"SKEL_R_UpperArm",40269,.13},
 {"SKEL_L_Forearm",61163,.105},{"SKEL_R_Forearm",28252,.105}
}
local function validPoint(x,y,z) return finite(x) and finite(y) and finite(z) end

-- Rotation uses the actual gameplay look direction, not a second input handler.
-- A small bounded render-only lag never changes weapon or ped aiming data.
function B.rotation(last,p,r,h,dt,c,t,speed,shot,aiming)
 local lag=clamp(c.bodycamLag or 0,0,120)/1000
 local alpha=lag>0 and 1-math.exp(-dt/lag) or 1
 if aiming or not last then alpha=1 end
 local yaw=wrap(h+(last and clamp(wrap(last.h-h)*(1-alpha),-.087,.087) or 0))
 local pitch=p+(last and clamp((last.p-p)*(1-alpha),-.052,.052) or 0)
 local amount=aiming and 0 or clamp(c.bodycamShake or 0,0,100)/100
 local steps=clamp(speed/4,0,1)
 local amp=math.rad(0.9)*amount
 local shake=amp*(math.sin(t*32)*.35+math.sin(t*53)*.12+steps*math.sin(t*14)*.55)
 local recoil=amp*clamp(shot,0,1)*1.4
 return clamp(pitch+shake+recoil,-1.56,1.56),r+amp*(math.sin(t*7)*.3+steps*math.sin(t*18)*.5),wrap(yaw+amp*steps*math.sin(t*20)*.3),{p=pitch,h=yaw}
end
-- Pure UTC conversion works in the restricted Luau sandbox without os.date.
function B.utc(n)
 if type(n)~="number" or n~=n or n<946684800 or n>4102444799 then return nil end
 n=math.floor(n);local days=math.floor(n/86400);local rem=n%86400
 local year=1970
 local function leap(y)return y%4==0 and (y%100~=0 or y%400==0)end
 while days>=(leap(year) and 366 or 365) do days=days-(leap(year) and 366 or 365);year=year+1 end
 local month=1;local lengths={31,leap(year) and 29 or 28,31,30,31,30,31,31,30,31,30,31}
 while days>=lengths[month] do days=days-lengths[month];month=month+1 end
 return string.format("%04d-%02d-%02d  %02d:%02d:%02d UTC",year,month,days+1,math.floor(rem/3600),math.floor(rem/60)%60,rem%60)
end
function B.connect(a,host,c,S,save)
 local call,notify=a.call,a.notify
 local menu=table.clone(S.cameraMenu)
 if menu[1][1]=="viseFirst" then table.remove(menu,1) end
 local manual={"viseFirst","First-Person View","Enter / A toggles VISE. Left off, right on. Requires VISE Local Control Pipe.",nil,nil,nil,true,"Read VISE"}
 table.insert(menu,1,manual)
 local row,profileRow
 for i,r in ipairs(menu) do
  if r[1]=="bodycam" then row=table.clone(r);row[7]=true;row[8]="OFF";menu[i]=row
  elseif r[1]=="bodycamProfile" then profileRow=table.clone(r);menu[i]=profileRow end
 end
 local function profileStatus()
  if profileRow then local v=B.profiles[B.profileIndex(c)];profileRow[8]=v and v.name or "Custom" end
 end
 profileStatus()
 S.cameraMenu=menu
 local b={state="idle",owned=false,active=false,safeSince=nil,t=0,started=0}
 a.body=b
 local pending,known,deadline
 local function send(now,action,kind)
  if pending then return false end
  pending={kind=kind,action=action};deadline=now+4;manual[8]="Checking VISE..."
  if not host.events or not host.events.emit then pending=nil;manual[8]="VISE bridge unavailable";return false end
  local ok,res=pcall(host.events.emit,"fieldkit.view."..action)
  if not ok or res==false then pending=nil;manual[8]="VISE bridge unavailable";return false end
  return true
 end
 local function fail(msg)
  b.state="blocked";b.active=false;b.message=msg or "Unconfirmed / retry"
 end
 local function result(value,msg)
  local p=pending;pending=nil;known=value;manual[8]=msg
  if not p then return end
  if p.kind=="manual" then
   if value==true and not c.viseView then c.viseView=true;save() end
   return
  end
  if p.kind=="probe" then
   if value==false then b.state="ready"
   elseif value==true then b.state="external"
   else fail(msg) end
  elseif p.kind=="enable" then
   if value==true then b.owned=true;b.state="eye"
   elseif value==false then fail("VISE refused FPS")
   else
    -- Initial state was confirmed OFF. An uncertain write gets one readback,
    -- never a second blind enable or disable.
    b.maybeOwned=true;b.state="verifyEnable";b.message=msg
   end
  elseif p.kind=="verifyEnable" then
   if value==true then b.owned=true;b.maybeOwned=false;b.state="eye"
   elseif value==false then b.maybeOwned=false;fail(msg)
   else fail("FPS ownership unconfirmed; retry") end
  elseif p.kind=="release" then
   if value==false then b.owned=false;b.state="idle";b.fallback=false
   elseif value==true then fail("FPS release refused; retry")
   else b.state="verifyRelease";b.message=msg end
  elseif p.kind=="verifyRelease" then
   if value==false then b.owned=false;b.state="idle";b.fallback=false
   else fail("FPS release unconfirmed; retry") end
  elseif p.kind=="check" then
   if value==nil then fail(msg)
   elseif value==false and (b.state=="eye" or b.state=="external") then
    b.owned=false;fail("VISE FPS changed externally; retry")
   elseif value==true and b.state=="chest" then
    a:stop();b.state="external";b.active=false
   end
  end
 end
 if host.events and host.events.on then
  host.events.on("fieldkit.view.on",function()result(true,"ON")end)
  host.events.on("fieldkit.view.off",function()result(false,"OFF")end)
  host.events.on("fieldkit.view.failed",function()result(nil,"Unconfirmed / retry")end)
  host.events.on("fieldkit.view.unavailable",function()result(nil,"Enable Local Control Pipe in VISE")end)
 end
 function a:request(now,delta)
  if pending then return end
  if c.bodycam or b.owned or b.maybeOwned or b.state=="verifyEnable" then
   if delta~=nil then notify("Disable Bodycam FPS before changing VISE FPS") end
   return
  end
  local action="read"
  if delta~=nil then
   if delta>0 or (delta==0 and known==false) then action="enable"
   elseif delta<0 or (delta==0 and known==true) then action="disable" end
  end
  send(now,action,"manual")
 end
 function a:bodyAction(now,delta)
  local v=delta>0 or (delta==0 and not c.bodycam)
  -- Right is explicit retry, left is explicit restore, even after a refusal.
  if delta==0 and c.bodycam and b.state=="blocked" then v=true end
  c.bodycam=v;save()
  if b.state=="blocked" then b.state=b.maybeOwned and "verifyEnable" or b.owned and "eye" or "idle";b.message=nil;b.fallback=false end
  b.safeSince=nil
  if not v and a.mode=="body" then a:stop() end
 end
 function a:profileAction(delta)
  local i=B.profileIndex(c)
  if i==0 then i=delta<0 and #B.profiles or 1
  else i=(i-1+(delta<0 and -1 or 1))%#B.profiles+1 end
  B.applyProfile(c,i);b.safeSince=nil;b.rot=nil;b.distance=nil;b.anglePaused=nil;b.fallback=false
  profileStatus();save()
 end
 function a:poll(now,shown)
  if shown then profileStatus() end
  if pending and now>=deadline then result(nil,"No response / check VISE bridge") end
  if shown and not self.shown then
   if c.bodycam and not pending and (b.state=="eye" or b.state=="external" or b.state=="chest") then send(now,"read","check")
   elseif not c.bodycam then self:request(now) end
  end
  self.shown=shown
 end
 local required={
  "CAMERA::CREATE_CAMERA","CAMERA::SET_CAM_COORD","CAMERA::SET_CAM_ROT","CAMERA::SET_CAM_FOV","CAMERA::SET_CAM_ACTIVE",
  "CAMERA::RENDER_SCRIPT_CAMS","CAMERA::DOES_CAM_EXIST","CAMERA::DESTROY_CAM","CAMERA::GET_GAMEPLAY_CAM_ROT",
  "ENTITY::GET_WORLD_POSITION_OF_ENTITY_BONE","ENTITY::GET_ENTITY_COORDS","ENTITY::GET_ENTITY_HEADING"
 }
 local function available(name)
  if not host.native or not host.native.resolve then return false end
  local ok,v=pcall(host.native.resolve,name);return ok and v~=nil and v~=false
 end
 local function boneIndex(ped,name,tag)
  if available("ENTITY::GET_ENTITY_BONE_INDEX_BY_NAME") then
   local ok,i=call("ENTITY::GET_ENTITY_BONE_INDEX_BY_NAME","h,u32->i32",ped,host.joaat(name))
   if ok and type(i)=="number" and i==math.floor(i) and i>=0 and i<2048 then return i end
  end
  if available("PED::GET_PED_BONE_INDEX") then
   local ok,i=call("PED::GET_PED_BONE_INDEX","h,i32->i32",ped,tag)
   if ok and type(i)=="number" and i==math.floor(i) and i>=0 and i<2048 then return i end
  end
 end
 function b:resetMount()
  self.rot=nil;self.lastTick=nil;self.distance=nil;self.anglePaused=nil
  self.pose=nil;self.nextPose=0;self.wallClear=nil;self.ray=nil;self.nextRay=0
  self.nextMotion=0;self.speed=0;self.recoil=0;self.armed=false
 end
 -- One asynchronous world sweep at a time. Do not shorten the camera back
 -- into the torso when a wall prevents the requested mount. Briefly use
 -- the stock gameplay camera, then resume after a confirmed clear sweep.
 function b:wall(ped,x,y,z,cx,cy,cz,now)
  if not self.wallSupported then return true end
  local function nearby(q)
   return q and now-q.t<=.28 and (q.x-x)^2+(q.y-y)^2+(q.z-z)^2<=.45^2 and (q.cx-cx)^2+(q.cy-cy)^2+(q.cz-cz)^2<=.45^2
  end
  local q=self.ray
  if q then
   local ok,state=call("SHAPETEST::GET_SHAPE_TEST_RESULT","i32,buf,buf,buf,buf,b->u32",q.id,self.hit,self.point,self.normal,self.entity,false)
   if not ok or (state~=1 and state~=2) or (state==1 and now-q.t>.35) then self.ray=nil;self.wallClear=nil;return false end
   if state==2 then
    self.ray=nil
    if buffer.readi32(self.hit,0)==0 and now-q.t<=.28 then self.wallClear=q else self.wallClear=nil end
   end
  end
  if not self.ray and now>=(self.nextRay or 0) then
   buffer.writei32(self.hit,0,0)
   local ok,id=call("SHAPETEST::START_SHAPE_TEST_CAPSULE","v3,v3,f32,i32,h,i32->i32",x,y,z,cx,cy,cz,.075,511,ped,7)
   if not ok or type(id)~="number" or id<=0 then self.wallClear=nil;return false end
   self.ray={id=id,x=x,y=y,z=z,cx=cx,cy=cy,cz=cz,t=now};self.nextRay=now+.075
  end
  if nearby(self.wallClear) then return true end
  return nil
 end
 function b:rig(ped,aim,now)
  if a.id and a.mode~="body" then a:stop();return nil end
  if self.ped~=ped or not self.bone then
   if a.id then a:stop();if a.id then return nil end end
   self.ped=ped;self.bone=nil;self:resetMount()
   for _,name in ipairs(required) do if not available(name) then return false end end
   self.bone=boneIndex(ped,"SKEL_Spine3",24818)
   if not self.bone then return false end
   self.boneSamples={}
   local seen={[self.bone]=true}
   for _,spec in ipairs(bones) do
    local i=boneIndex(ped,spec[1],spec[2])
    if i and not seen[i] then seen[i]=true;self.boneSamples[#self.boneSamples+1]={index=i,radius=spec[3],name=spec[1]} end
   end
   self.canArm=available("WEAPON::IS_PED_ARMED")
   self.canShoot=available("PED::IS_PED_SHOOTING")
   self.canSpeed=available("ENTITY::GET_ENTITY_SPEED")
   self.wallSupported=buffer and buffer.create and buffer.readi32 and buffer.writei32 and available("SHAPETEST::START_SHAPE_TEST_CAPSULE") and available("SHAPETEST::GET_SHAPE_TEST_RESULT")
   if self.wallSupported then
    self.hit=buffer.create(4);self.point=buffer.create(16);self.normal=buffer.create(16);self.entity=buffer.create(16)
   end
  end
  local ok,x,y,z=call("ENTITY::GET_WORLD_POSITION_OF_ENTITY_BONE","h,i32->v3",ped,self.bone)
  local got,px,py,pz=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",ped,true)
  local head,heading=call("ENTITY::GET_ENTITY_HEADING","h->f32",ped)
  local rot,p,r,h=call("CAMERA::GET_GAMEPLAY_CAM_ROT","i32->v3",2)
  if not (ok and got and head and rot and validPoint(x,y,z) and validPoint(px,py,pz) and finite(heading) and validPoint(p,r,h)) then return false end
  if (x==0 and y==0 and z==0) or (x-px)^2+(y-py)^2+(z-pz)^2>6.25 then return false end
  if not B.clearAngle(p,h,heading,self.anglePaused) then self.anglePaused=true;self.wallClear=nil;self.ray=nil;return "pause","Native view / look angle" end
  self.anglePaused=false
  local dt=clamp(now-(self.lastTick or now-.016),.001,.1);self.lastTick=now
  -- Relative animated samples update at 20 Hz, or immediately on a rapid
  -- torso turn. Ignore invalid/aliased bones (some models lack these tags).
  if c.bodycamClearance~=false and (not self.pose or now>=self.nextPose or math.abs(wrap(heading-(self.poseHeading or heading)))>.15) then
   local pose,parts={},{}
   for _,q in ipairs(self.boneSamples) do
    local good,bx,by,bz=call("ENTITY::GET_WORLD_POSITION_OF_ENTITY_BONE","h,i32->v3",ped,q.index)
    if good and validPoint(bx,by,bz) and not (bx==0 and by==0 and bz==0) then
     bx,by,bz=bx-x,by-y,bz-z
     local d=bx*bx+by*by+bz*bz
     if d>.001 and d<1.44 then
      local part={x=bx,y=by,z=bz,radius=q.radius};pose[#pose+1]=part;parts[q.name]=part
     end
    end
   end
   -- Sample a point between each shoulder and elbow to approximate the
   -- upper-arm capsule; no changes to the model and no hand/weapon culling.
   for _,side in ipairs({"L","R"}) do
    local upper,elbow=parts["SKEL_"..side.."_UpperArm"],parts["SKEL_"..side.."_Forearm"]
    if upper and elbow then pose[#pose+1]={x=(upper.x+elbow.x)/2,y=(upper.y+elbow.y)/2,z=(upper.z+elbow.z)/2,radius=.13} end
   end
   self.pose=pose;self.nextPose=now+.05;self.poseHeading=heading
  end
  if now>=(self.nextMotion or 0) then
   self.nextMotion=now+.05
   if self.canSpeed and (c.bodycamShake or 0)>0 and not aim then
    local moving,s=call("ENTITY::GET_ENTITY_SPEED","h->f32",ped)
    self.speed=moving and finite(s) and clamp(s,0,12) or 0
   else self.speed=0 end
   if self.canArm and c.bodycamClearance~=false then
    local armed,v=call("WEAPON::IS_PED_ARMED","h,i32->b",ped,7);self.armed=armed and v==true
   else self.armed=false end
   if self.canShoot and ((c.bodycamShake or 0)>0 or c.bodycamClearance~=false) then
    local firing,v=call("PED::IS_PED_SHOOTING","h->b",ped)
    if firing and v==true then self.recoil=1 end
   end
  end
  self.recoil=math.max(0,(self.recoil or 0)-dt*8)
  p,r,h,self.rot=B.rotation(self.rot,p,r,h,dt,c,now,self.speed or 0,self.recoil,aim)
  local dx,dy,dz,d=B.mount(c,h,aim or self.armed or self.recoil>.15,self.pose,self.distance,dt)
  if not dx then self.distance=nil;self.wallClear=nil;return "pause","Native view / body clearance" end
  self.distance=d
  local cx,cy,cz=x+dx,y+dy,z+dz
  local clear=self:wall(ped,x,y,z,cx,cy,cz,now)
  if clear==nil then return "pause","Native view / obstacle check" end
  if not clear then return false end
  if not a.id then
   local made,id=call("CAMERA::CREATE_CAMERA","u32,b->i32",host.joaat("DEFAULT_SCRIPTED_CAMERA"),false)
   if not made or type(id)~="number" or id==0 then return false end
   a.id=id;a.mode="body";self.fov=nil
  end
  local id=a.id;local fov=clamp(c.bodycamFov or 110,85,120)
  -- SDK helpers default the final dirty flag to TRUE for live transforms.
  if not call("CAMERA::SET_CAM_COORD","i32,v3,b->",id,cx,cy,cz,true) or not call("CAMERA::SET_CAM_ROT","i32,v3,i32,b->",id,p,r,h,2,true) then return false end
  if self.fov~=fov then if not call("CAMERA::SET_CAM_FOV","i32,f32->",id,fov) then return false end;self.fov=fov end
  if not a.visible then
   if not call("CAMERA::SET_CAM_ACTIVE","i32,b->",id,true) then return false end
   a.visible=true
   if not call("CAMERA::RENDER_SCRIPT_CAMS","b,b,i32,b,b,i32->",true,false,0,true,false,0) then return false end
  end
  return true
 end
 local function status(s) if row then row[8]=s end end
 function b:tick(ped,safe,menuOpen,aim,now)
  now=now or self.t;self.t=now;self.active=false
  -- No native queries or polling when disabled and no transition is owed.
  if not c.bodycam and not self.owned and not self.maybeOwned and self.state~="verifyEnable" and self.state~="verifyRelease" and not (pending and pending.kind=="enable") then
   if a.mode=="body" and a.id then a:stop();status("Restoring camera");return true end
   if self.lastTick or self.ray then self:resetMount() end;self.state="idle";self.safeSince=nil;self.fallback=false;status("OFF");return false
  end
  if a.id and a.mode~="body" then a:stop();if a.id then status("Restoring camera");return true end end
  local valid=c.bodycam and c.enabled and safe and ped~=nil
  if valid then
   local ok,car=call("PED::IS_PED_IN_ANY_VEHICLE","h,b,b,b->b",ped,false,false,false)
   valid=ok and car==false
   if valid and (now>=(self.nextSafety or 0) or self.safetyPed~=ped) then
    self.nextSafety=now+.12;self.safetyPed=ped;self.onFoot=true
    for _,name in ipairs({"IS_PED_RAGDOLL","IS_PED_SWIMMING","IS_PED_FALLING","IS_PED_CLIMBING"}) do
     local success,v=call("PED::"..name,"h->b",ped)
     if not success or v~=false then self.onFoot=false;break end
    end
   end
   valid=valid and self.onFoot==true
  end
  if valid then self.safeSince=self.safeSince or now else self.safeSince=nil end
  if self.state=="verifyEnable" or self.state=="verifyRelease" then
   if not pending then local kind=self.state;if not send(now,"read",kind) then fail("VISE readback unavailable") end end
   status("Checking camera ownership");return true
  end
  if self.state=="blocked" then status(self.message or "Unconfirmed / retry");if a.mode=="body" then a:stop() end;return true end
  if self.owned and (not valid or (c.bodycamRig and not self.fallback and not menuOpen)) then
   if not pending then self.state="releasing";if not send(now,"disable","release") then fail("FPS release unavailable; retry") end end
   status("Restoring previous view");return true
  end
  if not valid or menuOpen then
   if a.mode=="body" and a.id then a:stop() end
   if self.lastTick or self.ray then self:resetMount() end
   if not valid and not pending and not self.owned then self.state="idle";self.fallback=false end
   status(c.bodycam and (menuOpen and "ON / close menu to activate" or "ON / safe on-foot only") or "Restoring previous view")
   return true
  end
  if now-self.safeSince<.25 or pending then status("Checking camera / waiting");return true end
  if self.state=="idle" then
   if not send(now,"read","probe") then fail("Enable VISE Local Control Pipe") end
   status("Checking VISE camera");return true
  end
  if self.state=="external" or self.state=="eye" then
   self.active=true;status(self.state=="external" and "VISE FPS / existing view" or "VISE FPS / active");return true
  end
  if self.state=="ready" or self.state=="chest" then
   if c.bodycamRig and not self.fallback then
    self.state="chest"
    if aim and c.bodycamAimSafe then
     if a.mode=="body" then a:stop() end;if self.lastTick or self.ray then self:resetMount() end;status("Native aim / chest paused");return true
    end
    local ok,why=self:rig(ped,aim,now)
    if ok==true then self.active=true;status("Chest rig / active");return true end
    if ok=="pause" then
     if a.mode=="body" and a.id then a:stop() end
     self.rot=nil;status(why);return true
    end
    if ok==nil then status("Restoring camera");return true end
    a:stop();self.fallback=true;self.state="ready";notify("Chest rig unavailable; using VISE FPS")
   elseif a.mode=="body" and a.id then a:stop() end
   if a.id then status("Restoring camera");return true end
   if not send(now,"enable","enable") then fail("VISE FPS unavailable") end
   status("Enabling VISE FPS");return true
  end
  return true
 end
 function a:drawBody(c,ui,show)
  if not c.enabled or not c.bodycam or not b.active or not show or not ui.available() then return end
  local w,h=ui.viewport_size();if w<=0 or h<=0 then return end
  if ui.draw_image then
   if c.bodycamLens>0 then ui.draw_image("fieldkit_assets/bodycam/lens.png",0,0,w,h,1,1,1,c.bodycamLens/100) end
   if c.bodycamGrain>0 then ui.draw_image("fieldkit_assets/bodycam/grain"..(math.floor(b.t*8)%3+1)..".png",0,0,w,h,1,1,1,c.bodycamGrain/100) end
  end
  if c.bodycamHUD and ui.draw_text_px then
   local scale=math.min(w/1600,h/900);local x=w-36*scale;local y=28*scale
   local second=math.floor(b.t)
   if b.stampSecond~=second then
    b.stampSecond=second;local stamp
    if host.time and host.time.now then local ok,n=pcall(host.time.now);if ok then stamp=B.utc(n) end end
    b.stamp=stamp or string.format("SESSION  %02d:%02d",math.floor(b.t/60)%60,second%60)
   end
   local stamp=b.stamp
   ui.draw_text_px(x,y,"FIELDKIT  /  BODYCAM",14*scale,.78,.86,.91,.94,2,2)
   ui.draw_text_px(x,y+21*scale,stamp,12*scale,.78,.86,.91,.90,2,2)
   if math.floor(b.t*2)%2==0 then ui.draw_rect(x-181*scale,y+4*scale,7*scale,7*scale,.92,.22,.24,.9,2) end
  end
 end
 function a:shutdown(now)
  a:stop()
  if b.owned and not pending then send(now,"disable","release") end
  b.active=false
 end
end
return B

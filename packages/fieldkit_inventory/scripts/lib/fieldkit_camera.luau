-- Optional third-person mirror. Calls use VISE 1.0 freecam and vise_helpers ABIs.
local C={}
C.body=require("@/fieldkit_bodycam")
C.rows={{"camFoot","On foot / experimental","Scripted view. Release aim to resume. F9 resets."},{"camCar","Vehicle / experimental","Follow the sampled vehicle gameplay view."}}
for _,k in ipairs({"Foot","Car"}) do
 for _,v in ipairs({{"Fov","FOV degrees","Zero follows native FOV. Nonzero values clamp to 15–115.",0,115,1},{"Height","Height (cm)","Vertical offset from live camera.",-100,100,5},{"Distance","Distance (cm)","Positive moves back along the camera axis.",-200,200,5},{"Smooth","Smoothing (%)","Smooth tracking offsets. Disable for immediate camera response.",0,90,5},{"Side","Horizontal (cm)","Offset to the right of the sampled view.",-100,100,5}}) do
  table.insert(C.rows,{"cam"..k..v[1],k.." / "..v[2],v[3],v[4],v[5],v[6]})
 end
end
function C.reset(c)
 for _,r in ipairs(C.rows) do c[r[1]]=r[4] and 0 or false end
 C.body.defaults(c)
end
local function finite(n)return type(n)=="number" and math.abs(n)<1000000 end
function C.new(host,call,notify)
 local a={call=call,notify=notify}
 function a:stop()
  self.previous=nil
  if not self.id then return end
  if self.visible then
   if not call("CAMERA::RENDER_SCRIPT_CAMS","b,b,i32,b,b,i32->",false,false,0,true,false,0) then return end
   self.visible=nil
  end
  local ok,exists=call("CAMERA::DOES_CAM_EXIST","i32->b",self.id)
  if ok and exists then
   call("CAMERA::SET_CAM_ACTIVE","i32,b->",self.id,false)
   if not call("CAMERA::DESTROY_CAM","i32,b->",self.id,false) then return end
  elseif not ok then return end
  self.id=nil
 end
 function a:update(c,ped,safe,menu,aim,now)
  if self.body and self.body:tick(ped,safe,menu,aim,now) then return end
  if self.mode=="body" and self.id then self:stop();return end
  if menu or aim or c.viseView or not safe or not (c.camFoot or c.camCar) then self:stop();return end
  local ok,cut=call("ANIMSCENE::_IS_CUTSCENE_PLAYING","->b")
  if not ok or cut~=false then self:stop();return end
  local got,car=call("PED::IS_PED_IN_ANY_VEHICLE","h,b,b,b->b",ped,false,false,false)
  local key=car and "camCar" or "camFoot"
  if not got or type(car)~="boolean" or not c[key] or (self.id and self.mode~=key) then self:stop();return end
  local function opt(k)return c[key..k] end
  if opt("Fov")==0 and opt("Height")==0 and opt("Distance")==0 and opt("Side")==0 and (opt("Smooth") or 0)==0 then self:stop();return end
  local pos,x,y,z=call("CAMERA::GET_GAMEPLAY_CAM_COORD","->v3")
  local rot,p,r,h=call("CAMERA::GET_GAMEPLAY_CAM_ROT","i32->v3",2)
  local f,fov=call("CAMERA::GET_GAMEPLAY_CAM_FOV","->f32")
  if not (pos and rot and f and finite(x) and finite(y) and finite(z) and finite(p) and finite(r) and finite(h) and finite(fov) and fov>=15 and fov<=120) then self:stop();return end
  local function fail()
   self:stop();c[key]=false;notify("Script camera failed / off this session")
  end
  if not self.id then
   if not host.native.resolve then fail();return end
   for _,name in ipairs({"CREATE_CAMERA","SET_CAM_COORD","SET_CAM_ROT","SET_CAM_FOV","SET_CAM_ACTIVE","RENDER_SCRIPT_CAMS","DOES_CAM_EXIST","DESTROY_CAM"}) do
    if not host.native.resolve("CAMERA::"..name) then fail();return end
   end
   local made,id=call("CAMERA::CREATE_CAMERA","u32,b->i32",host.joaat("DEFAULT_SCRIPTED_CAMERA"),false)
   if not made or type(id)~="number" or id==0 then fail();return end
   self.id=id;self.mode=key
  end
  local id=self.id
  local d,s=opt("Distance")/100,opt("Side")/100
  local u,v=math.sin(h),math.cos(h)
  x=x+d*u*math.cos(p)+s*v;y=y-d*v*math.cos(p)+s*u;z=z+opt("Height")/100-d*math.sin(p)
  local t=self.previous;local blend=(opt("Smooth") or 0)/100
  if t and blend>0 and t.ped==ped and (x-t.x)^2+(y-t.y)^2+(z-t.z)^2<9 then
    x=x+(t.x-x)*blend;y=y+(t.y-y)*blend;z=z+(t.z-z)*blend
  end
  if blend>0 then self.previous={ped=ped,x=x,y=y,z=z} else self.previous=nil end
  if not call("CAMERA::SET_CAM_COORD","i32,v3,b->",id,x,y,z,false) or not call("CAMERA::SET_CAM_ROT","i32,v3,i32,b->",id,p,r,h,2,false) or not call("CAMERA::SET_CAM_FOV","i32,f32->",id,opt("Fov")==0 and fov or math.clamp(opt("Fov"),15,115)) then fail();return end
  if not self.visible then
   if not call("CAMERA::SET_CAM_ACTIVE","i32,b->",id,true) or not call("CAMERA::RENDER_SCRIPT_CAMS","b,b,i32,b,b,i32->",true,false,0,true,false,0) then fail();return end
   self.visible=true
  end
 end
 return a
end
-- VISE bridge and the opt-in wearable camera share one ownership controller.
function C.connect(a,host,c,S,save)
 C.body.connect(a,host,c,S,save)
 function a:resetAll() C.reset(c);self:bodyAction(0,-1);self:stop() end
end
return C

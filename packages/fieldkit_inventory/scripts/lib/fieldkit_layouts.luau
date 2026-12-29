-- Layouts carry relative transforms and roles only. Runtime handles never enter storage.
local L={}
function L.capture(props,x,y,z,radius)
 local list={}
 for _,o in ipairs(props) do
  local dx,dy,dz=o.x-x,o.y-y,o.z-z
  if dx*dx+dy*dy+dz*dz<=radius*radius then
   table.insert(list,{model=o.model,role=o.role,x=dx,y=dy,z=dz,yaw=o.yaw})
  end
 end
 return list
end
function L.world(v,x,y,z,yaw)
 local a=math.rad(yaw)
 return {model=v.model,role=v.role,x=x+v.x*math.cos(a)-v.y*math.sin(a),y=y+v.x*math.sin(a)+v.y*math.cos(a),z=z+v.z,yaw=(v.yaw+yaw)%360}
end
function L.attach(r,call,notice,remove,match,supported,anchor,roles)
 local ops={"Preview","Capture nearby","Rename","Duplicate","Delete twice"}
 function r:loadPlans()
  self.plans={};self.pi=1;self.po=1;self.library=false;self.pendingDelete=nil
  if not self.key then return end
  local ok,v=pcall(function()return self.host.storage.get(self.key.."_plans")end)
  if ok and type(v)=="table" then
   for _,p in ipairs(v) do
    if type(p)=="table" and type(p.name)=="string" and type(p.list)=="table" and #p.list>0 then table.insert(self.plans,p) end
   end
  end
 end
 function r:savePlans(rows)
  if not self.key then return false end
  local ok,v=pcall(self.host.storage.set,self.key.."_plans",rows)
  if not ok or not v then notice("Layout save refused");return false end
  self.plans=rows;self.pi=math.clamp(self.pi,1,math.max(1,#rows));return true
 end
 function r:plansInput(X,close)
  local b=X.bind;local n=math.max(1,#self.plans)
  self.pi=(self.pi-1+(b("up") and -1 or b("down") and 1 or 0))%n+1
  self.po=(self.po-1+(b("left") and -1 or b("right") and 1 or 0))%#ops+1
  if not b("confirm") then return end
  local p=self.plans[self.pi];local op=self.po;local rows=table.clone(self.plans)
  if op~=2 and not p then notice("Capture nearby objects first");return end
  if op==1 then
   if #self.placed+#p.list>self.cfg.buildMax then notice("Not enough free object slots");return end
   for _,o in ipairs(p.list) do
    if type(o)~="table" or not table.find(roles,o.role) or not supported(o.model) then notice("Model unavailable");return end
    for _,k in ipairs({"x","y","z","yaw"}) do if type(o[k])~="number" or not (math.abs(o[k])<1000) then notice("Bad layout");return end end
   end
   self:close();close();self.active=true;self.failed=false;self.layout=p;self.ghosts={};self.yaw=0;self.label=p.name;self.library=false
  elseif op==5 then
   if self.pendingDelete~=p then self.pendingDelete=p;notice("Confirm deletion");return end
   self.pendingDelete=nil;table.remove(rows,self.pi);self:savePlans(rows)
  else
   local list=p and p.list
   if op==2 then
    local ok,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",self.ped,true)
    if not ok or not z then return end
    list=L.capture(self.placed,x,y,z,self.cfg.buildRadius)
    if #list==0 then notice("No placed objects inside capture radius");return end
   end
   X.gear.edit={text="",i=1,letter="A",done=function(name)
    if name=="" then return false end
    local j=op==3 and self.pi or #self.plans+1
    rows[j]={name=name,list=list}
    if self:savePlans(rows) then self.pi=j;self.po=1;return true end
    return false
   end}
  end
 end
 function r:drawPlans(txt,c)
  local p=self.plans[self.pi]
  txt(90,218,"BLUEPRINTS    /    "..#self.plans.." saved     •     "..self.cfg.buildRadius.." m capture radius",22,c.accent,true)
  txt(90,280,p and p.name.."   /   "..#p.list.." empty pieces" or "Choose Capture nearby to save a layout",20,c.text,true)
  txt(90,354,"<    "..ops[self.po].."    >       Enter / A confirm",20,c.accent,true)
  txt(90,430,"Up / Down select     Left / Right action     Delete / X return",16,c.text,true)
 end
 function r:layoutTick(key,x,y,z)
  local list=self.layout.list
  if not self.job and #self.ghosts<#list then
   local o=L.world(list[#self.ghosts+1],x,y,z,self.yaw)
   local ok,id=call("VISE::_CREATE_OBJECT_TRACKED","u64,v3,b->u32",o.model,o.x,o.y,o.z,false)
   if not ok or type(id)~="number" or id<=0 then self:close();notice("Layout spawn failed");return end
   self.job={id=id,model=o.model,layout=true,untilTime=self.clock+10}
  end
  local staged={};local confirm=key("ENTER") and #self.ghosts==#list
  for i,g in ipairs(self.ghosts) do
   local o=L.world(list[i],x,y,z,self.yaw);o.h=g.h;o.uid=(self.seq or 0)+i
   if not match(g) or not call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET","h,v3,b,b,b,f32->",g.h,o.x,o.y,o.z,false,false,false,0.0) or not call("ENTITY::SET_ENTITY_HEADING","h,f32->",g.h,o.yaw) then self:close();return end
   table.insert(staged,o)
  end
  if not confirm then return end
  if not self.cfg.buildClip and self.ped then
   local ok,px,py,pz=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",self.ped,true)
   if not ok or not pz then return end
   for _,o in ipairs(staged) do
    if (o.x-px)^2+(o.y-py)^2+(o.z-pz)^2<=1 then notice("Move layout clear of player");return end
    for _,v in ipairs(self.placed) do
     if (v.x-o.x)^2+(v.y-o.y)^2+(v.z-o.z)^2<.01 then notice("Occupied pivot");return end
    end
   end
  end
  for _,o in ipairs(staged) do
   if not anchor(o,o.h) or not call("ENTITY::SET_ENTITY_ALPHA","h,i32,b->",o.h,255,false) then self:close();notice("Layout cancelled");return end
  end
  local n=#self.placed
  for _,o in ipairs(staged) do table.insert(self.placed,o) end
  self.seq=(self.seq or 0)+#staged
  if not self:save() then
   while #self.placed>n do table.remove(self.placed) end
   self:close();return
  end
  self.ghosts=nil;self.redo={};self:close();notice("Layout placed")
 end
end
return L

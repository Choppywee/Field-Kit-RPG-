-- Storage is part of the same character transaction as pack contents.
local S={roles={"Prop","Supply locker","Refrigerator","Medical station","Coffee maker","Workbench","Gate","Bed"}}
local function accepts(o,d)
 return o.role=="Supply locker" or o.role=="Refrigerator" and (d.kind=="food" or d.kind=="drink") or o.role=="Medical station" and d.kind=="medical"
end
function S.transfer(B,p,o,d,inward,n)
 if not p or p.pending or not accepts(o,d) or not B.byId[d.id] or n<1 or n%1~=0 then return end
 local t=B.copy(p);local box=t.boxes[o.uid] or {}
 local count=box[d.id] or 0
 if inward then
  if count+n>d.max or not B.take(t,"supply",d.id,n) then return end
  box[d.id]=count+n
 else
  if n>count or not B.add(t,"supply",d.id,n) then return end
  box[d.id]=count>n and count-n or nil
 end
 t.boxes[o.uid]=box
 return t
end
function S.attach(r,call,notice,match,remove)
 r.roleIndex=1;r.action=1;r.pickIndex=1
 local function near()
  local ok,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",r.ped,true)
  if not ok or not z then return end
  local best,dist=nil,36
  for _,o in ipairs(r.placed) do
   local d=(o.x-x)^2+(o.y-y)^2+(o.z-z)^2
   if d<dist and match(o) then best=o;dist=d end
  end
  return best,dist
 end
 function r:full(o)
  if not self.api then return false end
  local p=self.api and self.api.get()
  return not p or next((p.boxes or {})[o.uid] or {})~=nil
 end
 function r:station(X,close)
  local o,dist=near();local a=self.api;local p=a.get()
  if not self.key then self.info="Base storage unavailable";return end
  if not o or not p then self.item=nil;self.info="Approach a placed object within 6 m";return end
  local B=a.B
  local actions={"Rename","Move","Duplicate","Remove twice"}
  local choices={}
  local box=(p.boxes or {})[o.uid] or {}
  for _,d in ipairs(B.supplies) do
   if accepts(o,d) and ((p.supplies[d.id] or 0)>0 or (box[d.id] or 0)>0) then table.insert(choices,d) end
  end
  if o.role=="Gate" then table.insert(actions,1,"Lock / unlock");table.insert(actions,1,"Open / close")
  elseif o.role=="Coffee maker" then table.insert(actions,1,"Brew coffee")
  elseif o.role=="Bed" then table.insert(actions,1,"Rest")
  elseif o.role=="Workbench" then table.insert(actions,1,"Weapon upgrades");table.insert(actions,1,"Clothing upgrades")
  elseif o.role~="Prop" then
   for _,s in ipairs({"Deposit","Retrieve","Deposit stack","Retrieve stack"}) do table.insert(actions,s) end
   if o.role=="Medical station" then table.insert(actions,"Use from pack") end
  end
  local delta=X.bind("right") and 1 or X.bind("left") and -1 or 0
  local vertical=X.bind("down") and 1 or X.bind("up") and -1 or 0
  self.action=(self.action-1+delta)%#actions+1
  self.pickIndex=(self.pickIndex-1+vertical)%math.max(1,#choices)+1
  local d=choices[self.pickIndex];local op=actions[self.action]
  self.info=(o.name or o.role).." #"..o.uid.."    /    "..op..(o.locked and "   LOCKED" or "")
  self.item=d and (d.label.."   Pack "..(p.supplies[d.id] or 0).."    Stored "..(box[d.id] or 0)) or "No compatible supplies"
  if delta~=0 or vertical~=0 then self.confirm=nil end
  if not X.bind("confirm") then return end
  if op=="Rename" then
   X.gear.edit={text="",letter="A",i=1,done=function(n)o.name=n~="" and n or nil;self:save();return true end}
  elseif op=="Remove twice" then
   if self:full(o) then notice("Empty storage first");return end
   if self.confirm~=o then self.confirm=o;notice("Press again to remove");return end
   if remove(o) then table.remove(self.placed,table.find(self.placed,o));self.confirm=nil;self:save() end
  elseif op=="Move" or op=="Duplicate" then
   if o.open then notice("Close gate first");return end
   if self:pick(o.model,o.role) then
    self.moving=op=="Move" and o or nil;self.roleIndex=table.find(S.roles,o.role) or 1;self.yaw=o.yaw;self.manage=false;close();self.active=true
   end
  elseif op=="Weapon upgrades" then X.activateMenu("weaponupgrades",false)
  elseif op=="Clothing upgrades" then X.activateMenu("clothingupgrades",false)
  elseif op=="Rest" then
   if a.threat() then notice("Cannot rest during a hunt, mission or nearby infection");return end
   local ok,h=call("CLOCK::GET_CLOCK_HOURS","->i32")
   if not ok or type(h)~="number" or not call("CLOCK::SET_CLOCK_TIME","i32,i32,i32,b->",(h+self.cfg.buildRest)%24,0,0,false) then notice("Clock unavailable");return end
   local read,hp=call("ENTITY::GET_ENTITY_HEALTH","h->i32",self.ped)
   local got,cap=call("ENTITY::GET_ENTITY_MAX_HEALTH","h,b->i32",self.ped,false)
   if read and got and hp and hp>0 and cap and hp<cap then call("ENTITY::SET_ENTITY_HEALTH","h,i32,u64,u64,b,b->",self.ped,math.min(cap,hp+math.floor(cap*self.cfg.buildRest/24)),"0x0000000000000000","0x0000000000000000",false,false) end
   notice("Rested / "..self.cfg.buildRest.." hours")
  elseif op=="Brew coffee" then
   if self.clock<(o.brew or 0) then notice("Brewer cooling down");return end
   local t=B.copy(p)
   if B.add(t,"supply","black_coffee",1) and a.commit(t) then o.brew=self.clock+80;notice("Black Coffee added") else notice("Brew refused") end
  elseif op=="Open / close" then
   if o.locked or (o.open and dist<9) then notice("Unlock and stand at least 3 m away");return end
   if call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET","h,v3,b,b,b,f32->",o.h,o.x,o.y,o.z+(o.open and 0 or 5),false,false,false,0.0) then o.open=not o.open;o.closeAt=self.clock+self.cfg.buildDelay;self:save() end
  elseif op=="Lock / unlock" then
   if o.open then notice("Close gate before locking");return end
   o.locked=not o.locked;self:save()
  elseif d and op=="Use from pack" then a.use(d.id,false)
  elseif d then
   local inward=op:find("Deposit")~=nil
   local n=op:find("stack") and math.min(B.stackMax,(inward and p.supplies or box)[d.id] or 0) or 1
   local t=S.transfer(B,p,o,d,inward,n)
   notice(t and a.commit(t) and "Transferred" or "Check quantity and capacity")
  end
 end
end
return S

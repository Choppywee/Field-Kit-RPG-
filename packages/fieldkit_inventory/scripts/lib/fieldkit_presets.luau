local P={}
local keys={"Share","Limit","Minimum","SpawnDistance","Speed","RunRate","Hordes","Chaos","Reanimate","TrafficLaws","TrafficChaos","Reinforcements","Night","Noise","Respawn"}
local builtin={
 {"Low Chaos",20,15,1,60,0,1,false,false,false,true,0,false,false,true,true},
 {"Medium Chaos",50,40,5,60,2,2,true,false,true,true,0,true,true,true,true},
 {"Max Chaos",90,75,12,60,1,3,true,true,true,false,3,true,true,true,true}}
local actions={"Apply","Save current as new","Rename","Duplicate","Update from current","Delete twice"}
function P.new(host,S,c,notify,camera)
 local keys,builtin,prefix=keys,builtin,"outbreak"
 if camera then
  keys={};builtin={{"Vanilla"}};prefix=""
  for _,row in ipairs(S.camera.rows) do table.insert(keys,row[1]);table.insert(builtin[1],row[4] and 0 or false) end
 end
 local r={rows={},index=1,action=1}
 local function snapshot(from)
  local t={}
  for _,k in ipairs(keys) do local id=prefix..k;t[id]=from[id] end
  return t
 end
 for _,v in ipairs(builtin) do
  local t={};for i,k in ipairs(keys) do t[prefix..k]=v[i+1] end
  table.insert(r.rows,{name=v[1],data=t})
 end
 local key=camera and "camera109" or "chaos109"
 local ok,old=pcall(host.storage.get,key)
 if ok and type(old)=="table" then
  for _,v in ipairs(old) do
   if type(v)=="table" and type(v.name)=="string" and #v.name<=22 and type(v.data)=="table" then
    table.insert(r.rows,{name=v.name,data=snapshot(S.defaults(v.data))})
   end
  end
 end
 function r:save(rows)
  local custom={}
  for i=#builtin+1,#rows do table.insert(custom,rows[i]) end
  local success,result=pcall(host.storage.set,key,custom)
  if success and result then self.rows=rows;self.index=math.min(#rows,self.index);return true end
  notify("Preset save failed");return false
 end
 function r:input(X,save)
  local b=X.bind
  if b("back") or b("context") then self.open=false;self.confirm=nil;return end
  local d=b("down") and 1 or b("up") and -1 or 0
  local a=b("right") and 1 or b("left") and -1 or 0
  if d~=0 or a~=0 then self.index=(self.index-1+d)%#self.rows+1;self.action=(self.action-1+a)%#actions+1;self.confirm=nil;return end
  if not b("confirm") then return end
  local i=self.index;local row=self.rows[i];local act=self.action
  if act==1 then
   for k,v in pairs(row.data) do c[k]=v end
   save();notify("Applied "..row.name);self.open=false;return
  end
  if i<=#builtin and act~=2 and act~=4 then notify("Built-in / use Save as new");return end
  local rows=table.clone(self.rows)
  if act==6 then
   if self.confirm~=i then self.confirm=i;return end
   self.confirm=nil;table.remove(rows,i);self:save(rows)
  elseif act==5 then rows[i]={name=row.name,data=snapshot(c)};self:save(rows)
  else
   X.gear.edit={text="",letter="A",i=1,done=function(name)
    if name=="" then return false end
    for _,v in ipairs(rows) do if v.name:lower()==name:lower() then notify("Name in use");return false end end
    local target=act==3 and i or #rows+1
    rows[target]={name=name,data=act==2 and snapshot(c) or table.clone(row.data)}
    if self:save(rows) then self.index=target;self.action=1;return true end
    rows=table.clone(self.rows);return false
   end}
  end
 end
 function r:draw(rect,txt,p)
  local row=self.rows[self.index];local current="Modified"
  for _,v in ipairs(self.rows) do
   local same=true;for k,n in pairs(v.data) do if c[k]~=n then same=false;break end end
   if same then current=v.name;break end
  end
  rect(85,145,1430,640,p.background,6)
  txt(126,175,(camera and "CAMERA" or "OUTBREAK").."   /   PRESETS     •     Active  "..current,22,p.accent,true)
  txt(126,232,"↑ ↓    "..self.index.." / "..#self.rows.."    "..row.name,22,p.text,true)
  for i,k in ipairs(keys) do
   local id=prefix..k
   txt(128+math.floor((i-1)/8)*670,300+((i-1)%8)*42,k.."     "..tostring(c[id]).."  >  "..tostring(row.data[id]),18,row.data[id]==c[id] and p.muted or p.accent,true)
  end
  txt(128,685,"←   "..actions[self.action].."   →     /     Enter or A    •    Back to close",20,p.text,true)
  if self.confirm then txt(128,725,"Confirm deletion",18,p.warning,true) end
 end
 return r
end
return P

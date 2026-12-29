-- FieldKit addon API v1. Declarative registry only; no add-on code execution,
-- shared event bridge only for participating mods, no native calls or tick hooks.
local A={}
local S=require("@/fieldkit_settings")
local Farm=require("@/fieldkit_farm")
local destinations={settlement={food="FOOD",water="WATER"},farm={seeds="SEEDS",fertilizer="FERTILIZER",farm_water="FARM WATER",animal_feed="ANIMAL FEED"}}
local farmIndex={seeds=1,fertilizer=2,farm_water=3,animal_feed=4}
local allowed={ration=true,snack=true,water=true,bandage=true,medkit=true,battery=true,tourniquet=true,ammo_cache=true}
local request="fieldkit.addons.v1.request"
local response="fieldkit.addons.v1.response"
local menuEvent="vise.ui_kit.mods"
local function int(n,a,b)return type(n)=="number" and n==math.floor(n) and n>=a and n<=b end
local function ident(v)return type(v)=="string" and #v<=48 and v:match("^[a-z0-9][a-z0-9._%-]*$") and v~="fieldkit_inventory" and v~="fieldkit" and v~="vise" end
local function ascii(v,n)return type(v)=="string" and #v>=1 and #v<=n and not v:find("[^ -~]") end
local function version(v)return ascii(v,20) and v:match("^%d+%.%d+%.%d+$") end
local function text(v,n)
 if type(v)~="string" or #v==0 or #v>n*3 or not v:find("%S") or v:find("[%z\1-\31\127]") then return false end
 local ok,len=pcall(utf8.len,v);return ok and type(len)=="number" and len<=n
end
local function dense(t,max)
 if type(t)~="table" or #t>max then return false end
 local n=0;for k in pairs(t) do if not int(k,1,#t) then return false end;n+=1;if n>max then return false end end
 return n==#t
end
local function words(v,n)
 if not dense(v,9) or (#v~=8 and #v~=9) then return false end
 for i=1,#v do if not text(v[i],n) then return false end end
 return true
end
local addonFields={id=true,version=true,fingerprint=true,name=true,description=true,recipes=true}
local recipeFields={id=true,name=true,inputs=true,output=true,destination=true}
local function fields(t,allowedKeys)
 for k in pairs(t) do if not allowedKeys[k] then return false end end
 return true
end
function A.validate(a,B)
 if type(a)~="table" or not fields(a,addonFields) or not ident(a.id) or not version(a.version) or type(a.fingerprint)~="string" or #a.fingerprint~=64 or a.fingerprint:find("[^a-f0-9]") or not words(a.name,44) or not words(a.description,100) or not dense(a.recipes,4) then return false end
 local seen={}
 for _,r in ipairs(a.recipes) do
  if type(r)~="table" or not fields(r,recipeFields) or not ident(r.id) or seen[r.id] or not words(r.name,44) or not dense(r.inputs,3) or #r.inputs<1 or not dense(r.output,2) or #r.output~=2 then return false end
  seen[r.id]=true;local out=r.output[1];local qty=r.output[2]
  local dest=r.destination
  if dest~=nil then
   if type(dest)~="string" or not destinations[dest] or not destinations[dest][out] then return false end
  elseif not allowed[out] or not B.byId[out] then return false end
  if not int(qty,1,5) then return false end
  local inputs={};local units=0
  for _,v in ipairs(r.inputs) do
   if not dense(v,2) or #v~=2 or not allowed[v[1]] or not B.byId[v[1]] or inputs[v[1]] or (not dest and v[1]==out) or not int(v[2],1,10) then return false end
   inputs[v[1]]=true;units+=v[2]
  end
  if qty>=units then return false end
 end
 return true
end
function A.craft(B,p,r,batch)
 if batch==nil then batch=1 end
 if not p or p.pending or not int(batch,1,5) or type(r)~="table" or not dense(r.inputs,3) or #r.inputs<1 or not dense(r.output,2) or #r.output~=2 or not int(r.output[2],1,5) then return nil end
 local dest,id=r.destination,r.output[1];local qty=r.output[2]*batch
 if dest~=nil and (type(dest)~="string" or not destinations[dest] or not destinations[dest][id] or not p.colony) then return nil end
 local n=B.copy(p);local inputs={};local units=0
 for _,v in ipairs(r.inputs) do
  if not dense(v,2) or #v~=2 or not allowed[v[1]] or inputs[v[1]] or not int(v[2],1,10) or (not dest and v[1]==id) or not B.take(n,"supply",v[1],v[2]*batch) then return nil end
  inputs[v[1]]=true;units+=v[2]
 end
 if r.output[2]>=units or (not dest and not allowed[id]) then return nil end
 if dest=="settlement" then
  if n.colony[id]+qty>100000 then return nil end;n.colony[id]+=qty
 elseif dest=="farm" then
  local i=farmIndex[id];local a=Farm.stock(n.colony)
  if a.items[i]+qty>Farm.stockCap then return nil end
  Farm.ensure(n.colony).items[i]=a.items[i]+qty
 elseif not B.add(n,"supply",id,qty) then return nil end
 if #B.encode(n)>B.maxBytes then return nil end
 return n
end
function A.new(vise,B,cb,registry)
 local r={master=false,enabled={},localList={},rejected=0,external={},remote={},serial=0,collect=false,quote=nil,batch=1}
 if registry==nil then local ok,v=pcall(function() return require("@/fieldkit_addons_registry") end);registry=ok and v or false end
 if dense(registry,8) then
  -- A stale or manually damaged generated registry must not make an
  -- ambiguous duplicate ID controllable. Quarantine every colliding record.
  local seen={}
  for _,a in ipairs(registry) do if type(a)=="table" and ident(a.id) then seen[a.id]=(seen[a.id] or 0)+1 end end
  for _,a in ipairs(registry) do
   local ok,valid=pcall(A.validate,a,B)
   if ok and valid and seen[a.id]==1 then r.localList[#r.localList+1]=a else r.rejected+=1 end
  end
 else r.rejected=1 end
 local ok,save=pcall(vise.storage.get,"addons_v1")
 if ok and type(save)=="table" then
  r.master=save.master==true
  if type(save.enabled)=="table" then for _,a in ipairs(r.localList) do if save.enabled[a.id]==a.fingerprint then r.enabled[a.id]=a.fingerprint end end end
 end
 local function persist(master,enabled)
  local ok,v=pcall(vise.storage.set,"addons_v1",{master=master,enabled=enabled})
  if not ok or v~=true then cb.notice("Add-on preference save refused");return false end
  r.master=master;r.enabled=enabled;return true
 end
 function r:active(a)return self.master and self.enabled[a.id]==a.fingerprint end
 function r:reset()self.batch=1;self.selectedRecipe=nil;self.job=nil;self.quote=nil;self.pending=nil;self.collect=false;self.external={};self.remote={} end
 function r:emit(name,p)
  if not self.eventReady then return false end
  local ok,v=pcall(vise.events.emit,name,p);return ok and type(v)=="number"
 end
 function r:refresh()
  self:reset()
  self.serial+=1;self.scan=tostring(math.random(1,2147483646))..":"..self.serial;self.collect=true
  if not self.eventReady then cb.notice("Mod event bus unavailable");return end
  self:emit(request,{kind="scan",api=1,token=self.scan})
  self:emit(menuEvent,{kind="hello",owner="fieldkit.addons.manager"})
 end
 local function num(t)local n=0;for _ in pairs(t) do n+=1 end;return n end
 function r:receive(p)
  if not self.collect or type(p)~="table" or p.api~=1 or p.token~=self.scan or not ident(p.id) then return end
  if p.kind=="announce" and ascii(p.name,48) and version(p.version) and type(p.enabled)=="boolean" and p.capability=="toggle" then
   if not self.remote[p.id] and num(self.remote)>=8 then return end
   -- Duplicate IDs with conflicting data are quarantined, not last-writer wins.
   local old=self.remote[p.id]
   if old and (old.conflict or old.name~=p.name or old.version~=p.version or old.enabled~=p.enabled) then self.remote[p.id]={id=p.id,name=p.id,version=p.version,conflict=true};return end
   self.remote[p.id]={id=p.id,name=p.name,version=p.version,enabled=p.enabled}
  elseif p.kind=="ack" then
   local q=self.pending;local a=self.remote[p.id]
   if q and a and not a.conflict and q.id==p.id and q.nonce==p.nonce and type(p.accepted)=="boolean" and type(p.enabled)=="boolean" then
    if p.accepted and p.enabled==q.value then a.enabled=p.enabled;a.result="ACKNOWLEDGED" else a.result="CONTROL REFUSED" end
    self.pending=nil
   end
  end
 end
 function r:menu(p)
  if not self.collect or type(p)~="table" or not ascii(p.owner,96) or p.owner=="fieldkit.addons.manager" then return end
  if p.kind=="bye" then for k,a in pairs(self.external) do if a.owner==p.owner then self.external[k]=nil end end;return end
  if p.kind~="add" or not ascii(p.name,64) then return end
  local k=p.owner.."\0"..p.name
  if not self.external[k] and num(self.external)>=16 then return end
  self.external[k]={owner=p.owner,name=p.name}
 end
 -- Two passive subscriptions. SDK automatic cleanup on unload/reload.
 if vise.events and type(vise.events.on)=="function" and type(vise.events.emit)=="function" then
  local x,t=pcall(vise.events.on,response,function(p)r:receive(p)end)
  local y,u=pcall(vise.events.on,menuEvent,function(p)r:menu(p)end)
  r.eventReady=x and type(t)=="number" and t>0 and y and type(u)=="number" and u>0
 end
 local function localized(v,lang)return v[lang or 1] or (lang==9 and S.translate(v[1],9)) or v[1] end
 local function item(v,lang,qty,dest)
  local label=dest and destinations[dest][v[1]] or B.byId[v[1]].label
  return tostring(v[2]*(qty or 1)).." x "..S.translate(label,lang)
 end
 function r:rows(lang)
  local rows={{kind="master",title="Enable local add-ons",desc="Allow validated JSON recipes; no additional script slots.",status=self.master and "ON" or "OFF"}}
  if self.rejected>0 then rows[#rows+1]={kind="info",title="Invalid add-on registry",desc="Invalid entries are disabled.",status=tostring(self.rejected)} end
  if #self.localList==0 then rows[#rows+1]={kind="info",title="No local add-ons",desc="Prepare JSON manifests in the addons folder.",status="--"} end
  for _,a in ipairs(self.localList) do
   local on=self:active(a)
   rows[#rows+1]={kind="local",title=localized(a.name,lang),desc=localized(a.description,lang),status=on and "ON" or "OFF",a=a,tag=a.id.." / "..a.version}
   if on then for _,recipe in ipairs(a.recipes) do
    local selected=self.selectedRecipe==a.id..":"..recipe.id
    local qty=selected and self.batch or 1
    local ins={};for _,v in ipairs(recipe.inputs) do ins[#ins+1]=item(v,lang,qty) end
    local desc=table.concat(ins," + ").." -> "..item(recipe.output,lang,qty,recipe.destination)
    if recipe.destination then desc=desc.." / "..S.translate(recipe.destination=="farm" and "FARM SUPPLIES" or "SETTLEMENT SUPPORT",lang) end
    rows[#rows+1]={kind="recipe",title=localized(recipe.name,lang),desc=desc,status=qty>1 and S.translate("CRAFT",lang).." x"..qty or "CRAFT",a=a,recipe=recipe}
   end end
  end
  rows[#rows+1]={kind="refresh",title="Discover participating mods",desc="Scan the VISE event bus; does not load or unload scripts.",status=self.eventReady and "REFRESH" or "UNAVAILABLE"}
  local ids={};for id in pairs(self.remote) do ids[#ids+1]=id end;table.sort(ids)
  for _,id in ipairs(ids) do
   local a=self.remote[id];rows[#rows+1]={kind="remote",title=a.name,desc="Cooperative control; state reported by the mod.",tag=a.id.." / "..a.version, status=a.conflict and "ID CONFLICT" or self.pending and self.pending.id==id and "AWAITING ACK" or a.result=="CONTROL REFUSED" and a.result or (a.enabled and "ON" or "OFF"),a=a}
  end
  local keys={};for k in pairs(self.external) do keys[#keys+1]=k end;table.sort(keys)
  for _,k in ipairs(keys) do local a=self.external[k];rows[#rows+1]={kind="external",title=a.name,desc="External VISE menu; settings remain owned by that mod.",status="OPEN MENU",a=a} end
  if #ids+#keys==0 then rows[#rows+1]={kind="info",title="No participating mods found",desc="Unregistered mods are not controlled by FieldKit.",status="--"} end
  return rows
 end
 function r:input(X,lang)
  local rows=self:rows(lang);S.scroll(X,#rows)
  local b=X.bind
  if b("up") or b("down") then X.pauseIndex=(X.pauseIndex-1+(b("up") and -1 or 1))%#rows+1;self.quote=nil;self.batch=1;self.selectedRecipe=nil;S.scroll(X,#rows);return true end
  if b("context") then self:refresh();S.scroll(X,#self:rows(lang));return true end
  local row=rows[X.pauseIndex];if not row then return true end
  if row.kind=="recipe" and (b("left") or b("right")) then
   local key=row.a.id..":"..row.recipe.id
   if self.selectedRecipe~=key then self.batch=1;self.selectedRecipe=key end
   self.batch=math.clamp(self.batch+(b("left") and -1 or 1),1,5);self.quote=nil;return true
  end
  if not b("confirm") then return true end
  if row.kind=="master" then self.quote=nil;persist(not self.master,table.clone(self.enabled))
  elseif row.kind=="local" then
   self.quote=nil
   if not self.master then cb.notice("Enable local add-ons first");return true end
   local n=table.clone(self.enabled)
   if self:active(row.a) then n[row.a.id]=nil else n[row.a.id]=row.a.fingerprint end
   persist(self.master,n)
  elseif row.kind=="recipe" then
   local p=cb.get()
   if not p or not cb.eligible() or not self:active(row.a) then self.quote=nil;cb.notice("Add-on crafting unavailable in this state");return true end
   local key=row.a.id..":"..row.recipe.id
   local batch=self.selectedRecipe==key and self.batch or 1
   if not self.quote or self.quote.key~=key or self.quote.pack~=p or self.quote.batch~=batch then self.quote={key=key,pack=p,batch=batch};cb.notice("Confirm again to craft and close Settings");return true end
   -- Settings freezes safe gameplay. Close it, then commit once on the next eligible live tick.
   cb.close();self.job={a=row.a,recipe=row.recipe,pack=p,batch=batch}
  elseif row.kind=="refresh" then self:refresh()
  elseif row.kind=="remote" and not row.a.conflict then
   if self.pending then cb.notice("Refresh to clear pending mod request");return true end
   local key=row.a.id..":toggle:"..tostring(row.a.enabled)
   if not self.quote or self.quote.key~=key then self.quote={key=key};cb.notice("Confirm request to external mod");return true end
   self.quote=nil;self.serial+=1;local q={id=row.a.id,value=not row.a.enabled,nonce=self.scan..":"..self.serial}
   self.pending=q;row.a.result=nil
   if not self:emit(request,{kind="set",api=1,token=self.scan,id=q.id,enabled=q.value,nonce=q.nonce}) then self.pending=nil;row.a.result="CONTROL REFUSED" end
  elseif row.kind=="external" then
   -- Close FieldKit first. Request the registered owner's existing UI only.
   local owner,name=row.a.owner,row.a.name
   cb.close();self:emit(menuEvent,{kind="open",owner=owner,name=name})
  end
  S.scroll(X,#self:rows(lang));return true
 end
 function r:execute()
  local q=self.job;self.job=nil
  if not q then return end
  local p=cb.get()
  if p~=q.pack or not self:active(q.a) or not cb.eligible() or not cb.ready() then cb.notice("Add-on crafting unavailable in this state");return end
  local ok,n=pcall(A.craft,B,p,q.recipe,q.batch)
  if not ok or not n then cb.notice("Recipe ingredients or capacity unavailable");return end
  local saved,result=pcall(cb.commit,n)
  if saved and result==true then cb.notice("Add-on recipe completed")
  else cb.notice("Add-on recipe save refused") end
 end
 function r:draw(X,lang,txt,rect,p)
  local rows=self:rows(lang);S.scroll(X,#rows)
  for l=0,7 do
   local i=X.pauseFirst+l;local row=rows[i];if not row then break end
   local y=246+l*57;local selected=i==X.pauseIndex
   rect(126,y,1348,51,selected and p.selected or p.card,4)
   if selected then rect(126,y,4,51,p.accent) end
   txt(144,y+6,row.title,18,p.text,true,0,785)
   txt(144,y+29,row.desc,13,p.muted,false,0,870)
   if row.tag then txt(1215,y+8,row.tag,12,p.muted,false,2,338) end
   local key=row.kind=="recipe" and row.a.id..":"..row.recipe.id or row.kind=="remote" and row.a.id..":toggle:"..tostring(row.a.enabled)
   if selected and row.kind=="recipe" then txt(1215,y+8,"LEFT / RIGHT: BATCH",11,p.muted,false,2,275) end
   local status=selected and self.quote and self.quote.key==key and "CONFIRM AGAIN" or row.status
   -- Match every existing Settings toggle; waiting, refusals, conflicts and actions remain neutral.
   if status=="ON" or status=="OFF" then
    S.Toggle.draw(rect,txt,1327,y+8,125,34,status=="ON",lang,S.fitLabel)
   else
    txt(1450,y+16,status,16,p.text,true,2,225)
   end
  end
 end
 return r
end
return A

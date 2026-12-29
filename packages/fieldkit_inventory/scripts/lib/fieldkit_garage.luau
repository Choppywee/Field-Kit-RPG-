-- Live, identity-checked session garage. The supplied VISE ABI does not expose
-- a verified complete stock stored-vehicle list or mod-kit apply setter.
local Map=require("@/fieldkit_fracture_map")
local G={prices={standard=500,advanced=2500},maxOwned=64,maxRows=128,keyPrice=750}
G.actions={
 {id="repair",label="Repair vehicle"},{id="wash",label="Wash vehicle"},{id="tyres",label="Reinforced tyres"},{id="tune",label="Engine power tuning"},{id="lock",label="Door lock"},{id="engine",label="Engine on / off"},{id="plate",label="FieldKit plate / restore"},
 {id="clone",label="Clone vehicle key"},{id="usekey",label="Use cloned key"},{id="revokekey",label="Revoke cloned key"},
 {id="register",label="Register ownership"},{id="standard",label="Standard tracker"},{id="advanced",label="Advanced tracker"},{id="track",label="Select tracking target"},{id="deregister",label="Remove registration"},
}
local function encodePlate(p)
 if type(p)~="string" or #p<1 or #p>8 or not p:match("^[ -~]+$") or not p:match("%S") then return end
 return (p:gsub(".",function(c)return string.format("%02X",c:byte()) end))
end
local function decodePlate(s)return (s:gsub("%x%x",function(h)return string.char(tonumber(h,16)) end)) end
local function finite(n)return type(n)=="number" and n==n and math.abs(n)<1000000 end
local function dist(a,b)return (a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2 end
function G.new(host,call,notify,log,Store)
    local self={rows={},byHandle={},clock=0,nextScan=0,serial=0,known={},enabled=false,status="Tracking driven vehicles"}
    -- Candidate model names are factual identifiers from VISE's supplied
    -- telemetry example, not extracted game artwork or vehicle definitions.
    for _,n in ipairs({"banshee","cheetah","comet2","coquette","dominator","infernus","police","sultan","turismo","vigero"}) do
        if type(host.mm3_64)=="function" then local ok,h=pcall(host.mm3_64,n);if ok and Store.hash(h) then self.known[Store.hash(h)]=n:sub(1,1):upper()..n:sub(2) end end
    end
    local function valid(h)return type(h)=="string" and #h==16 and h~=string.rep(string.char(0),16) and host.native.handle_valid(h) end
    local function flag(n,s,w,...) local a,b=call(n,s,...);return a and b==w end
    local function model(h)local a,v=call("ENTITY::GET_ENTITY_MODEL","h->u64",h);return a and Store.hash(v) or nil end
    local function live(h,m)return valid(h) and flag("ENTITY::DOES_ENTITY_EXIST","h->b",true,h) and flag("ENTITY::IS_ENTITY_A_VEHICLE","h->b",true,h) and (not m or model(h)==m) end
    local function pos(h)
        local a,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
        if a and finite(x) and finite(y) and finite(z) then return {x=x,y=y,z=z} end
    end
    local function number(n,s,h)local a,v=call(n,s,h);if a and finite(v) then return v end end
    local function boolean(n,h)local a,v=call(n,"h->b",h);if a and type(v)=="boolean" then return v end end
    local function ty(m)
        if flag("VEHICLE::IS_THIS_MODEL_A_CAR","u64->b",true,m) then return "car" end
        if flag("VEHICLE::IS_THIS_MODEL_A_BIKE","u64->b",true,m) or flag("VEHICLE::IS_THIS_MODEL_A_BICYCLE","u64->b",true,m) or flag("VEHICLE::IS_THIS_MODEL_A_QUADBIKE","u64->b",true,m) then return "bike" end
        if flag("VEHICLE::IS_THIS_MODEL_A_BOAT","u64->b",true,m) or flag("VEHICLE::_IS_THIS_MODEL_A_JETSKI","u64->b",true,m) then return "boat" end
        if flag("VEHICLE::IS_THIS_MODEL_A_HELI","u64->b",true,m) then return "heli" end
        if flag("VEHICLE::IS_THIS_MODEL_A_PLANE","u64->b",true,m) then return "plane" end
        if flag("VEHICLE::IS_THIS_MODEL_A_TRAIN","u64->b",true,m) then return "train" end
        return "vehicle"
    end
    local function plate(h)
        if not host.native.resolve then return end
        local ok,res=pcall(host.native.resolve,"VISE::_GET_VEHICLE_PLATE_TEXT");if not ok or not res then return end
        local b=buffer.create(9);local a,n=call("VISE::_GET_VEHICLE_PLATE_TEXT","h,buf,i32->i32",h,b,9)
        if a and type(n)=="number" and n>=1 and n<=8 and n==math.floor(n) then
            local p=buffer.readstring(b,0,n);if encodePlate(p) then return p end
        end
    end
    local function key(m,p) local v=encodePlate(p);return v and m..":"..v end
    self.marker=Map.new(host,call)
    local function record(r,p,keyOverride)
        return p and p.garage and p.garage[keyOverride or r.regKey]
    end
    local function room()
        if #self.rows<G.maxRows then return true end
        local victim,score
        for i,r in ipairs(self.rows) do
            if not r.regKey and r.id~=self.current and r.id~=self.last and r.id~=self.selected then
                local rank=(r.expired and -1e12 or 0)+(r.seen or 0)
                if not score or rank<score then victim,score=i,rank end
            end
        end
        if not victim then return false end
        local r=table.remove(self.rows,victim)
        if r.h and self.byHandle[r.h]==r then self.byHandle[r.h]=nil end
        return true
    end
    local function refreshOwned(p)
        if not p then return end
        local keys={};for k in pairs(p.garage or {}) do keys[#keys+1]=k end;table.sort(keys)
        for _,k in ipairs(keys) do
            local found
            for _,r in ipairs(self.rows) do if r.regKey==k then found=r;break end end
            if not found then
                local m,hex=k:match("^(0x%x+):(%x+)$")
                if m and hex and room() then
                    self.serial=self.serial+1;local d=p.garage[k]
                    found={id=self.serial,model=m,label=self.known[m] or "Vehicle "..m:sub(-8),kind=d.kind,rank=0,source="REGISTERED",plate=decodePlate(hex),regKey=k,expired=true}
                    self.rows[#self.rows+1]=found
                end
            end
            if found then found.reg=p.garage[k] end
        end
        for _,r in ipairs(self.rows) do if r.regKey and not record(r,p) then r.regKey=nil;r.reg=nil end end
    end
    local function observe(h,source)
        if not live(h) then return nil end
        local m=model(h);if not m then return nil end
        local r=self.byHandle[h]
        if r and (r.model~=m or r.expired) then self.byHandle[h]=nil;r=nil end
        local p=plate(h);local k=p and key(m,p)
        if r and r.regKey and k and r.regKey~=k then r.expired=true;self.byHandle[h]=nil;r=nil end
        if k and r and not r.regKey then
            for _,v in ipairs(self.rows) do
                if v.regKey==k and v.expired then
                    r.regKey=k;r.reg=v.reg;v.regKey=nil;v.reg=nil
                    break
                end
            end
        end
        if not r and k then
            for _,v in ipairs(self.rows) do
                if v.regKey==k and v.expired then r=v;r.h=h;r.expired=false;r.metadataAt=0;self.byHandle[h]=r;break end
            end
        end
        if not r then
            if not room() then return nil end
            self.serial=self.serial+1
            r={id=self.serial,h=h,model=m,label=self.known[m] or "Vehicle "..m:sub(-8),kind=ty(m),rank=0,source=source,seen=self.clock}
            r.year=number("VEHICLE::_GET_VEHICLE_YEAR_FROM_MODEL","u64->i32",m)
            if not r.year or r.year<1900 or r.year>2100 then r.year=nil end
            self.rows[#self.rows+1]=r;self.byHandle[h]=r
        elseif source=="DRIVEN" then r.source="DRIVEN" end
        r.seen=self.clock
        if p then r.plate=p end
        return r
    end
    local function metadata(r,d)
        if not host.native.resolve then return end
        local function has(n) local a,b=pcall(host.native.resolve,n);return a and b~=nil and b~=false end
        if self.clock<(r.metadataAt or 0) then d.kit=r.kit;d.groups=r.groups;d.plate=r.plate;d.plateEditable=r.plateEditable;return end
        r.metadataAt=self.clock+2;r.kit=nil;r.groups=nil;r.plate=nil;r.plateEditable=false
        if has("VISE::_GET_VEHICLE_MOD_KIT_HASH") then
            local a,k=call("VISE::_GET_VEHICLE_MOD_KIT_HASH","h->u32",r.h)
            if a and type(k)=="number" and k>0 and k<4294967296 then
                r.kit=k
                local b,n=call("VISE::_GET_VEHICLE_MOD_KIT_GROUP_COUNT","u32->i32",k)
                if b and type(n)=="number" and n>=0 and n<=1024 then r.groups=n end
            end
        end
        if has("VISE::_GET_VEHICLE_PLATE_TEXT") then
            local b=buffer.create(9)
            local a,n=call("VISE::_GET_VEHICLE_PLATE_TEXT","h,buf,i32->i32",r.h,b,9)
            if a and type(n)=="number" and n>=1 and n<=8 and n==math.floor(n) then
                local p=buffer.readstring(b,0,n);if p:match("^[ -~]+$") then r.plate=p end
            end
        end
        r.plateEditable=r.plate~=nil and has("VISE::_SET_VEHICLE_PLATE_TEXT")
        d.kit=r.kit;d.groups=r.groups;d.plate=r.plate;d.plateEditable=r.plateEditable
    end
    local function read(r)
        if not r or r.expired or not live(r.h,r.model) then if r then r.expired=true;r.details=nil end;return nil end
        local h=r.h
        if r.regKey and key(r.model,plate(h))~=r.regKey then r.expired=true;r.details=nil;if self.byHandle[h]==r then self.byHandle[h]=nil end;return nil end
        local p,q=pos(self.player),pos(h)
        local d={engine=number("VEHICLE::GET_VEHICLE_ENGINE_HEALTH","h->f32",h),body=number("VEHICLE::GET_VEHICLE_BODY_HEALTH","h->f32",h),
            tank=number("VEHICLE::GET_VEHICLE_PETROL_TANK_HEALTH","h->f32",h),dirt=number("VEHICLE::GET_VEHICLE_DIRT_LEVEL","h->f32",h),
            maxSpeed=number("VEHICLE::GET_VEHICLE_ESTIMATED_MAX_SPEED","h->f32",h),speed=number("ENTITY::GET_ENTITY_SPEED","h->f32",h),
            tyres=boolean("VEHICLE::GET_VEHICLE_TYRES_CAN_BURST",h),engineRunning=boolean("VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING",h),
            locked=number("VEHICLE::GET_VEHICLE_DOOR_LOCK_STATUS","h->i32",h),distance=p and q and math.sqrt(dist(p,q)) or nil}
        metadata(r,d);r.details=d;r.seen=self.clock;return d
    end
    -- A selected saved key may recover its exact model/plate if the SDK's
    -- read-only vehicle pool snapshot is available. No new ambient entries,
    -- partial/saturated snapshot, arbitrary target, or background scan.
    local function recoverKey(r)
        if not r or not r.expired or not r.reg or not r.reg.cloned or not r.regKey or self.clock<(self.keyProbeAt or 0) then return end
        self.keyProbeAt=self.clock+5
        if not host.native.resolve then return end
        for _,name in ipairs({"VISE::_POOL_SNAPSHOT","VISE::_POOL_SNAPSHOT_AT","VISE::_GET_VEHICLE_PLATE_TEXT"}) do
            local ok,yes=pcall(host.native.resolve,name);if not ok or not yes or yes==0 then return end
        end
        local origin=pos(self.player);if not origin then return end
        local ok,n=call("VISE::_POOL_SNAPSHOT","i32->i32",1)
        if not ok or type(n)~="number" or n<1 or n>64 or n~=math.floor(n) then return end
        local found;local seen={}
        for i=0,n-1 do
            local yes,h=call("VISE::_POOL_SNAPSHOT_AT","i32,i32->h",1,i)
            if not yes or not valid(h) or seen[h] then return end
            seen[h]=true
            if live(h,r.model) then
                local q=pos(h)
                if not q then return end
                if dist(q,origin)<=35^2 then
                    local text=plate(h);if not text then return end
                    if key(r.model,text)==r.regKey then
                        if found then return end
                        found=h
                    end
                end
            end
        end
        if not found or not live(found,r.model) or key(r.model,plate(found))~=r.regKey then return end
        local prior=self.byHandle[found]
        if prior and prior~=r then
            if prior.regKey then return end
            prior.expired=true;prior.details=nil
        end
        if r.h and self.byHandle[r.h]==r then self.byHandle[r.h]=nil end
        r.h=found;r.expired=false;r.metadataAt=0;r.seen=self.clock;self.byHandle[found]=r
    end
    function self:cancel()
        self.confirm=nil;self.confirmId=nil;self.confirmAction=nil;self.confirmPrice=nil;self.confirmAccount=nil;self.confirmUntil=nil
    end
    function self:reset()
        self:cancel();self.marker:clear();self.trackKey=nil;self.trackStamp=nil;self.rows={};self.byHandle={};self.player=nil;self.char=nil;self.current=nil;self.last=nil;self.selected=nil;self.serial=0;self.nextScan=0;self.keyProbeAt=nil;self.enabled=false
    end
    function self:row(id)
        for _,r in ipairs(self.rows) do if r.id==id then return r end end
    end
    function self:select(id)if self.selected~=id then self:cancel() end;self.selected=id end
    function self:tick(dt,player,char,enabled,menu)
        self.clock=self.clock+dt
        if self.player~=player or self.char~=char then self:reset();self.player=player;self.char=char end
        self.enabled=enabled==true
        if not menu or not self.enabled or self.clock>(self.confirmUntil or 0) then self:cancel() end
        if not self.enabled or not valid(player) then self.current=nil;self.marker:clear();return end
        if self.clock<self.nextScan then return end
        self.nextScan=self.clock+.3
        local p=self.api and self.api.get()
        refreshOwned(p)
        self.current=nil;self.last=nil
        local ok,h=call("PED::GET_VEHICLE_PED_IS_USING","h,b->h",player,false)
        if ok and live(h) and flag("VEHICLE::GET_PED_IN_VEHICLE_SEAT","h,i32->h",player,h,-1) then local r=observe(h,"DRIVEN");self.current=r and r.id end
        local a,v=call("PLAYER::GET_PLAYERS_LAST_VEHICLE","->h")
        if a and live(v) then local r=observe(v,"LAST VEHICLE");self.last=r and r.id end
        -- Invalidate missing identities, never automatically reuse a stale row.
        for _=1,math.min(8,#self.rows) do
            self.audit=(self.audit or 0)%#self.rows+1;local r=self.rows[self.audit]
            if not r.expired and not live(r.h,r.model) then r.expired=true;r.details=nil;if self.byHandle[r.h]==r then self.byHandle[r.h]=nil end end
        end
        -- Only verified observed handles may update recorded coordinates. A
        -- missing streamed entity retains its last record, never a fake live GPS.
        if p then
            local update
            if self.clock>=(self.trackStamp or 0) then
            for _,r in ipairs(self.rows) do
                if r.regKey and r.reg and r.reg.tier>0 and not r.expired and live(r.h,r.model) and key(r.model,plate(r.h))==r.regKey then
                    local q=pos(r.h)
                    if q and dist(q,r.reg)>25 and self.clock>=(self.trackStamp or 0) then
                        update=update or self.api.B.copy(p);local d=update.garage[r.regKey]
                        if d then d.x=q.x;d.y=q.y;d.z=q.z end
                    end
                end
            end
            self.trackStamp=self.clock+10
            end
            if update then if self.api.commitQuiet(update) then p=update;refreshOwned(p) end end
            if not self.trackKey or not p.garage or not p.garage[self.trackKey] or p.garage[self.trackKey].tier==0 then
                self.trackKey=nil
                for _,r in ipairs(self.rows) do if r.reg and r.reg.tier>0 then self.trackKey=r.regKey;break end end
            end
            local d=self.trackKey and p.garage and p.garage[self.trackKey];local site
            if d then
                site={id=self.trackKey..":last",x=d.x,y=d.y,z=d.z}
                for _,r in ipairs(self.rows) do
                    if r.regKey==self.trackKey and not r.expired and live(r.h,r.model) and key(r.model,plate(r.h))==r.regKey then
                        if d.tier==2 then site.id=self.trackKey..":live:"..r.h;site.entity=r.h end
                        break
                    end
                end
            end
            self.marker:tick(self.clock,site~=nil,site)
            if site and not site.entity and self.marker.id and self.marker.site==site.id then
                local sig=string.format("%.1f:%.1f:%.1f",site.x,site.y,site.z)
                if self.markerCoords~=sig or self.markerCoordId~=self.marker.id then
                    local ok,yes=call("MAP::SET_BLIP_COORDS","i32,v3->b",self.marker.id,site.x,site.y,site.z)
                    if ok and yes==true then self.markerCoords=sig;self.markerCoordId=self.marker.id;self.marker.status="Last known position" end
                end
            else self.markerCoords=nil end
        else self.marker:clear() end
        if menu then
            local r=self:row(self.selected) or self:row(self.current or self.last) or self.rows[1]
            if r then self.selected=r.id;recoverKey(r);read(r) end
        end
    end
    function self:driveBonus(player)
        if not self.enabled or self.player~=player then return 0 end
        local r=self:row(self.current)
        if r and r.rank>0 and not r.expired and live(r.h,r.model) and flag("VEHICLE::GET_PED_IN_VEHICLE_SEAT","h,i32->h",player,r.h,-1) then return r.rank*.05 end
        return 0
    end
    function self:available(r,action)
        local d=r and r.details
        if not self.enabled or not r then return false end
        if action=="track" then return r.reg and r.reg.tier>0 end
        if action=="deregister" then return r.reg~=nil end
        if action=="revokekey" then return r.reg and r.reg.cloned==true end
        if action=="register" or action=="standard" or action=="advanced" or action=="clone" or action=="usekey" then
            if not d or not d.distance or d.distance>35 or not r.plate or r.expired or not self.api then return false end
            local observed=self.current==r.id or self.last==r.id or r.source=="DRIVEN"
            if action=="register" then return not r.reg and observed end
            if action=="clone" then return (r.kind=="car" or r.kind=="bike") and (r.reg and r.reg.cloned~=true or not r.reg and observed) end
            if action=="usekey" then return r.reg and r.reg.cloned==true and (d.locked==1 or d.locked==2) end
            return r.reg~=nil and r.reg.tier<(action=="standard" and 1 or 2)
        end
        if not d or r.expired or not d.distance or d.distance>35 then return false end
        if action=="repair" then return d.engine~=nil and d.body~=nil and d.tank~=nil
        elseif action=="wash" then return d.dirt~=nil
        elseif action=="tyres" then return d.tyres~=nil and (r.kind=="car" or r.kind=="bike")
        elseif action=="tune" then return d.engine~=nil and (r.kind=="car" or r.kind=="bike")
        elseif action=="lock" then return d.locked==1 or d.locked==2
        elseif action=="engine" then return d.engineRunning~=nil and d.engine~=nil
        elseif action=="plate" then return d.plateEditable==true and not r.reg end
        return false
    end
    function self:attach(api,purchase,ready,write,account)
        self.api={B=api.B,get=api.get,commitQuiet=write or api.commit,ready=ready,account=account,purchase=function(n,c,l)return ready() and api.get()~=nil and purchase(n,c,l) end}
    end
    local function uniqueIdentity(r,k)
        if not k or not live(r.h,r.model) or key(r.model,plate(r.h))~=k then return false end
        -- A duplicate *observed* live model/plate is ambiguous. Never choose one
        -- or inspect arbitrary world traffic; require one verified instance.
        for _,v in ipairs(self.rows) do
            if v~=r and v.h~=r.h and not v.expired and v.model==r.model and v.plate==r.plate and live(v.h,v.model) and key(v.model,plate(v.h))==k then return false end
        end
        return true
    end
    function self:registryAction(r,action)
        local api=self.api;local p=api and api.get()
        if not p or not r or not self.enabled or (api.ready and not api.ready()) then self:cancel();notify("Ownership storage unavailable");return end
        local k=r.regKey or (r.plate and key(r.model,r.plate))
        local old=k and p.garage and p.garage[k]
        if action=="track" then
            self:cancel()
            if old and old.tier>0 then self.trackKey=k;self.marker:clear();self.marker.next=0;notify("Tracking target selected");return end
            notify("Install a tracker first");return
        end
        local remote=action=="deregister" or action=="revokekey"
        local d=not remote and read(r)
        if not self:available(r,action) or not k then self:cancel();notify("Service unavailable; park the verified vehicle within 35 m");return end
        if not remote then
            if not d or not uniqueIdentity(r,k) then self:cancel();notify("Vehicle identity changed");return end
            local ok,driver=call("VEHICLE::GET_PED_IN_VEHICLE_SEAT","h,i32->h",r.h,-1)
            if not ok or (valid(driver) and driver~=self.player) then self:cancel();notify("Vehicle occupied");return end
        end
        local n=api.B.copy(p);n.garage=n.garage or {}
        local entry=n.garage[k];local price=0
        if action=="register" or action=="clone" then
            if action=="register" and entry or action=="clone" and entry and entry.cloned then self:cancel();notify("Garage record already exists");return end
            if not entry then
                local count=0;for _ in pairs(n.garage) do count+=1 end
                if count>=G.maxOwned then self:cancel();notify("Registration limit reached");return end
                local q=pos(r.h);if not q then self:cancel();notify("Vehicle position unavailable");return end
                entry={tier=0,x=q.x,y=q.y,z=q.z,kind=r.kind};n.garage[k]=entry
            end
            if action=="clone" then entry.cloned=true;price=G.keyPrice end
        elseif action=="deregister" then
            if not entry then self:cancel();return end
            n.garage[k]=nil
        elseif action=="revokekey" then
            if not entry or not entry.cloned then self:cancel();return end
            entry.cloned=nil
        elseif action=="standard" or action=="advanced" then
            if not entry then self:cancel();notify("Register ownership");return end
            local t=action=="standard" and 1 or 2
            if entry.tier>=t then self:cancel();return end
            price=G.prices[action]-(entry.tier==1 and G.prices.standard or 0)
            local q=pos(r.h);if not q then self:cancel();return end
            entry.tier=t;entry.x=q.x;entry.y=q.y;entry.z=q.z
        else self:cancel();return end
        local account=api.account and api.account() or ""
        local confirmation=k..":"..action..":"..price..":"..account..":"..r.id..":"..(remote and "" or r.h)
        if self.confirm~=confirmation or self.clock>(self.confirmUntil or 0) then
            self.confirm=confirmation;self.confirmId=r.id;self.confirmAction=action;self.confirmPrice=price;self.confirmAccount=account;self.confirmUntil=self.clock+15
            notify("PRESS CONFIRM AGAIN TO COMPLETE");return
        end
        self:cancel()
        -- Refuse oversized or malformed candidate before any native debit.
        local ok,blob=pcall(api.B.encode,n)
        if not ok or #blob>api.B.maxBytes or not api.B.decode(blob) then notify("Garage save unavailable");return end
        if not api.purchase(n,price,"Garage") then return end
        if action=="deregister" then
            r.reg=nil;r.regKey=nil;if r.expired then for i,v in ipairs(self.rows) do if v==r then table.remove(self.rows,i);break end end end
            if self.trackKey==k then self.trackKey=nil;self.marker:clear() end
        else
            r.regKey=k;r.reg=n.garage[k]
            if (action=="standard" or action=="advanced") and r.reg.tier>0 then self.trackKey=k;self.marker.next=0 end
        end
        notify(action=="clone" and "Vehicle key cloned" or action=="revokekey" and "Vehicle key revoked" or "Garage record saved")
    end
    function self:useKey(r)
        self:cancel()
        local api=self.api;local p=api and api.get()
        local entry=p and r and r.regKey and p.garage and p.garage[r.regKey]
        if not self.enabled or not entry or entry.cloned~=true or r.expired or not uniqueIdentity(r,r.regKey) or (api.ready and not api.ready()) then notify("Cloned key unavailable");return end
        local d=read(r)
        if not d or not d.distance or d.distance>35 or (d.locked~=1 and d.locked~=2) then notify("Service unavailable; park the verified vehicle within 35 m");return end
        local ok,driver=call("VEHICLE::GET_PED_IN_VEHICLE_SEAT","h,i32->h",r.h,-1)
        if not ok or (valid(driver) and driver~=self.player) then notify("Vehicle occupied");return end
        if d.locked==1 then notify("Vehicle already unlocked");return end
        if call("VEHICLE::SET_VEHICLE_DOORS_LOCKED","h,i32->",r.h,1) then
            local after=read(r)
            if after and after.locked==1 then notify("Cloned key used");return end
        end
        notify("Key use not confirmed by game")
    end
    function self:action(id,action,delta)
        local r=self:row(id)
        if action=="usekey" then self:useKey(r);return end
        if action=="register" or action=="standard" or action=="advanced" or action=="track" or action=="deregister" or action=="clone" or action=="revokekey" then self:registryAction(r,action);return end
        self:cancel()
        if not r or not self.enabled or r.expired then notify("Vehicle unavailable");return end
        if action=="plate" then r.metadataAt=0 end
        local d=read(r)
        if not self:available(r,action) then notify("Service unavailable; park the verified vehicle within 35 m");return end
        local h=r.h
        local ok,driver=call("VEHICLE::GET_PED_IN_VEHICLE_SEAT","h,i32->h",h,-1)
        if not ok or (valid(driver) and driver~=self.player) then notify("Vehicle occupied by another driver");return end
        -- Only edit the player-confirmed last/current car or a continuously
        -- observed driven instance, never arbitrary nearby traffic.
        if not live(h,r.model) then notify("Vehicle identity changed");return end
        local success=false
        if action=="repair" then
            if call("VEHICLE::SET_VEHICLE_FIXED","h->",h) then
                call("VEHICLE::SET_VEHICLE_ENGINE_HEALTH","h,f32->",h,1.0)
                call("VEHICLE::SET_VEHICLE_BODY_HEALTH","h,f32->",h,1.0)
                call("VEHICLE::SET_VEHICLE_PETROL_TANK_HEALTH","h,f32->",h,1.0)
                local after=read(r);success=after and after.engine and after.body and after.tank and after.engine>=.99 and after.body>=.99 and after.tank>=.99
            end
        elseif action=="wash" then
            if call("VEHICLE::SET_VEHICLE_DIRT_LEVEL","h,f32->",h,0.0) then local a=read(r);success=a and a.dirt and a.dirt<=.01 end
        elseif action=="tyres" then
            local target=not d.tyres
            if call("VEHICLE::SET_VEHICLE_TYRES_CAN_BURST","h,b->",h,target) then local a=read(r);success=a and a.tyres==target end
        elseif action=="lock" then
            local target=d.locked==1 and 2 or 1
            if call("VEHICLE::SET_VEHICLE_DOORS_LOCKED","h,i32->",h,target) then local a=read(r);success=a and a.locked==target end
        elseif action=="engine" then
            local target=not d.engineRunning
            if call("VEHICLE::SET_VEHICLE_ENGINE_ON","h,b,b,b->",h,target,true,false) then local a=read(r);success=a and a.engineRunning==target end
        elseif action=="plate" then
            if r.plateOriginal and d.plate~=r.plateApplied then
                if d.plate==r.plateOriginal then r.plateApplied=nil;r.plateOriginal=nil
                else notify("Plate changed externally; original not overwritten");r.plateApplied=nil;r.plateOriginal=nil;return end
            end
            local restoring=r.plateOriginal~=nil
            local target=restoring and r.plateOriginal or string.format("FK%06d",r.id%1000000)
            if not restoring and target==d.plate then target="FK000000" end
            if not restoring then r.plateOriginal=d.plate;r.plateApplied=target end
            local b=buffer.create(9);buffer.writestring(b,0,target)
            local a,accepted=call("VISE::_SET_VEHICLE_PLATE_TEXT","h,buf->b",h,b)
            r.metadataAt=0;local after=read(r)
            success=a and accepted==true and after and after.plate==target
            if restoring and success then r.plateOriginal=nil;r.plateApplied=nil
            elseif not restoring and after and after.plate==d.plate then r.plateOriginal=nil;r.plateApplied=nil end
        elseif action=="tune" then
            r.rank=math.max(0,math.min(5,r.rank+(delta or 1)))
            notify("Vehicle tuning tier "..r.rank.." / 5 — power request when driving")
            return
        end
        if success then notify("Garage service confirmed");log("Garage: confirmed "..action.." on "..r.model)
        else notify("Garage service not confirmed") end
    end
    return self
end
return G

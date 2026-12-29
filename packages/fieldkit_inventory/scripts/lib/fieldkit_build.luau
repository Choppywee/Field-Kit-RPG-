-- Character construction ledger. Only objects returned by our own request are edited.
local Settings=require("@/fieldkit_settings")
local Map=require("@/fieldkit_fracture_map")
local S=require("@/fieldkit_stations")
local M={}
M.models={"prop_barrier_work05","prop_barrier_work06a","prop_fnclink_03e","prop_fncwood_16e","prop_conc_blocks01a","prop_container_01a","prop_box_wood02a_pu"}
local labels={"Work barrier A","Work barrier B","Chain-link fence","Wood fence","Concrete blocks","Shipping container","Wood crate"}
local categories={"Defensive","Defensive","Fences","Fences","Defensive","Shelters","Storage"}
function M.new(host,call,notice)
    local r={cfg={buildRadius=10,buildRange=40,buildMax=64,buildAlpha=140,buildStream=120,buildFine=20,buildTurn=90},placed={},zones={},index=0,d=6,z=0,yaw=0,clock=0}
    local function match(o)
        if not o or not o.h or not host.native.handle_valid(o.h) then return false end
        local a,b=call("ENTITY::DOES_ENTITY_EXIST","h->b",o.h)
        if not a or not b then return false end
        local ok,m=call("ENTITY::GET_ENTITY_MODEL","h->u64",o.h)
        return ok and type(m)=="string" and m:upper()==o.model:upper()
    end
    local function remove(o)
        if match(o) then
            local buf=buffer.create(16);buffer.writestring(buf,0,o.h)
            return call("OBJECT::DELETE_OBJECT","buf->",buf)
        end
        return true
    end
    S.attach(r,call,notice,match,remove);r.host=host
    r.favs={};r.history={};r.redo={};r.row=1;r.grid=0;r.limit=64
    function r:bind(char)
        self.catalog=nil;self.names={};self.lastDiscovery=nil;self.discoverAt=nil;self.favs={};self.history={};self.seq=0;self.bases=false;self.bi=1;self.ba=1;self:reset();self.model=nil;self.label=nil;self.manage=false;self.confirm=nil;self.redo={};self.key=nil;self.grid=0;self:loadPlans()
        if not char or char==0 or not host.storage then return end
        local k=string.format("bases109_%08X",char)
        local ok,v=pcall(host.storage.get,k)
        if not ok then return end
        if v~=nil then
            if type(v)~="table" or v.version~=1 or type(v.props)~="table" or type(v.zones)~="table" then notice("Base record unreadable");return end
            local seen={}
            for _,list in ipairs({v.props,v.zones}) do
                for _,o in ipairs(list) do
                    if type(o)~="table" then return end
                    for _,a in ipairs({"x","y","z"}) do if type(o[a])~="number" or not (math.abs(o[a])<100000) then return end end
                    if list==v.props and (type(o.model)~="string" or type(o.yaw)~="number" or type(o.uid)~="number" or seen[o.uid] or o.h) then return end
                    if list==v.zones then o.uid=nil;o.id=tostring(o.x).."/"..tostring(o.y) end
                    if type(o.name)~="string" then o.name=nil end
                    if not table.find(S.roles,o.role) then o.role="Prop" end
                    if o.uid then seen[o.uid]=true end
                end
            end
            if type(v.favs)=="table" then self.favs=table.clone(v.favs) end
            if type(v.history)=="table" then self.history=table.clone(v.history) end
            self.row=math.clamp(math.floor(tonumber(v.row) or 1),1,#M.models+2)
            self.placed={};self.zones={};for _,o in ipairs(v.props) do table.insert(self.placed,table.clone(o)) end;for _,v0 in ipairs(v.zones) do table.insert(self.zones,table.clone(v0)) end;self.seq=math.max(0,tonumber(v.seq) or 0);for id in pairs(seen) do self.seq=math.max(self.seq,id) end;self.grid=v.grid==1 and 1 or v.grid==.25 and .25 or 0
        end
        self.key=k;self:loadPlans()
    end
    function r:save()
        if not self.key then notice("Session only / storage unavailable");return end
        local v={version=1,row=self.row,favs=table.clone(self.favs),history=table.clone(self.history),props={},zones={},seq=self.seq or 0,grid=self.grid}
        for _,o in ipairs(self.placed) do table.insert(v.props,{model=o.model,x=o.x,y=o.y,z=o.z,yaw=o.yaw,uid=o.uid,name=o.name,role=o.role,open=o.open,locked=o.locked}) end
        for _,o in ipairs(self.zones) do table.insert(v.zones,{x=o.x,y=o.y,z=o.z,name=o.name,primary=o.primary,marker=o.marker}) end
        local ok,result=pcall(function()
            local old=host.storage.get(self.key)
            if old and host.storage.set(self.key.."_backup",old)==false then return false end
            return host.storage.set(self.key,v)
        end)
        if not ok or result~=true then notice("Base save failed");return false end;return true
    end
    function r:inside(p)
        for _,v in ipairs(self.zones) do
            if (p.x-v.x)^2+(p.y-v.y)^2<=self.cfg.buildRadius^2 and math.abs(p.z-v.z)<=4 then return true end
        end
        return false
    end
    function r:close()
        if self.layout then
            for _,o in ipairs(self.ghosts or {}) do remove(o) end
            self.layout=nil;self.ghosts=nil;self.label=nil;self.model=nil
        end
        self.moving=nil;remove(self.preview);self.preview=nil;self.active=false;self.ray=nil
        if self.job then self.job.cancel=true end
    end
    function r:reset()
        self:close()
        if self.guards then self.guards:clear() end
        for _,v in ipairs(self.zones) do if v.pin then v.pin:clear() end end
        for _,o in ipairs(self.placed) do remove(o) end
        self.placed={};self.zones={}
    end
    local known={}
    local zero=string.rep("\0",16)
    local function modelId(h)
        return type(h)=="string" and #h==18 and h:match("^0[xX]%x+$") and h:upper()~="0X0000000000000000"
    end
    local function supported(hash)
        if not modelId(hash) then return false end
        if known[hash] then return true end
        local ok,v=call("STREAMING::IS_MODEL_VALID","u64->b",hash)
        if not ok or v~=true then return false end
        local a,b=call("STREAMING::_IS_THIS_MODEL_AN_OBJECT","u64->b",hash)
        if a and b==true then known[hash]=true;return true end
        return false
    end
    local function alive(h)
        if type(h)~="string" or #h~=16 or h==zero or not host.native.handle_valid(h) then return false end
        local a,b=call("ENTITY::DOES_ENTITY_EXIST","h->b",h)
        return a and b==true
    end
    local function objectModel(h)
        if not alive(h) then return nil end
        local a,b=call("ENTITY::IS_ENTITY_AN_OBJECT","h->b",h)
        if not a or b~=true then return nil end
        local ok,m=call("ENTITY::GET_ENTITY_MODEL","h->u64",h)
        if ok and modelId(m) then known[m]=true;return m end
    end
    local function trace(s)
        if host.log then pcall(host.log,"FieldKit: Building "..s) end
    end
    -- Menu entry is data-only. Never enumerate the live pool just to draw it.
    local function seed(self)
        if self.catalog then return end
        self.catalog={};self.names={}
    end
    local function starter(i)
        if not host.mm3_64 or not M.models[i] then return nil end
        local ok,h=pcall(host.mm3_64,M.models[i])
        return ok and modelId(h) and h or nil
    end
    local function offer(self,h,title)
        if not modelId(h) then return false end
        for _,m in pairs(self.catalog) do if m==h then return false end end
        for i=1,#M.models do
            if not self.catalog[i] then
                self.catalog[i]=h;self.names[i]=title.."  /  "..h:sub(-6);return true
            end
        end
        -- Reuse a local discovery slot when the list is full; verified starter
        -- choices and placed base data remain untouched.
        for i=1,#M.models do
            if self.names[i] and self.names[i]:find("Local prop",1,true)==1 then
                self.catalog[i]=h;self.names[i]=title.."  /  "..h:sub(-6);return true
            end
        end
        return false
    end
    function r:discover()
        seed(self)
        if self.clock<(self.discoverAt or 0) then return end
        self.discoverAt=self.clock+.75
        trace("rescan requested")
        for i=1,#M.models do
            if not self.catalog[i] then
                local h=starter(i)
                if supported(h) then self.catalog[i]=h;self.names[i]=labels[i] end
            end
        end
        for _,o in ipairs(self.placed) do
            if supported(o.model) then offer(self,o.model,"Saved prop") end
        end
        if not alive(self.ped) then trace("rescan skipped: player unavailable");return end
        local ok,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",self.ped,true)
        local function finite(v)return type(v)=="number" and v==v and math.abs(v)<100000 end
        if not ok or not finite(x) or not finite(y) or not finite(z) then return end
        local resolve=host.native.resolve
        if not resolve then trace("nearest-object helper unavailable");return end
        local available,native=pcall(resolve,"VISE::_POOL_FIND_NEAREST")
        if not available or not native then trace("nearest-object helper unavailable");return end
        -- One guarded nearest-object request per deliberate rescan. Avoid full
        -- pool snapshots on menu entry or when cycling the cached selections.
        trace("nearest-object query")
        local a,h=call("VISE::_POOL_FIND_NEAREST","i32,f32,f32,f32,f32,h->h",2,x,y,z,100,self.lastDiscovery or zero)
        trace("nearest-object query returned")
        local m=a and objectModel(h)
        if m then self.lastDiscovery=h;offer(self,m,"Local prop");notice("Local prop scan complete")
        else self.lastDiscovery=nil;notice("No live prop found; use Free build / copy") end
        trace("rescan complete")
    end
    function r:pick(hash,label)
        if not supported(hash) then return false end
        remove(self.preview);self.preview=nil
        if self.job then self.job.cancel=true end
        self.moving=nil;self.model=hash;self.label=label;self.failed=false
        return true
    end
    function r:cycle()
        seed(self)
        for i=1,#M.models do
            self.index=self.index%#M.models+1
            local name=M.models[self.index]
            if self:pick(self.catalog[self.index] or starter(self.index),self.names[self.index] or name) then return end
        end
        notice("Aim at a standalone wall or prop and press J to copy")
    end
    local function anchor(o,h)
        return call("ENTITY::FREEZE_ENTITY_POSITION","h,b->",h,true) and call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET","h,v3,b,b,b,f32->",h,o.x,o.y,o.z+(o.open and 5 or 0),false,false,false,0.0) and call("ENTITY::SET_ENTITY_HEADING","h,f32->",h,o.yaw) and call("ENTITY::SET_ENTITY_COLLISION","h,b,b,b->",h,true,false,false)
    end
    require("@/fieldkit_layouts").attach(r,call,notice,remove,match,supported,anchor,S.roles)
    r:loadPlans()
    function r:ordered()
        local list={}
        for i=1,#M.models do table.insert(list,i) end
        local function rank(i)return (self.favs[M.models[i]] and 0 or 100)+(table.find(self.history,i) or 10+i) end
        table.sort(list,function(a,b)return rank(a)<rank(b) end)
        return list
    end
    function r:menu(X,close)
        if self.cfg.building==false then return end
        if X.localTabBind("next") or X.localTabBind("prev") then self.bases=not self.bases;self.library=false;self.manage=false;return end
        if self.bases then
            self.bi=((self.bi or 1)-1+(X.bind("down") and 1 or X.bind("up") and -1 or 0))%math.max(1,#self.zones)+1
            self.ba=((self.ba or 1)-1+(X.bind("right") and 1 or X.bind("left") and -1 or 0))%3+1
            local v=self.zones[self.bi]
            if v and X.bind("confirm") then
                if self.ba==1 then X.gear.edit={text="",i=1,letter="A",done=function(name)v.name=name~="" and name or nil;self:save();return true end}
                elseif self.ba==2 then for _,zone in ipairs(self.zones) do zone.primary=zone==v end;self:save()
                else v.marker=not v.marker;self:save() end
            end
            return
        end
        if X.bind("remove") then self.library=not self.library;self.manage=false;self.pendingDelete=nil;return end
        if self.library then self:plansInput(X,close);return end
        if X.bind("context") then self.manage=not self.manage;self.confirm=nil;self.item=nil;self.info=nil;self.action=1;return end
        if self.manage then self:station(X,close);return end
        if X.bind("left") or X.bind("right") then self.roleIndex=(self.roleIndex-1+(X.bind("left") and -1 or 1))%#S.roles+1 end
        seed(self)
        if X.bind("buildScan") then self:discover() end
        local n=#M.models+2
        local order=self:ordered()
        if X.bind("buildFavorite") then
            local id=order[self.row]
            if id then
                local name=M.models[id];self.favs[name]=not self.favs[name];self.row=table.find(self:ordered(),id);self:save()
            end
            return
        end
        if X.bind("search") then
            X.gear.edit={text="",letter="A",i=1,done=function(q)
                for i,id in ipairs(order) do
                    if ((self.names and self.names[id]) or categories[id].." "..labels[id]):upper():find(q:upper(),1,true) then self.row=i;return true end
                end
                notice("No match");return false
            end}
            return
        end
        if X.bind("up") then self.row=(self.row-2)%n+1 elseif X.bind("down") then self.row=self.row%n+1
        elseif X.bind("confirm") then
            local name=M.models[order[self.row]]
            if name then
                local id=order[self.row];self.index=id
                if not self:pick(self.catalog[id] or starter(id),self.names[id] or name) then
                    self:close();self.model=nil;self.label=nil;notice("Aim at a prop and press J / X to sample")
                end
            end
            if self.row==n then self.grid=self.grid==0 and .25 or self.grid==.25 and 1 or 0;self:save();return end
            close();self.active=true;self.failed=false
        end
    end
    function r:draw(rect,txt,c,X)
        rect(48,82,1504,742,c.background,8)
        txt(90,116,"FIELDKIT / BUILDING",26,c.accent,true)
        if self.cfg.building==false then txt(90,220,"Disabled / F6 > General > Building",21,c.muted,true);return end
        txt(92,755,"Q / E   •   LT / RT     My Bases / construction",17,c.accent,true)
        if self.bases then
            local v=self.zones[self.bi or 1]
            txt(90,170,"MY BASES   /   "..#self.zones.."     Up / Down select    Left / Right action",21,c.accent,true)
            if not v then txt(90,265,"Mark a shelter during placement with M / LS",17,c.text,true);return end
            local n=0
            for _,o in ipairs(self.placed) do if (o.x-v.x)^2+(o.y-v.y)^2<=self.cfg.buildRadius^2 and math.abs(o.z-v.z)<=4 then n=n+1 end end
            txt(90,250,(v.name or "Shelter "..self.bi)..(v.primary and "   PRIMARY" or ""),24,c.text,true)
            txt(90,310,string.format("%.1f   %.1f   %.1f     /     %d pieces     /     Marker %s",v.x,v.y,v.z,n,v.marker and "on" or "off"),18,c.text,true)
            txt(90,390,({"Rename","Make primary","Toggle map marker"})[self.ba].."    /    Enter or A",20,c.accent,true)
            return
        end
        if self.library then self:drawPlans(txt,c);return end
        if self.manage then
            txt(90,235,"NEAREST OBJECT    /    "..(self.info or "Scanning"),21,c.accent,true)
            txt(90,313,self.item or "",19,c.text,true)
            txt(90,415,"Left / Right action     Up / Down item     Enter / A confirm     RMB / Y return",17,c.muted,true)
            return
        end
        txt(90,172,"Left / Right role    "..S.roles[self.roleIndex].."      •      RMB / Y manage nearest    •    Delete / X blueprints",18,c.accent,true)
        local order=self:ordered()
        for i=1,#M.models+2 do
            local id=order[i]
            local y=182+i*51
            rect(84,y,680,46,i==self.row and c.selected or c.card,4)
            txt(104,y+11,id and ((self.favs[M.models[id]] and "★  " or "")..((self.names or {})[id] or (self.catalog and not self.catalog[id] and labels[id].." / validate on select") or categories[id].."   /   "..labels[id])..(table.find(self.history,id) and "   • recent" or "")) or (i==#M.models+1 and "Free build / copy a world prop" or "Grid   /   "..self.grid.." m"),17,c.text,true)
        end
        txt(820,235,"MY BASES    /    "..#self.zones.." shelters   •   "..#self.placed.." props",21,c.accent,true)
        for i,s in ipairs({X.bindName("buildScan").." scan    •    "..X.bindName("buildFavorite").." favorite",X.bindName("confirm").."   Start placement",X.bindName("buildN").." cycle     "..X.bindName("buildJ").." sample",X.bindName("buildLEFT").." / "..X.bindName("buildRIGHT").." rotate",X.bindName("buildI").." / "..X.bindName("buildK").." height",X.bindName("buildM").." shelter    "..X.bindName("buildF4").." exit",X.bindName("buildBACKSPACE").." undo     "..X.bindName("buildR").." redo",X.bindName("buildV").." move     "..X.bindName("buildD").." copy",X.bindName("buildO").." guard type    "..X.bindName("buildL").." post",X.bindName("settings").."   Keyboard and controller bindings"}) do txt(820,267+i*39,s,17,c.text,true) end
    end
    function r:tick(dt,ped,allowed,key)
        self.ped=ped;self.clock=self.clock+dt
        if self.clock>=(self.markAt or 0) then
            self.markAt=self.clock+2
            for _,v in ipairs(self.zones) do
                if v.marker or v.pin then
                    v.pin=v.pin or Map.new(host,call)
                    v.pin:tick(self.clock,v.marker and self.cfg.building,v)
                end
            end
        end
        if not allowed and self.active then self:close() end
        local j=self.job
        if j then
            local a,state,h=call("VISE::_CREATE_RESULT","u32->i32,h",j.id)
            if a and state==2 or not a or state==0 or state==3 or self.clock>j.untilTime then
                call("VISE::_CREATE_RELEASE","u32->b",j.id);self.job=nil
                local o={h=h,model=j.model}
                if a and state==2 and type(h)=="string" and match(o) then
                    if j.cancel then remove(o)
                    elseif j.restore then
                        if table.find(self.placed,j.restore) and anchor(j.restore,h) then j.restore.h=h else remove(o) end
                    elseif not self.active then remove(o)
                    elseif call("ENTITY::SET_ENTITY_COLLISION","h,b,b,b->",h,false,false,false) and call("ENTITY::FREEZE_ENTITY_POSITION","h,b->",h,true) then call("ENTITY::SET_ENTITY_ALPHA","h,i32,b->",h,self.cfg.buildAlpha,false);if j.layout then table.insert(self.ghosts,o) else self.preview=o end
                    else remove(o);self.failed=true end
                elseif not j.cancel and not j.restore then self.failed=true;notice("Object unavailable. Press N or copy with J") end
            end
        end
        if j and j.layout and not self.job and self.failed then self:close();return end
        if not allowed then return end
        if key("F4") then
            if self.active then self:close();return end
            self.active=true;self.failed=false
            if not self.model then self:cycle() end
        end
        if not self.active then
            if not self.job and #self.placed>0 and self.clock>=(self.nextScan or 0) then
                self.nextScan=self.clock+.5
                local ok,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",ped,true)
                if not ok or not z then return end
                for _,v in ipairs(self.placed) do
                    local d=(v.x-x)^2+(v.y-y)^2+(v.z-z)^2
                    if v.h and not match(v) then v.h=nil end
                    if v.h and v.open and self.cfg.buildAuto and d>16 and self.clock>=(v.closeAt or 0) then
                        if call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET","h,v3,b,b,b,f32->",v.h,v.x,v.y,v.z,false,false,false,0.0) then v.open=false;v.locked=self.cfg.buildLock;self:save() end
                    end
                    if v.h and d>(self.cfg.buildStream+30)^2 and remove(v) then v.h=nil end
                    if not v.h and d<self.cfg.buildStream^2 and self.clock>=(v.retry or 0) then
                        v.retry=self.clock+20
                        if supported(v.model) then
                            local good,id=call("VISE::_CREATE_OBJECT_TRACKED","u64,v3,b->u32",v.model,v.x,v.y,v.z,false)
                            if good and type(id)=="number" and id>0 then self.job={id=id,model=v.model,restore=v,untilTime=self.clock+10};break end
                        end
                    end
                end
            end
            return
        end
        if key("G") then self.grid=self.grid==0 and .25 or self.grid==.25 and 1 or 0;self:save();notice("Grid "..self.grid.." m") end
        if not self.layout and key("R") and not self.moving and #self.redo>0 then table.insert(self.placed,table.remove(self.redo));self:save();notice("Restored / stream on exit");return end
        local last=self.placed[#self.placed]
        if not self.layout and last and not last.open and (key("V") or key("D")) and self:pick(last.model,"Last prop") then self.roleIndex=table.find(S.roles,last.role) or 1;self.moving=key("V") and last or nil;self.yaw=last.yaw;return end
        if not self.layout and key("BACKSPACE") and not self.moving and last then if self:full(last) then notice("Check storage first");return end;if remove(last) then self.moving=nil;last.h=nil;table.insert(self.redo,table.remove(self.placed));self:save() end;return end
        if not self.layout and key("N") then self:cycle() end
        if key("M") then
            local ok,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",ped,true)
            if ok and z then
                for i,v in ipairs(self.zones) do
                    if (x-v.x)^2+(y-v.y)^2<=self.cfg.buildRadius^2 and math.abs(z-v.z)<=4 then if self.guards then self.guards:clear(v) end;if v.pin then v.pin:clear() end;table.remove(self.zones,i);self:save();notice("Shelter removed");return end
                end
                if #self.zones<12 then table.insert(self.zones,{x=x,y=y,z=z,id=tostring(x).."/"..tostring(y)});self:save();notice(self.cfg.buildRadius.." m shelter marked. Enable Outbreak safe zones") end
            end
        end
        local a,x,y,z=call("CAMERA::GET_GAMEPLAY_CAM_COORD","->v3")
        local b,p,_,yaw=call("CAMERA::GET_GAMEPLAY_CAM_ROT","i32->v3",2)
        if not a or not b or not z or not yaw then return end
        local dx,dy,dz=-math.sin(yaw)*math.cos(p),math.cos(yaw)*math.cos(p),math.sin(p)
        if not self.layout and key("J") and not self.ray then
            local ok,id=call("SHAPETEST::START_SHAPE_TEST_CAPSULE","v3,v3,f32,i32,h,i32->i32",x,y,z,x+dx*30,y+dy*30,z+dz*30,.08,511,ped,7)
            if ok and id and id>0 then self.ray=id;self.deadline=self.clock+1 end
        end
        if self.ray then
            local hit,ent=buffer.create(4),buffer.create(16)
            local ok,state=call("SHAPETEST::GET_SHAPE_TEST_RESULT","i32,buf,buf,buf,buf,b->u32",self.ray,hit,buffer.create(16),buffer.create(16),ent,false)
            if not ok or state~=1 or self.clock>self.deadline then
                self.ray=nil
                local h=buffer.readstring(ent,0,16)
                if ok and state==2 and buffer.readi32(hit,0)~=0 and host.native.handle_valid(h) then
                    local m=objectModel(h)
                    if m and self:pick(m,"Copied prop") then return end
                end
                notice("Aim at a separate object, not building geometry")
            end
        end
        local function held(k) if self.controls then return self.controls.bindHeld(Settings.build[k]) end;return host.input.is_down(k) end
        local function axis(k,l) return (held(k) and 1 or 0)-(held(l) and 1 or 0) end
        local step=math.min(dt,.05)*(held("SHIFT") and self.cfg.buildFine/100 or 1)
        self.yaw=(self.yaw+axis("RIGHT","LEFT")*self.cfg.buildTurn*step)%360
        self.d=math.clamp(self.d+axis("UP","DOWN")*6*step,2,self.cfg.buildRange*(1+(self.artifactReach or 0)))
        self.z=math.clamp(self.z+axis("I","K")*4*step,-25,25)
        x=x+dx*self.d;y=y+dy*self.d;z=z+dz*self.d+self.z
        if self.grid>0 then local g=self.grid;x=math.round(x/g)*g;y=math.round(y/g)*g;z=math.round(z/g)*g end
        if self.layout then self:layoutTick(key,x,y,z);return end
        if not self.preview and self.model and not self.job and not self.failed and (#self.placed<self.cfg.buildMax or self.moving) then
            local ok,id=call("VISE::_CREATE_OBJECT_TRACKED","u64,v3,b->u32",self.model,x,y,z,false)
            if ok and type(id)=="number" and id>0 then self.job={id=id,model=self.model,untilTime=self.clock+10}
            else self.failed=true;notice("Spawn refused. Press N or J") end
        end
        local o=self.preview
        if not o then return end
        if not match(o) then self.preview=nil;self.failed=true;return end
        if not call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET","h,v3,b,b,b,f32->",o.h,x,y,z,false,false,false,0.0) then return end
        if not call("ENTITY::SET_ENTITY_HEADING","h,f32->",o.h,self.yaw) then return end
        local can=true
        if not self.cfg.buildClip then
            local good,px,py,pz=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",ped,true)
            can=good and pz~=nil and (x-px)^2+(y-py)^2+(z-pz)^2>1
            for _,v in ipairs(self.placed) do
                if v~=self.moving and (x-v.x)^2+(y-v.y)^2+(z-v.z)^2<.01 then can=false;break end
            end
        end
        if o.valid~=can then
            call("GRAPHICS::_SET_HIGHLIGHT_FOR_ENTITY","h,b,v3->",o.h,true,can and .1 or 1,can and 1 or .1,.15)
            o.valid=can
        end
        if can and key("ENTER") and call("ENTITY::SET_ENTITY_COLLISION","h,b,b,b->",o.h,true,false,false) then
            call("GRAPHICS::_SET_HIGHLIGHT_FOR_ENTITY","h,b,v3->",o.h,false,0,0,0)
            call("ENTITY::SET_ENTITY_ALPHA","h,i32,b->",o.h,255,false)
            if self.moving then
                if not remove(self.moving) then self:close();return end
                o.uid=self.moving.uid;o.name=self.moving.name;o.role=self.moving.role;o.locked=self.moving.locked;o.brew=self.moving.brew;table.remove(self.placed,table.find(self.placed,self.moving));self.moving=nil
            else self.seq=(self.seq or 0)+1;o.uid=self.seq;o.role=S.roles[self.roleIndex] end
            o.x=x;o.y=y;o.z=z;o.yaw=self.yaw
            local idx=table.find(M.models,self.label)
            if idx then
                local j=table.find(self.history,idx);if j then table.remove(self.history,j) end
                table.insert(self.history,1,idx);if #self.history>3 then table.remove(self.history) end
                self.row=table.find(self:ordered(),idx)
            end
            self.redo={};table.insert(self.placed,o);self.preview=nil;self:save();notice("Placed / "..#self.placed.." of "..self.cfg.buildMax)
        end
    end
    function r:guide(X,rect,txt,palette)
					rect(360,642,880,130,palette.black,7)
                    txt(800,651,"WASD / Left stick walk     Mouse / Right stick look     "..X.bindName("buildD").." duplicate",14,palette.text,true,1)
					txt(800,681,"GUARDS   /   "..X.RecruitCatalog[X.guards.tier].label.."   /   "..#X.guards.posts.." posted     O role    L post here    U undo",15,palette.accent,true,1)
					txt(800,712,"BUILD    /    "..(X.builder.label or "Aim at a prop").."    /    "..math.floor(X.builder.yaw).." deg    /    "..#X.builder.zones.." shelters",17,palette.accent,true,1)
					txt(800,743,X.bindName("buildENTER").." place     "..X.bindName("buildN").." next     "..X.bindName("buildJ").." copy     "..X.bindName("buildG").." grid     "..X.bindName("buildF4").." exit",14,palette.text,true,1)
					rect(797,447,6,6,palette.accent,3)
    end
    return r
end
return M

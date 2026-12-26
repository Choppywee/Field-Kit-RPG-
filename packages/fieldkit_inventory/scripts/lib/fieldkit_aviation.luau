-- Original local free-roam aviation simulation. Never changes actual wanted
-- level or mission vehicles. Only positively identified airframes are managed.
local A={}
local function finite(n)return type(n)=="number" and n==n and math.abs(n)<1000000 end
local function dist(a,b)return (a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2 end
local specs={
    commercial={models={"jet","shamal","mammatus","dodo"},pilot="0x4BEC7AD8E68C98D3",plane=true,speed=62}, -- vise-validate: model-hash
    fighter={models={"lazer"},pilot="s_m_x_aa_coastguardtacticallight_00",plane=true,speed=100},
    helicopter={models={"buzzard","polmav","cargobob","valkyrie","maverick"},pilot="s_m_x_aa_coastguardtacticallight_00",plane=false,speed=32},
}
function A.new(host,call,log,Store,Spawn,RecruitCatalog)
    local self={clock=0,vehicles={},peds={},units={},pending={},rolled={},scanAt=-99,pedAt=-99,nextScan=0,nextPlan=0,nextRoll=0,serial=0,cooldown={},counts={}}
    local function valid(h)return type(h)=="string" and #h==16 and host.native.handle_valid(h) end
    local function flag(n,s,want,...)local a,b=call(n,s,...);return a and b==want end
    local function pos(h)
        if not valid(h) then return end
        local a,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
        if a and finite(x) and finite(y) and finite(z) then return {x=x,y=y,z=z} end
    end
    local function model(h)local a,m=call("ENTITY::GET_ENTITY_MODEL","h->u64",h);return a and Store.hash(m) or nil end
    local function resolve(n)
        local m=Store.hash(n);if m then return m end
        if type(host.mm3_64)=="function" then local a,v=pcall(host.mm3_64,n);if a then return Store.hash(v) end end
    end
    local function playerVehicle(v)
        if not valid(v) then return true end
        local a,h=call("PED::GET_VEHICLE_PED_IS_USING","h,b->h",self.player,false)
        local b,l=call("PLAYER::GET_PLAYERS_LAST_VEHICLE","->h")
        return not a or not b or h==v or l==v
    end
    local function driver(v)local a,h=call("VEHICLE::GET_DRIVER_OF_VEHICLE","h->h",v);return a and valid(h) and h or nil end
    local function release(h,m,vehicle)
        if not valid(h) or model(h)~=m or (vehicle and playerVehicle(h)) then return end
        if flag("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",true,h) then
            local b=buffer.create(16);buffer.writestring(b,0,h)
            call(vehicle and "ENTITY::SET_VEHICLE_AS_NO_LONGER_NEEDED" or "ENTITY::SET_PED_AS_NO_LONGER_NEEDED","buf->",b)
        end
    end
    local function claim(h,m)
        if not valid(h) or model(h)~=m then return false end
        if flag("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",true,h) then return true end
        if not flag("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",false,h) then return false end
        return call("ENTITY::SET_ENTITY_AS_MISSION_ENTITY","h,b,b->",h,true,false)
    end
    local function releaseUnit(u)
        if u.v and valid(u.v) and not playerVehicle(u.v) and model(u.v)==u.model and u.frozen then call("ENTITY::FREEZE_ENTITY_POSITION","h,b->",u.v,false) end
        if u.h then release(u.h,u.pilot,false) end
        if u.v then release(u.v,u.model,true) end
    end
    function self:cancelSpawn()
        local j=self.job
        if not j then return end
        if j.hash then call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED","u64->",j.hash) end
        releaseUnit(j);self.job=nil;self.nextPlan=self.clock+3
    end
    function self:reset()
        self:cancelSpawn()
        for _,u in pairs(self.units) do releaseUnit(u) end
        self.units={};self.pending={};self.rolled={};self.vehicles={};self.peds={};self.counts={};self.cooldown={}
        self.scanAt=-99;self.pedAt=-99;self.nextScan=0;self.nextPlan=0;self.nextRoll=0;self.player=nil
    end
    function self:receiveVehicles(p,list)if p==self.player then self.vehicles=list;self.scanAt=self.clock end end
    function self:receivePeds(p,list)if p==self.player then self.peds=list;self.pedAt=self.clock end end
    function self:isManaged(h)
        if self.job and self.job.h==h then return true end
        local j=self.job
        if j and j.which=="ped" and j.stage=="arrive" and not j.before[h] and model(h)==j.hash then local q=pos(h);if q and dist(q,j.point)<5^2 then return true end end
        for _,u in pairs(self.units) do if u.h==h then return true end end
        return false
    end
    local function count(kind)local n=0;for _,u in pairs(self.units) do if u.kind==kind and not u.crashing then n=n+1 end end;return n end
    local function safePoint(pp,forVehicle)
        for i=1,9 do
            local angle=(self.serial*2.399963+i*.698132);local radius=forVehicle and 20+(i%3)*4 or 7+(i%3)*3
            local x,y=pp.x+math.cos(angle)*radius,pp.y+math.sin(angle)*radius
            local a,z=call("PATH::GET_APPROX_HEIGHT_FOR_POINT","f32,f32->f32",x,y)
            if a and finite(z) and math.abs(z-pp.z)<5 then
                local p={x=x,y=y,z=z};local clear=true
                if forVehicle then
                    for _,h in ipairs(self.vehicles) do local q=pos(h);if q and dist(p,q)<16^2 then clear=false;break end end
                    if clear then for _,h in ipairs(self.peds) do local q=pos(h);if q and dist(p,q)<12^2 then clear=false;break end end end
                else
                    if not flag("PATH::IS_POINT_ON_ROAD","v3->b",true,x,y,z) then clear=false end
                    if clear then for _,h in ipairs(self.peds) do local q=pos(h);if q and dist(p,q)<3^2 then clear=false;break end end end
                    if clear then for _,h in ipairs(self.vehicles) do local q=pos(h);if q and dist(p,q)<6^2 then clear=false;break end end end
                end
                if clear then if forVehicle then p.z=p.z+8 end;return p end
            end
        end
    end
    local function load(j,h,which,point)
        if not h or not point or not call("STREAMING::REQUEST_MODEL","u64->",h) then return false end
        j.hash=h;j.which=which;j.point=point;j.stage="load";j.deadline=self.clock+10;j.before={}
        for _,v in ipairs(which=="vehicle" and self.vehicles or self.peds) do j.before[v]=true end
        return true
    end
    local function fail(j,why)
        self.cooldown[j.kind]=self.clock+40;log("Aviation: "..j.kind.." "..why);self:cancelSpawn()
    end
    local function advance(pp)
        local j=self.job;if not j then return end
        if self.clock>=j.deadline or dist(j.point,pp)>65^2 then
            if j.stage=="load" and j.which=="ped" and j.v and dist(j.point,pp)<=65^2 then
                call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED","u64->",j.hash);j.hash=nil;j.stage="crew";j.deadline=self.clock+20;j.nextCrew=self.clock
                log("Aviation: "..j.kind.." pilot streaming timeout; trying alternate");return
            end
            fail(j,"creation timed out ("..j.stage..")");return
        end
        if j.stage=="crew" then
            if self.clock<(j.nextCrew or 0) then return end
            j.nextCrew=self.clock+1
            local candidates={specs[j.kind].pilot}
            local tiers=j.kind=="commercial" and {1} or {3,2,1}
            for _,tier in ipairs(tiers) do for _,n in ipairs(RecruitCatalog[tier].models) do candidates[#candidates+1]=n end end
            local p,reason=Spawn.find(call,pp,self.peds,self.vehicles,pos,self.serial+math.floor(self.clock))
            if not p then
                if self.clock>=(j.crewLog or 0) then j.crewLog=self.clock+5;log("Aviation: "..j.kind.." crew waiting — "..reason) end
                return
            end
            for _,n in ipairs(candidates) do
                local h=resolve(n)
                if h and not j.crewTried[h] then
                    j.crewTried[h]=true
                    if flag("STREAMING::IS_MODEL_VALID","u64->b",true,h) and flag("STREAMING::IS_MODEL_A_PED","u64->b",true,h) and load(j,h,"ped",p) then
                        log("Aviation: "..j.kind.." crew streaming "..h);return
                    end
                end
            end
            fail(j,"no verified crew model")
        elseif j.stage=="load" then
            local age=j.which=="vehicle" and self.scanAt or self.pedAt
            if self.clock-age>2 or not flag("STREAMING::HAS_MODEL_LOADED","u64->b",true,j.hash) then return end
            for _,h in ipairs(j.which=="vehicle" and self.vehicles or self.peds) do j.before[h]=true end
            local p=j.point
            local ok,v=call(j.which=="vehicle" and "VISE::_CREATE_VEHICLE" or "VISE::_CREATE_PED","u64,v3,f32->i32",j.hash,p.x,p.y,p.z,0.0)
            if ok and v==1 then j.stage="arrive";j.deadline=self.clock+15;j.scan=age else fail(j,"create refused") end
        elseif j.stage=="arrive" then
            local age=j.which=="vehicle" and self.scanAt or self.pedAt
            if age<=j.scan then return end
            local found
            for _,h in ipairs(j.which=="vehicle" and self.vehicles or self.peds) do
                if not j.before[h] and valid(h) and model(h)==j.hash then
                    local q=pos(h)
                    if q and dist(q,j.point)<(j.which=="vehicle" and 10^2 or 5^2) then
                        if found then fail(j,"ambiguous new actor");return end
                        found=h
                    end
                end
            end
            if not found then return end
            if j.which=="vehicle" then
                if playerVehicle(found) or driver(found) or not flag("ENTITY::IS_ENTITY_A_VEHICLE","h->b",true,found) or not claim(found,j.hash) then fail(j,"airframe claim refused");return end
                j.v=found;j.model=j.hash
                -- Freeze only the freshly matched empty aircraft while its
                -- pilot streams; avoids an unattended drop or runway collision.
                j.frozen=call("ENTITY::FREEZE_ENTITY_POSITION","h,b->",found,true)
                if not j.frozen then fail(j,"airframe stabilization refused");return end
                call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED","u64->",j.hash);j.hash=nil
                j.stage="crew";j.deadline=self.clock+30;j.crewTried={};j.nextCrew=0
                log("Aviation: "..j.kind.." airframe confirmed; selecting crew")
            
            else
                if not flag("ENTITY::IS_ENTITY_A_PED","h->b",true,found) or not flag("PED::IS_PED_HUMAN","h->b",true,found) or not flag("PED::IS_PED_A_PLAYER","h->b",false,found) or not flag("ENTITY::IS_ENTITY_DEAD","h->b",false,found) or not claim(found,j.hash) or playerVehicle(j.v) or driver(j.v) then fail(j,"pilot claim refused");return end
                j.h=found;j.pilot=j.hash;call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED","u64->",j.hash);j.hash=nil
                call("PED::SET_PED_INTO_VEHICLE","h,h,i32->",found,j.v,-1);j.stage="seat";j.deadline=self.clock+4
            end
        elseif j.stage=="seat" and driver(j.v)==j.h then
            if playerVehicle(j.v) or model(j.v)~=j.model then fail(j,"airframe changed");return end
            local q=pos(j.v);if not q then fail(j,"airframe lost");return end
            local angle=self.serial*2.399963
            local vx,vy=math.cos(angle),math.sin(angle)
            local height=j.kind=="fighter" and 95 or j.kind=="commercial" and 75 or 45
            if not call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET","h,v3,b,b,b,f32->",j.v,pp.x+vx*28,pp.y+vy*28,pp.z+height,false,false,false,0.0) then fail(j,"airborne placement refused");return end
            call("VEHICLE::SET_VEHICLE_ENGINE_ON","h,b,b,b->",j.v,true,true,false)
            if not specs[j.kind].plane then call("VEHICLE::SET_HELI_BLADES_FULL_SPEED","h->",j.v) end
            call("ENTITY::SET_ENTITY_HEADING","h,f32->",j.v,math.deg(math.atan2(-vx,vy)))
            call("ENTITY::FREEZE_ENTITY_POSITION","h,b->",j.v,false);j.frozen=false
            call("ENTITY::SET_ENTITY_VELOCITY","h,v3->",j.v,vx*specs[j.kind].speed,vy*specs[j.kind].speed,0)
            j.dx=vx;j.dy=vy;j.height=height;j.next=self.clock+.5;j.expiry=self.clock+14
            self.units[j.v]=j;self.job=nil;self.nextPlan=self.clock+math.max(2,18/math.max(1,self.flightRate or 1));log("Aviation: confirmed "..j.kind.." flight")
        end
    end
    local function plan(pp,s,block)
        if block or self.job or self.clock<self.nextPlan or self.clock-self.scanAt>2 or self.clock-self.pedAt>2 then return end
        local mult=s.airTrafficEnabled and s.airTrafficRate or 0;self.flightRate=mult
        local kind
        if s.worldSecurity and count("helicopter")<1 and self.clock>=(self.cooldown.helicopter or 0) then kind="helicopter"
        elseif s.worldSecurity and count("fighter")<1 and self.clock>=(self.cooldown.fighter or 0) then kind="fighter"
        elseif mult>0 and count("commercial")<math.min(mult,10) and self.clock>=(self.cooldown.commercial or 0) then kind="commercial" end
        if not kind then self.nextPlan=self.clock+1;return end
        self.serial=self.serial+1
        self.nextPlan=self.clock+math.max(2,18/math.max(1,mult))
        local spec=specs[kind];local models={}
        for _,n in ipairs(spec.models) do local m=resolve(n)
            if m and flag("STREAMING::IS_MODEL_VALID","u64->b",true,m) and flag("STREAMING::IS_MODEL_A_VEHICLE","u64->b",true,m)
                and flag(spec.plane and "VEHICLE::IS_THIS_MODEL_A_PLANE" or "VEHICLE::IS_THIS_MODEL_A_HELI","u64->b",true,m) then models[#models+1]=m end
        end
        if #models==0 then self.cooldown[kind]=self.clock+40;log("Aviation: no verified "..kind.." model");return end
        local p=safePoint(pp,true);if not p then self.cooldown[kind]=self.clock+4;return end
        local j={kind=kind}
        if load(j,models[(self.serial-1)%#models+1],"vehicle",p) then self.job=j else self.cooldown[kind]=self.clock+20 end
    end
    local function crashEligible(v,expected)
        if not valid(v) or playerVehicle(v) or not flag("ENTITY::IS_ENTITY_A_VEHICLE","h->b",true,v) or not flag("ENTITY::IS_ENTITY_DEAD","h->b",false,v) then return false end
        local m=model(v)
        if not m or (expected and expected~=m) or not flag("VEHICLE::IS_THIS_MODEL_A_PLANE","u64->b",true,m) then return false end
        local u=self.units[v]
        if not u and not flag("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",false,v) then return false end
        if u and u.crashing then return false end
        local a,z=call("ENTITY::GET_ENTITY_HEIGHT_ABOVE_GROUND","h->f32",v)
        return a and finite(z) and z>15,m
    end
    function self:tick(dt,player,allowed,gameplay,s,block)
        self.clock=self.clock+dt
        if self.player~=player then self:reset();self.player=player end
        if not allowed or not (s.worldSecurity or s.airTrafficEnabled or s.airCrashes) then if self.job or next(self.units) or next(self.pending) then self:reset();self.player=player end;return end
        if not s.airCrashes then self.pending={};self.rolled={} end
        if not gameplay then return end
        local pp=pos(player)
        if not pp then return end
        local a,id=call("INTERIOR::GET_INTERIOR_FROM_ENTITY","h->i32",player)
        if not a or not flag("INTERIOR::IS_VALID_INTERIOR","i32->b",false,id) then self:cancelSpawn();return end
        if self.clock>=self.nextScan then self.nextScan=self.clock+.7;pcall(host.events.emit,"fieldkit.response.scan");pcall(host.events.emit,"fieldkit.progress.scan") end
        for v,u in pairs(self.units) do
            local q=pos(v)
            local enabled=u.kind=="commercial" and s.airTrafficEnabled or u.kind~="commercial" and s.worldSecurity
            if not enabled or not q or model(v)~=u.model or playerVehicle(v) or not valid(u.h) or driver(v)~=u.h or self.clock>=u.expiry or dist(q,pp)>950^2 then
                releaseUnit(u);self.units[v]=nil
            elseif not u.crashing and self.clock>=u.next then
                u.next=self.clock+.6
                local speed=specs[u.kind].speed
                local dz=math.max(-6,math.min(6,(pp.z+u.height-q.z)*.12))
                call("ENTITY::SET_ENTITY_VELOCITY","h,v3->",v,u.dx*speed,u.dy*speed,dz)
            end
        end
        -- Five-second independent roll among verified airborne planes, followed
        -- by a five-second cancellable delay. Roll at most once per live model.
        for v,r in pairs(self.pending) do
            local ok=crashEligible(v,r.model)
            if not ok then self.pending[v]=nil
            elseif self.clock>=r.due then
                local u=self.units[v];if u then u.crashing=true end
                call("VEHICLE::SET_VEHICLE_ENGINE_HEALTH","h,f32->",v,0.0)
                call("VEHICLE::SET_VEHICLE_ENGINE_ON","h,b,b,b->",v,false,true,false)
                local a,x,y,z=call("ENTITY::GET_ENTITY_VELOCITY","h,i32->v3",v,-1)
                if a and finite(x) and finite(y) and finite(z) then call("ENTITY::SET_ENTITY_VELOCITY","h,v3->",v,x,y,math.min(z,-12)) end
                self.pending[v]=nil;log("Aviation: aircraft failure initiated")
            end
        end
        if s.airCrashes and self.clock>=self.nextRoll then
            self.nextRoll=self.clock+5
            for v,r in pairs(self.rolled) do if not valid(v) or model(v)~=r then self.rolled[v]=nil end end
            local seen={}
            for _,v in ipairs(self.vehicles) do seen[v]=true end
            for v in pairs(self.units) do seen[v]=true end
            for v in pairs(seen) do
                if not self.rolled[v] and not self.pending[v] then
                    local ok,m=crashEligible(v)
                    if ok then self.rolled[v]=m;if math.random(1,100)<=s.airCrashChance then self.pending[v]={model=m,due=self.clock+5};log("Aviation: delayed random failure scheduled") end end
                end
            end
        end
        if self.job then
            if (self.job.kind=="commercial" and not s.airTrafficEnabled) or (self.job.kind~="commercial" and not s.worldSecurity) then self:cancelSpawn() else advance(pp) end
        else plan(pp,s,block) end
        self.counts={commercial=count("commercial"),fighter=count("fighter"),helicopter=count("helicopter")}
    end
    return self
end
return A

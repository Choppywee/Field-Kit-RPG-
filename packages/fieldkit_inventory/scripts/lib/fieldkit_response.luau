-- FieldKit Outbreak emergency response. Uses only public VISE creation services
-- and scoped game tasks. No global spawn replacement or game memory writes.
local M={}
local ZERO=string.rep(string.char(0),16)
local ZHASH="0x0000000000000000"
local function finite(x) return type(x)=="number" and x==x and math.abs(x)<1000000 end
local function dist(a,b) return (a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2 end
local function norm(s)
    if type(s)~="string" or not s:match("^0[xX]%x+$") or #s>18 then return nil end
    local v=s:sub(3):upper()
    return "0x"..string.rep("0",16-#v)..v
end
local spec={
    ambulance={car="ambulance",ped="s_m_x_aa_emt_00",cap=2},
    police={car="riot",ped="s_m_x_lc_policeambient_00",cap=2},
    fire={car="firetruk2",ped="s_m_x_lc_firefighteruniform_00",cap=1},
    military={car="patriot3",ped="s_m_x_aa_coastguardtacticallight_00",cap=1},
    guard={ped="s_m_x_aa_coastguardtacticalheavy_00",cap=2},
}
function M.new(host,call,log)
    local r={units={},managed={},peds={},vehicles={},counts={},cooldown={},clock=0,scanAt=0,nextPlan=0,vehicleAt=-99,pedAt=-99,hashes={},checkpoint=nil}
    local function valid(h) return type(h)=="string" and #h==16 and h~=ZERO and host.native.handle_valid(h) end
    local function flag(n,h,...) local ok,b=call(n,"h->b",h,...); return ok and b==true end
    local function pos(h)
        if not valid(h) then return nil end
        local ok,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
        if ok and finite(x) and finite(y) and finite(z) then return {x=x,y=y,z=z} end
    end
    local function hash(name)
        if r.hashes[name] then return r.hashes[name] end
        if type(host.mm3_64)~="function" then return nil end
        local ok,v=pcall(host.mm3_64,name)
        if ok then r.hashes[name]=norm(v); return r.hashes[name] end
    end
    local function model(h)
        local ok,v=call("ENTITY::GET_ENTITY_MODEL","h->u64",h)
        return ok and norm(v) or nil
    end
    local function driver(v)
        local ok,h=call("VEHICLE::GET_DRIVER_OF_VEHICLE","h->h",v)
        return ok and valid(h) and h or nil
    end
    local function activePed(h,allowMission)
        if not valid(h) or h==r.player then return false end
        local ok,isPlayer=call("PED::IS_PED_A_PLAYER","h->b",h)
        local a,dead=call("ENTITY::IS_ENTITY_DEAD","h->b",h)
        local b,mission=call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h)
        local c,group=call("PED::IS_PED_IN_GROUP","h,b->b",h,false)
        return ok and isPlayer==false and a and dead==false and b and (allowMission or mission==false) and c and group==false
    end
    local function playerVehicle()
        local ok,v=call("PED::GET_VEHICLE_PED_IS_USING","h,b->h",r.player,false)
        return ok and valid(v) and v or nil
    end
    local function protected(v)
        if v==playerVehicle() then return true end
        local ok,h=call("PLAYER::GET_PLAYERS_LAST_VEHICLE","->h")
        return ok and valid(h) and h==v
    end
    local function usable(v,owned)
        if not valid(v) or protected(v) or not flag("ENTITY::IS_ENTITY_A_VEHICLE",v) then return false end
        local a,mission=call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",v)
        local b,drive=call("VEHICLE::IS_VEHICLE_DRIVEABLE","h,b,b->b",v,true,true)
        return a and (owned or mission==false) and b and drive==true
    end
    local function capFor(kind,s)
        if s.worldSecurity then
            if kind=="police" or kind=="military" then return 3 end
            if kind=="guard" then return 4 end
        end
        return spec[kind].cap
    end
    local function enabled(kind,s)
        return (kind=="ambulance" and s.outbreakAmbulances~=false)
            or (kind=="police" and (s.outbreakPoliceResponse~=false or s.worldSecurity) and not s.outbreakPolice)
            or (kind=="fire" and s.outbreakFireResponse~=false)
            or ((kind=="military" or kind=="guard") and (s.outbreakCheckpoints~=false or s.worldSecurity) and not s.outbreakMilitary)
    end
    function r:contractVehicle(v,h)
        local u=self.units[v]
        return u~=nil and u.h==h and (u.kind=="ambulance" or u.kind=="military" or u.kind=="fire")
            and usable(v,u.owned) and activePed(h,u.owned) and driver(v)==h
    end
    function r:isManaged(h) return self.managed[h]~=nil end
    function r:kind(v,h)
        if type(host.mm3_64)~="function" then return nil end
        if self.units[v] then return self.units[v].kind end
        local m=model(v)
        if not m then return nil end
        if m==hash("ambulance") or m==hash("ambulance2") then return "ambulance" end
        if m==hash("firetruk2") then return "fire" end
        if m==hash("patriot3") then return "military" end
        if m==hash("riot") then return "police" end
        if h then local ok,cop=call("PED::_IS_PED_A_COP","h->b",h); if ok and cop then return "police" end end
        return nil
    end
    function r:receivePeds(p,list) if p==self.player and #list<=64 then self.peds=list; self.pedAt=self.clock end end
    function r:receiveVehicles(p,list) if p==self.player and #list<=64 then self.vehicles=list; self.vehicleAt=self.clock end end
    local function releaseEntity(h,isVehicle)
        if valid(h) and (not isVehicle or not protected(h)) then
            local b=buffer.create(16); buffer.writestring(b,0,h)
            call(isVehicle and "ENTITY::SET_VEHICLE_AS_NO_LONGER_NEEDED" or "ENTITY::SET_PED_AS_NO_LONGER_NEEDED","buf->",b)
        end
    end
    local function releaseUnit(u)
        local v,h=u.v,u.h
        if v and valid(v) and not protected(v) then
            if u.sirenOwned then call("VEHICLE::SET_VEHICLE_SIREN","h,b->",v,false) end
            if u.rules then call("VEHICLE::_SET_VEHICLE_FOLLOWS_TRAFFIC_RULES","h,b->",v,true) end
            if u.avoid then call("VEHICLE::_DISABLE_VEHICLE_TRAFFIC_AVOIDANCE","h,b->",v,false) end
            if h and activePed(h,u.owned) and driver(v)==h then call("TASK::TASK_VEHICLE_DRIVE_WANDER","h,h,f32,u32,b->",h,v,14.0,786603,false) end
        elseif not v and h and activePed(h,u.owned) then call("TASK::CLEAR_PED_TASKS","h,b->",h,false) end
        if u.owned then
            if h and h~=r.player and (not v or not protected(v)) then releaseEntity(h,false) end
            if v then releaseEntity(v,true) end
        end
        if h then r.managed[h]=nil end
    end
    local function releaseJob(j)
        if not j then return end
        if j.stage=="arrive" then
            -- An accepted create may arrive late: don't resubmit or claim unknown entities.
            r.cooldown[j.kind]=r.clock+60
        end
        if j.hash then call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED","u64->",j.hash) end
        if j.h then r.managed[j.h]=nil;releaseEntity(j.h,false) end
        if j.v then releaseEntity(j.v,true) end
    end
    function r:cancelSpawn()
        releaseJob(self.job);self.job=nil;self.nextPlan=self.clock+4
    end
    function r:reset()
        releaseJob(self.job); self.job=nil
        for _,u in pairs(self.units) do releaseUnit(u) end
        self.units={}; self.managed={}; self.peds={}; self.vehicles={}; self.counts={}; self.checkpoint=nil
        self.vehicleAt=-99; self.pedAt=-99; self.scanAt=0; self.nextPlan=0; self.player=nil; self.fire=nil; self.cursor=1
    end
    local function register(v,h,kind,owned)
        if not activePed(h,owned) or (v and (not usable(v,owned) or driver(v)~=h)) then return false end
        local u={v=v,h=h,kind=kind,owned=owned,next=0,at=r.clock}
        if v then
            local a,s=call("VEHICLE::IS_VEHICLE_SIREN_ON","h->b",v)
            if a and s==false and kind~="military" then u.sirenOwned=call("VEHICLE::SET_VEHICLE_SIREN","h,b->",v,true) end
            u.rules=call("VEHICLE::_SET_VEHICLE_FOLLOWS_TRAFFIC_RULES","h,b->",v,false)
            if kind=="police" then u.avoid=call("VEHICLE::_DISABLE_VEHICLE_TRAFFIC_AVOIDANCE","h,b->",v,true) end
        end
        r.units[v or h]=u; r.managed[h]=u
        log("Outbreak response: "..kind..(owned and " reinforcement confirmed" or " ambient unit assigned"))
        return true
    end
    local function count(kind)
        local n=0; for _,u in pairs(r.units) do if u.kind==kind then n+=1 end end; return n
    end
    local function nearestZombie(p,records)
        local best,bestD=nil,75^2
        for _,rec in pairs(records) do
            if rec.role=="zombie" and rec.inside==false and valid(rec.h) then
                local q=rec.pos; local d=dist(p,q)
                if d<bestD and activePed(rec.h,false) then best=rec; bestD=d end
            end
        end
        return best,bestD
    end
    local function road(p)
        local ok,b=call("PATH::IS_POINT_ON_ROAD","v3->b",p.x,p.y,p.z)
        return ok and b==true
    end
    local function roadPoint(center,min,max,clear,pp)
        for i=1,12 do
            local a=(r.clock*0.7+i*2.399963)%6.283185
            local radius=min+(max-min)*(i%3)/2
            local x,y=center.x+math.cos(a)*radius,center.y+math.sin(a)*radius
            local ok,z=call("PATH::GET_APPROX_HEIGHT_FOR_POINT","f32,f32->f32",x,y)
            if ok and finite(z) and math.abs(z-center.z)<10 then
                local p={x=x,y=y,z=z}
                if road(p) and dist(p,pp)>10^2 then
                    local free=true
                    if clear then
                        for _,v in ipairs(r.vehicles) do local q=pos(v); if q and dist(p,q)<10^2 then free=false; break end end
                        if free then for _,h in ipairs(r.peds) do local q=pos(h); if q and dist(p,q)<5^2 then free=false; break end end end
                    end
                    if free then return p end
                end
            end
        end
    end
    local function drive(u,goal,speed,style)
        local v,h=u.v,u.h
        if not goal or not road(goal) then return call("TASK::TASK_VEHICLE_DRIVE_WANDER","h,h,f32,u32,b->",h,v,speed,style,false) end
        local m=model(v); if not m then return false end
        local ok=call("TASK::TASK_VEHICLE_DRIVE_TO_COORD","h,h,v3,f32,i32,u64,i32,f32,f32->",h,v,goal.x,goal.y,goal.z,speed,0,m,style,3.0,10.0)
        if ok then call("TASK::SET_DRIVE_TASK_CRUISE_SPEED","h,f32->",h,speed) end
        return ok
    end
    local function updateUnit(u,p,records,pp)
        local z,d=nearestZombie(p,records)
        if u.kind=="guard" then
            if z and d<45^2 then call("TASK::TASK_COMBAT_PED","h,h,i32,i32,i32,u32->",u.h,z.h,0,16,6500,0)
            else call("TASK::TASK_GUARD_CURRENT_POSITION","h,f32,f32,b->",u.h,5.0,8.0,true) end
        elseif u.kind=="military" then
            if not u.checkpoint then u.checkpoint=roadPoint(pp,18,28,false,pp) end
            if u.checkpoint then
                r.checkpoint=u.checkpoint
                if dist(p,u.checkpoint)<8^2 then
                    if not u.held then call("VEHICLE::BRING_VEHICLE_TO_HALT","h,f32,i32,b,b->",u.v,3.0,6000,false,false); u.held=true; log("Outbreak response: military checkpoint established") end
                else u.held=false; drive(u,u.checkpoint,24,786603) end
            end
        elseif u.kind=="fire" then
            if r.fire then
                if dist(p,r.fire.pos)<12^2 then
                    call("VEHICLE::BRING_VEHICLE_TO_HALT","h,f32,i32,b,b->",u.v,3.0,2500,false,false)
                    if valid(r.fire.v) and not protected(r.fire.v) and flag("VEHICLE::IS_VEHICLE_ON_FIRE",r.fire.v) then
                        call("FIRE::STOP_ENTITY_FIRE","h,b,b->",r.fire.v,false,false)
                        call("FIRE::STOP_FIRE_IN_RANGE","v3,f32->",r.fire.pos.x,r.fire.pos.y,r.fire.pos.z,2.5)
                    end
                else drive(u,r.fire.pos,35,786603) end
            else drive(u,nil,25,786603) end
        elseif u.kind=="police" then
            if z then
                -- Intercept only infected on road; no target-player or random ramming task.
                local goal=road(z.pos) and z.pos or roadPoint(z.pos,6,15,false,pp)
                drive(u,goal,42,0)
            else drive(u,nil,32,0) end
        else
            -- Fast ambulance circulation toward the active outbreak.
            local goal=z and z.pos or roadPoint(pp,30,55,false,pp)
            drive(u,goal,38,786603)
        end
        u.next=r.clock+(u.kind=="guard" and 2.5 or 3)
    end
    local function canCreate(n)
        if not host.native.resolve then return false end
        local ok,v=pcall(host.native.resolve,n); return ok and v~=nil
    end
    local function load(j,which,point)
        local name=which=="vehicle" and spec[j.kind].car or spec[j.kind].ped
        local k=name and hash(name)
        local native=which=="vehicle" and "VISE::_CREATE_VEHICLE" or "VISE::_CREATE_PED"
        if not k or not canCreate(native) then return false end
        local ok,validModel=call("STREAMING::IS_MODEL_VALID","u64->b",k)
        if not ok or not validModel then return false end
        local sent=call("STREAMING::REQUEST_MODEL","u64->",k); if not sent then return false end
        j.hash=k;j.which=which;j.point=point;j.stage="load";j.deadline=r.clock+7;j.native=native;j.before={}
        for _,h in ipairs(which=="vehicle" and r.vehicles or r.peds) do j.before[h]=true end
        return true
    end
    local function fail(j,reason)
        log("Outbreak response: "..j.kind.." "..reason)
        releaseJob(j);r.job=nil;r.cooldown[j.kind]=r.clock+45;r.nextPlan=r.clock+4
    end
    local function jobTick(pp,s)
        local j=r.job; if not j then return end
        if not enabled(j.kind,s) or (s.outbreakReinforcements==false and not s.worldSecurity) or dist(j.point,pp)>100^2 then fail(j,"cancelled"); return end
        if r.clock>=j.deadline then fail(j,"creation unavailable/timed out"); return end
        if j.stage=="load" then
            local ok,b=call("STREAMING::HAS_MODEL_LOADED","u64->b",j.hash)
            if ok and b then
                -- Refresh the preexisting set at submission. One accepted request, no retries.
                for _,h in ipairs(j.which=="vehicle" and r.vehicles or r.peds) do j.before[h]=true end
                local p=j.point
                local yes,res=call(j.native,"u64,v3,f32->i32",j.hash,p.x,p.y,p.z,math.atan2(pp.y-p.y,pp.x-p.x)-math.pi/2)
                if yes and res==1 then j.stage="arrive";j.deadline=r.clock+12
                else fail(j,"native create refused") end
            end
        elseif j.stage=="arrive" then
            local found=nil;local ambiguous=false
            for _,h in ipairs(j.which=="vehicle" and r.vehicles or r.peds) do
                if not j.before[h] and valid(h) and model(h)==j.hash then
                    local p=pos(h)
                    if p and dist(p,j.point)<7^2 then
                        if found then ambiguous=true;break end; found=h
                    end
                end
            end
            if ambiguous then fail(j,"ambiguous create result");return end
            if not found then return end
            call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED","u64->",j.hash); j.hash=nil
            if j.which=="vehicle" then
                if not usable(found,true) or driver(found) then fail(j,"vehicle unavailable");return end
                j.v=found; local p=pos(found)
                if not p or not load(j,"ped",{x=p.x+3,y=p.y,z=p.z}) then fail(j,"crew creation unavailable") end
            elseif j.kind=="guard" then
                if register(nil,found,"guard",true) then r.job=nil;r.nextPlan=r.clock+3 else fail(j,"guard registration refused") end
            else
                if not j.v or not usable(j.v,true) or driver(j.v) or not activePed(found,true) then fail(j,"crew/seat unavailable");return end
                j.h=found;r.managed[found]=j;call("PED::SET_PED_INTO_VEHICLE","h,h,i32->",found,j.v,-1);j.stage="seat";j.deadline=r.clock+3
            end
        elseif j.stage=="seat" and driver(j.v)==j.h then
            if register(j.v,j.h,j.kind,true) then r.job=nil;r.nextPlan=r.clock+4
            else r.managed[j.h]=nil;fail(j,"crew registration refused") end
        end
    end
    local function plan(pp,s)
        if r.job or r.clock<r.nextPlan or (s.outbreakReinforcements==false and not s.worldSecurity) or r.clock-r.vehicleAt>2 or r.clock-r.pedAt>2 then return end
        r.nextPlan=r.clock+4
        local kinds=s.worldSecurity and {"military","police","guard","fire","ambulance"} or r.fire and {"fire","ambulance","police","military","guard"} or {"ambulance","police","military","guard"}
        -- Prioritize one of each service before recruiting second units.
        for tier=1,(s.worldSecurity and 4 or 2) do for _,kind in ipairs(kinds) do
            local n=count(kind)
            if enabled(kind,s) and n<tier and n<capFor(kind,s) and r.clock>=(r.cooldown[kind] or 0)
                and (kind~="guard" or (r.checkpoint and count("military")>0)) then
                local p
                if kind=="guard" then
                    for _,u in pairs(r.units) do if u.kind=="military" and u.held then p=roadPoint(r.checkpoint,5,12,true,pp);break end end
                else p=roadPoint(pp,18,28,true,pp) end
                if p then
                    local j={kind=kind}
                    if load(j,kind=="guard" and "ped" or "vehicle",p) then r.job=j;return end
                    r.cooldown[kind]=r.clock+30
                end
            end
        end end
    end
    function r:tick(clock,player,pp,settings,records,infected,gameplay,blockPlan)
        self.clock=clock
        if type(host.mm3_64)~="function" then return end
        if self.player~=player then self:reset();self.player=player end
        if not gameplay then return end
        if infected<=0 and not settings.worldSecurity then
            if next(self.units) or self.job then self:reset();self.player=player end
            return
        end
        local any=enabled("ambulance",settings) or enabled("police",settings) or enabled("fire",settings) or enabled("military",settings)
        if not any then self:reset();self.player=player;return end
        if clock>=self.scanAt then
            self.scanAt=clock+0.65
            if host.events and host.events.emit then pcall(host.events.emit,"fieldkit.response.scan") end
        end
        if self.checkpoint and dist(self.checkpoint,pp)>95^2 then
            self.checkpoint=nil
            for k,u in pairs(self.units) do if u.kind=="guard" then releaseUnit(u);self.units[k]=nil end end
        end
        -- Check at most four streamed vehicles per frame (including unoccupied wrecks).
        if #self.vehicles>0 then
            for _=1,math.min(4,#self.vehicles) do
                self.cursor=((self.cursor or 1)-1)%#self.vehicles+1
                local v=self.vehicles[self.cursor];self.cursor+=1
                if valid(v) and not protected(v) then
                    local p=pos(v)
                    if p and dist(p,pp)<85^2 then
                        local ok,mission=call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",v)
                        if ok and (mission==false or self.units[v]) and flag("VEHICLE::IS_VEHICLE_ON_FIRE",v) then self.fire={v=v,pos=p,at=clock} end
                        if not self.units[v] and usable(v,false) and road(p) then
                            local h=driver(v);local kind=h and self:kind(v,h)
                            if kind and enabled(kind,settings) and count(kind)<capFor(kind,settings) and activePed(h,false) then register(v,h,kind,false) end
                        end
                    end
                end
            end
        end
        if self.fire and (clock-self.fire.at>4 or not valid(self.fire.v) or protected(self.fire.v)) then self.fire=nil end
        for k,u in pairs(self.units) do
            local p=pos(u.v or u.h)
            if not enabled(u.kind,settings) or not p or dist(p,pp)>110^2 or not activePed(u.h,u.owned)
                or (u.v and (not usable(u.v,u.owned) or driver(u.v)~=u.h)) then releaseUnit(u);self.units[k]=nil
            elseif clock>=u.next then updateUnit(u,p,records,pp) end
        end
        jobTick(pp,settings);if not blockPlan then plan(pp,settings) end
        self.counts={}
        for _,u in pairs(self.units) do self.counts[u.kind]=(self.counts[u.kind] or 0)+1 end
    end
    return r
end
return M

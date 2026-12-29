-- Original FieldKit outbreak controller. Operates only on streamed ambient
-- humanoids, via the existing read-only progression enumeration bridge.
-- Optional horde reinforcement creation is separate; no raw memory patches or stock mission script injection.
local O={}
local Allies=require("@/fieldkit_outbreak_allies")
local RADIUS=85
local TRAFFIC_MAX=24
local CHASE_DISTANCE=3.2
local CLOSE_RADIUS=45
local MAX_PEDS=64
local function finite(x) return type(x)=="number" and x==x and math.abs(x)<1000000 end
local function dist(a,b) return (a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2 end
local function seed(h)
    local n=17
    for i=1,#h do n=(n*137+string.byte(h,i))%2147483647 end
    return n
end
-- Documented VI 1.0.2.1 pack: rage.tools _IS_BLOODY team tested
-- hash 0xFA2CAD42 with 0.0/1.0 and observed blood. Vary intensity;
-- never inflict health damage to manufacture visual wounds.
local BLOOD_PACK=0xFA2CAD42
local UNARMED=0x5595784F
local bloodIntensity={1.0,1.0,1.0,1.0}
local militaryModels={
    [0x8452592A]=true, -- s_f_x_aa_coastguard_00
    [0x8CA49D85]=true, -- s_m_x_aa_coastguard_00
    [0x8E2B5676]=true, -- s_m_x_aa_coastguardboat_00
    [0xA7BE8A4D]=true, -- s_m_x_aa_coastguardtacticalheavy_00
    [0x84C64B0B]=true, -- s_m_x_aa_coastguardtacticallight_00
    [0x4682FB94]=true, -- s_m_x_aa_elitecoastguard_00
    [0x75AE2DD8]=true, -- s_m_x_aa_elitecoastguardheavy_00
    [0xEA154ED0]=true, -- s_m_x_aa_elitecoastguardlight_00
    [0x8F05BE42]=true, -- s_m_x_aa_navycasual_00
    [0xD9F800AE]=true, -- s_m_x_aa_navycombat_00
    [0xF85A54FC]=true, -- s_m_x_aa_navypilot_00
    [0xEA9FC78A]=true, -- s_m_x_kl_navydressuniform_00
}
-- Appearance and difficulty are independent. The arcade pool adds variety
-- without replacing the original humanoid elite and boss selection.
function O.variant(roll,arcade,elites,arcadeElites)
    if elites~=true then return nil end
    local bucket=math.floor(roll/100)%100
    if arcade then
        if arcadeElites==false then return nil end
        return bucket<2 and "boss" or "elite"
    end
    return bucket<2 and "boss" or bucket<12 and "elite" or nil
end
local speeds={2.1,2.35,2.75,3.0}
local function pursuitSpeed(self,rec) return rec.special=="boss" and 3.0 or self.speed==0 and 2.1 or self.speed==1 and 3.0 or speeds[rec.variant or 1] end
function O.new(host,call,log,responseModule,hordeModule,hordeConfig,corpseModule)
    local response=responseModule.new(host,call,log)
    local corpses=corpseModule and corpseModule.new(host,call,log) or nil
    local hordeSpawn=hordeModule and hordeModule.new(host,call,log,hordeConfig) or nil
    local r={corpses=corpses,response=response,hordeSpawn=hordeSpawn,exposure=0,hunger=100,hydration=100,objectiveKills=0,fires={},risePending={},riseReady={},seenHumans={},risen={},traffic={},trafficCount=0,records={},ordered={},markers={},count=0,nearCount=0,humans=0,clock=0,scanClock=0,age=99,nextScan=0,active=false,player=nil,share=50,defense=35,blood=true,ghost=false,lastLog=0}
    function r:infectionResistance() return math.min(.65,(self.shield or 0)+(self.epicShield or 0)+(self.researchShield or 0)+((self.talentMods or {}).infection or 0)+((self.talentMods or {}).outbreakResist or 0)) end
    local allies=Allies.new(host,call,log)
    r.allies=allies
    r.factions=require("@/fieldkit_factions").new(host,call,log)
    local medicModel
    if type(host.joaat)=="function" then local ok,h=pcall(host.joaat,"s_m_x_aa_emt_00");if ok and type(h)=="number" then medicModel=h%4294967296 end end
    local function flag(name,expected,h,...)
        local sig="h->b"
        local args=table.pack(...)
        if name=="PED::IS_PED_IN_ANY_VEHICLE" then sig="h,b,b,b->b"
        elseif name=="PED::IS_PED_IN_GROUP" then sig="h,b->b" end
        local ok,b=call(name,sig,h,table.unpack(args,1,args.n))
        return ok and b==expected
    end
    local function audioEvent(data)
        if not host.events or not host.events.emit then return false end
        return pcall(host.events.emit,"fieldkit.audio",{data=data})
    end
    function r:stopAudio()
        if self.audioEnabled then audioEvent("stop") end
        self.audioEnabled=false; self.audioKeepAt=0; self.audioNext=0; self.audioDeathNext=0
    end
    local function sound(self,id,pos,pp)
        if not self.audioEnabled or not pos or not pp then return false end
        local dx,dy=pos.x-pp.x,pos.y-pp.y
        local d=math.sqrt(dist(pos,pp))
        if d>=40 then return false end
        local gain=math.clamp(1-d/40,0,1)^1.5*self.audioVolume*0.72
        -- Camera yaw is the same radian bearing used by FieldKit targeting.
        -- Pan at the moment of playback; center if the camera read fails.
        local pan=0
        local ok,_,_,yaw=call("CAMERA::GET_GAMEPLAY_CAM_ROT","i32->v3",2)
        local horizontal=math.sqrt(dx*dx+dy*dy)
        if ok and finite(yaw) and horizontal>0.5 then
            pan=math.clamp((dx*math.cos(yaw)+dy*math.sin(yaw))/horizontal,-1,1)
        end
        -- Preserve the far ear so sounds do not vanish at full stereo pan.
        local l=math.round(gain*(1-math.max(0,pan)*0.78)*100)
        local rr=math.round(gain*(1-math.max(0,-pan)*0.78)*100)
        if l+rr<2 then return false end
        return audioEvent(string.format("%02d%03d%03d",id,l,rr))
    end
    local function voice(self,rec,pp)
        if not self.audioEnabled or not self.voiceEnabled or self.clock<(self.audioNext or 0) or dist(rec.pos,pp)>=40^2 then return end
        if not rec.voiceAt then rec.voiceAt=self.clock+(rec.roll%30)*0.09 end
        if self.clock<rec.voiceAt then return end
        if rec.female==nil then
            local ok,male=call("PED::IS_PED_MALE","h->b",rec.h)
            rec.female=ok and male==false
        end
        rec.voiceSeq=(rec.voiceSeq or 0)+1
        local variant=(rec.roll+rec.voiceSeq)%4
        local id
        if rec.special then id=9 -- deeper edit of the provided growl
        elseif rec.female then id=3+variant
        elseif self.speed==1 or (self.speed==2 and (rec.variant or 1)>=3) then id=0
        else id=1+variant%2 end
        if sound(self,id,rec.pos,pp) then self.audioNext=self.clock+0.9 end
        rec.voiceAt=self.clock+(rec.special and 7 or rec.female and 11 or 8)+(rec.roll%6)
    end
    local function valid(h) return type(h)=="string" and #h==16 and host.native.handle_valid(h) end
    local function ambientIdentity(h,player,allowDead)
        if h==player or not valid(h) or (r.guardHandles and r.guardHandles[h]) or (r.party and r.party:isMember(h)) or (r.aviation and r.aviation:isManaged(h)) then return false end
        -- Failure of any guard fails closed. Include only non-scripted,
        -- on-foot human peds without group membership (including companions).
        return flag("ENTITY::IS_ENTITY_A_PED",true,h) and (flag("PED::IS_PED_HUMAN",true,h) or (hordeSpawn and hordeSpawn:isStreet(h)))
            and flag("PED::IS_PED_A_PLAYER",false,h) and (allowDead or flag("ENTITY::IS_ENTITY_DEAD",false,h))
            and flag("ENTITY::IS_ENTITY_A_MISSION_ENTITY",false,h)
            and flag("PED::IS_PED_IN_GROUP",false,h,false)
    end
    local function ambient(h,player,allowDead)
        return ambientIdentity(h,player,allowDead) and flag("PED::IS_PED_IN_ANY_VEHICLE",false,h,false,false,false)
    end
    local function position(h)
        local ok,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
        if ok and finite(x) and finite(y) and finite(z) then return {x=x,y=y,z=z} end
    end
    local function armed(h)
        local ok,b=call("WEAPON::IS_PED_ARMED","h,i32->b",h,7)
        if not ok or type(b)~="boolean" then return nil end
        return b
    end
    local function indoors(h)
        local ok,id=call("INTERIOR::GET_INTERIOR_FROM_ENTITY","h->i32",h)
        if ok and type(id)=="number" then
            local yes,v=call("INTERIOR::IS_VALID_INTERIOR","i32->b",id)
            if yes and type(v)=="boolean" then return v end
        end
        return nil
    end
    local function currentVehicle(h)
        local ok,v=call("PED::GET_VEHICLE_PED_IS_USING","h,b->h",h,false)
        if ok and valid(v) and flag("ENTITY::IS_ENTITY_A_VEHICLE",true,v) then return v end
    end
    local function driverOf(v)
        local ok,h=call("VEHICLE::GET_DRIVER_OF_VEHICLE","h->h",v)
        if ok and valid(h) then return h end
    end
    local function vehicleEligible(v)
        return valid(v) and flag("ENTITY::IS_ENTITY_A_VEHICLE",true,v)
            and flag("ENTITY::IS_ENTITY_A_MISSION_ENTITY",false,v) and flag("ENTITY::IS_ENTITY_DEAD",false,v)
    end
    local function trafficRelease(self,v,rec)
        if not vehicleEligible(v) then return end
        -- These are explicit game traffic toggles, not global signal changes.
        if rec.rules then call("VEHICLE::_SET_VEHICLE_FOLLOWS_TRAFFIC_RULES","h,b->",v,true) end
        if rec.avoid then call("VEHICLE::_DISABLE_VEHICLE_TRAFFIC_AVOIDANCE","h,b->",v,false) end
        if rec.escape and ambientIdentity(rec.driver,self.player,false) and driverOf(v)==rec.driver
            and currentVehicle(self.player)~=v then
            -- Original route isn't exposed. Reassign normal compliant wander.
            call("TASK::TASK_VEHICLE_DRIVE_WANDER","h,h,f32,u32,b->",rec.driver,v,14.0,786603,false)
        end
    end
    function r:restoreTraffic()
        for v,rec in pairs(self.traffic) do trafficRelease(self,v,rec) end
        self.traffic={}; self.trafficCount=0
    end
    local function escapePoint(pos,pp,roll)
        local dx,dy=pos.x-pp.x,pos.y-pp.y
        local len=math.sqrt(dx*dx+dy*dy)
        if len<1 then local a=roll%628/100; dx,dy=math.cos(a),math.sin(a); len=1 end
        dx/=len; dy/=len
        -- Search verified road points away from the player/outbreak center.
        -- A bounded search keeps per-frame native work manageable.
        for _,offset in ipairs({0,0.45,-0.45,0.9,-0.9}) do
            local co,si=math.cos(offset),math.sin(offset)
            local x=pos.x+(dx*co-dy*si)*105
            local y=pos.y+(dx*si+dy*co)*105
            local ok,z=call("PATH::GET_APPROX_HEIGHT_FOR_POINT","f32,f32->f32",x,y)
            if ok and finite(z) and math.abs(z-pos.z)<30 then
                local yes,road=call("PATH::IS_POINT_ON_ROAD","v3->b",x,y,z)
                if yes and road then return {x=x,y=y,z=z} end
            end
        end
    end
    local function trafficEnroll(self,b,h,pos)
        if self.trafficLaws~=false or not flag("PED::IS_PED_IN_ANY_VEHICLE",true,h,false,false,false) then return end
        local ok,cop=call("PED::_IS_PED_A_COP","h->b",h)
        local okModel,model=call("ENTITY::GET_ENTITY_MODEL","h->u32",h)
        if not ok or cop~=false or not okModel or militaryModels[model] then return end
        local v=currentVehicle(h)
        if not v or b.vehicles[v] or v==b.playerVehicle or not vehicleEligible(v) or driverOf(v)~=h or response:kind(v,h) then return end
        local rec=self.traffic[v]
        if rec and rec.driver~=h then trafficRelease(self,v,rec); self.traffic[v]=nil; self.trafficCount=math.max(0,self.trafficCount-1); rec=nil end
        if not rec then
            if self.trafficCount>=TRAFFIC_MAX then return end
            -- Only a road vehicle observed on its wheels; excludes watercraft and aircraft in flight.
            local yes,road=call("PATH::IS_POINT_ON_ROAD","v3->b",pos.x,pos.y,pos.z)
            if not yes or not road or not flag("VEHICLE::IS_VEHICLE_ON_ALL_WHEELS",true,v) then return end
            rec={driver=h,nextRoute=0,roll=seed(h)}
            rec.rules=call("VEHICLE::_SET_VEHICLE_FOLLOWS_TRAFFIC_RULES","h,b->",v,false)
            rec.avoid=call("VEHICLE::_DISABLE_VEHICLE_TRAFFIC_AVOIDANCE","h,b->",v,true)
            self.traffic[v]=rec; self.trafficCount+=1
        end
        b.vehicles[v]=true
        if self.clock>=rec.nextRoute then
            rec.nextRoute=self.clock+math.max(2,5-self.trafficChaos)
            local goal=escapePoint(pos,b.pos,rec.roll)
            local speed=25+(rec.roll%12)+self.trafficChaos*8
            -- The native signatures are documented; style 0 is an experimental
            -- unrestricted compatibility setting, backed by the two traffic flags.
            local sent=false
            if goal then
                local yes,vehicleModel=call("ENTITY::GET_ENTITY_MODEL","h->u64",v)
                if yes and (type(vehicleModel)=="string" or type(vehicleModel)=="number") then
                    sent=call("TASK::TASK_VEHICLE_DRIVE_TO_COORD","h,h,v3,f32,i32,u64,i32,f32,f32->",h,v,goal.x,goal.y,goal.z,speed,0,vehicleModel,0,5.0,10.0)
                end
            end
            if not sent then sent=call("TASK::TASK_VEHICLE_DRIVE_WANDER","h,h,f32,u32,b->",h,v,speed,0,false) end
            if sent then
                rec.escape=true; call("TASK::SET_DRIVE_TASK_CRUISE_SPEED","h,f32->",h,speed)
            end
        end
        if self.trafficChaos>=2 and self.clock>=(rec.pulseAt or 0) then
            rec.pulseAt=self.clock+3.5
            local moving,s=call("ENTITY::GET_ENTITY_SPEED","h->f32",v)
            if rec.escape and moving and finite(s) and s<3 and flag("VEHICLE::IS_VEHICLE_ON_ALL_WHEELS",true,v)
                and flag("VEHICLE::IS_VEHICLE_DRIVEABLE",true,v,true,true) then
                -- Restart an unobstructed or stalled managed vehicle with a bounded momentum pulse.
                call("VEHICLE::SET_VEHICLE_FORWARD_SPEED","h,f32,b->",v,8.0+self.trafficChaos*3,false)
            end
        end
    end
    local function health(h)
        local ok,hp=call("ENTITY::GET_ENTITY_HEALTH","h->i32",h)
        local yes,max=call("ENTITY::GET_ENTITY_MAX_HEALTH","h,b->i32",h,false)
        if ok and yes and type(hp)=="number" and type(max)=="number" and hp>0 and max>=hp and max<=100000 then return hp,max end
    end
    local function setHP(h,hp)
        return call("ENTITY::SET_ENTITY_HEALTH","h,i32,u64,u64,b,b->",h,hp,"0x0000000000000000","0x0000000000000000",false,false)
    end
    local function held(h)
        local b=buffer.create(4)
        local ok,yes=call("WEAPON::GET_CURRENT_PED_WEAPON","h,buf,i32,b->b",h,b,0,false)
        if ok and yes then return buffer.readu32(b,0) end
    end
    local function selectionDisabled(h)
        local ok,b=call("WEAPON::_IS_WEAPON_SELECTION_DISABLED_FOR_PED","h->b",h)
        if ok and type(b)=="boolean" then return b end
    end
    local function draw(h,hash)
        return call("WEAPON::SET_CURRENT_PED_WEAPON","h,u32,b,i32,b,b,i32->",h,hash,true,0,false,false,4)
    end
    local function clearTask(rec)
        if not rec.task or not valid(rec.h) then return end
        -- Don't erase arbitrary tasks that a different script or the game
        -- has taken over. Only release an observed matching task.
        local ok,active
        if rec.task=="fight" and valid(rec.target) then
            ok,active=call("PED::IS_PED_IN_COMBAT","h,h->b",rec.h,rec.target)
        elseif rec.task=="chase" then
            -- Finite pursuit tasks are reissued only while we own the marked actor.
            -- Clear on explicit transition/cleanup, not on every scan.
            ok,active=true,true
        elseif rec.task=="flee" then
            ok,active=call("PED::IS_PED_FLEEING","h->b",rec.h)
        end
        if ok and active==true then call("TASK::CLEAR_PED_TASKS","h,b->",rec.h,false) end
        rec.task=nil; rec.target=nil
    end
    local function release(rec,player)
        allies:release(rec)
        if not ambientIdentity(rec.h,player,true) or not flag("ENTITY::IS_ENTITY_DEAD",false,rec.h) then return end
        clearTask(rec)
        if rec.desired then call("TASK::_CLEAR_PED_DESIRED_MOVE_BLEND_RATIO","h->",rec.h); rec.desired=false end
        if rec.minMove then call("PED::_CLEAR_PED_MIN_MOVE_BLEND_RATIO","h->",rec.h); rec.minMove=false end
        if rec.blocked then
            local yes,now=call("PED::_GET_BLOCKING_OF_NON_TEMPORARY_EVENTS","h->b",rec.h)
            if yes and now==true then call("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS","h,b->",rec.h,false) end
            rec.blocked=false
        end
        if rec.combatMove~=nil then
            local yes,current=call("PED::GET_PED_COMBAT_MOVEMENT","h->i32",rec.h)
            if yes and current==2 then call("PED::SET_PED_COMBAT_MOVEMENT","h,i32->",rec.h,rec.combatMove) end
            rec.combatMove=nil
        end
        if rec.combatRange~=nil then
            local yes,current=call("PED::GET_PED_COMBAT_RANGE","h->i32",rec.h)
            if yes and current==0 then call("PED::SET_PED_COMBAT_RANGE","h,i32->",rec.h,rec.combatRange) end
            rec.combatRange=nil
        end
        if rec.rateSet then call("PED::_CLEAR_PED_MOVE_RATE_OVERRIDE","h->",rec.h); rec.rateSet=false end
        if rec.speedSet then
            call("PED::_CLEAR_PED_MAX_MOVE_BLEND_RATIO","h->",rec.h)
            rec.speedSet=false
        end
        if rec.highlight then
            call("GRAPHICS::_SET_HIGHLIGHT_FOR_ENTITY","h,b,v3->",rec.h,false,0.0,0.0,0.0); rec.highlight=false
        end
        if rec.healthCap then
            local hp,max=health(rec.h)
            if max==rec.healthCap and hp then
                call("ENTITY::SET_ENTITY_MAX_HEALTH","h,i32->",rec.h,rec.originalMax)
                setHP(rec.h,math.max(1,math.min(rec.originalMax,math.round(hp*rec.originalMax/max))))
            end
            rec.healthCap=nil
        end
        if rec.weaponLocked and selectionDisabled(rec.h)==true then call("WEAPON::_ENABLE_WEAPON_SELECTION_FOR_PED","h,b->",rec.h,true) end
        rec.weaponLocked=false
        if rec.originalWeapon and held(rec.h)==UNARMED then draw(rec.h,rec.originalWeapon) end
        if rec.bloodApplied and rec.packHash then
            -- Remove only our requested damage pack, not generic blood,
            -- actual wounds or cosmetic packs belonging to other mods.
            call("PED::_CLEAR_PED_SPECIFIC_DAMAGE_PACK","h,u32,b->",rec.h,rec.packHash,false)
            rec.bloodApplied=false
        end
        if rec.bloodOverride then call("PED::_SET_OVERRIDE_PED_DAMAGE_PACKS","h,b->",rec.h,false); rec.bloodOverride=false end
    end
    local function worldReset(self)
        if self.wantedCap~=nil then
            local ok,cap=call("PLAYER::GET_MAX_WANTED_LEVEL","->i32")
            if ok and cap==0 then call("PLAYER::SET_MAX_WANTED_LEVEL","i32->",self.wantedCap) end
            self.wantedCap=nil
        end
        if self.weatherOwned then
            call("MISC::CLEAR_OVERRIDE_WEATHER","->")
            call("MISC::CLEAR_WEATHER_TYPE_PERSIST","->")
            self.weatherOwned=false
        end
        self.weatherApplied=nil; self.wantedTried=false
    end
    local function world(self,settings)
        if settings.outbreakNoWanted and not self.wantedTried then
            self.wantedTried=true
            local ok,cap=call("PLAYER::GET_MAX_WANTED_LEVEL","->i32")
            if ok and type(cap)=="number" and cap>=0 and cap<=10 and call("PLAYER::SET_MAX_WANTED_LEVEL","i32->",0) then self.wantedCap=cap end
        end
        if self.wantedCap~=nil then call("PLAYER::CLEAR_PLAYER_WANTED_LEVEL","h->",self.player) end
        -- Radiation uses the same weather ownership guard and temporarily
        -- takes priority over the optional Outbreak weather override.
        if (settings.radiation and settings.radDust and settings.backpack) or self.radiationWeather then
            if self.weatherOwned then
                local ok=call("MISC::CLEAR_OVERRIDE_WEATHER","->")
                local persist=call("MISC::CLEAR_WEATHER_TYPE_PERSIST","->")
                if ok and persist then self.weatherOwned=false end
            end
            self.weatherApplied=nil
            return
        end
        if settings.outbreakWeather~=0 and not self.weatherApplied then
            self.weatherApplied=true
            local ok,overridden=call("MISC::_IS_WEATHER_TYPE_OVERRIDDEN","->b")
            if ok and overridden==false then
                local hash=host.joaat(({"foggy","thunderstorm","overcast"})[settings.outbreakWeather])
                self.weatherOwned=call("MISC::SET_WEATHER_TYPE","u32,b,b,b,f32,b,b->",hash,false,true,true,4.0,false,false)
            else log("Outbreak weather skipped: existing or unavailable weather override") end
        end
    end
    function r:clearHunt()
        if hordeSpawn then
            hordeSpawn.huntRequest=nil
            if hordeSpawn.job and hordeSpawn.job.hunt then hordeSpawn:cancelSpawn() end
            for h,v in pairs(hordeSpawn.spawned) do
                if v.hunt then
                    local rec=self.records[h]
                    if rec then release(rec,self.player);rec.hunt=nil;rec.special=nil;rec.role="human";rec.canConvert=false;rec.lootDone=true;rec.healthTried=nil;rec.speedTried=nil;rec.aiTried=nil end
                    hordeSpawn.spawned[h]=nil
                end
            end
        end
    end
    function r:releaseCorpses() if corpses then corpses:clear() end end
    function r:reset(reason)
        self.factions:clear()
        allies:reset(self.records)
        self:releaseCorpses()
        self:stopAudio()
        response:reset()
        -- Retain confirmed arcade identity through cleanup of its live effects.
        if self.active or next(self.records) then
            for _,rec in pairs(self.records) do release(rec,self.player) end
            if reason then log("Outbreak paused: "..reason) end
        end
        for h in pairs(self.fires) do
            if ambient(h,self.player) and flag("FIRE::IS_ENTITY_ON_FIRE",true,h) then call("FIRE::STOP_ENTITY_FIRE","h,b,b->",h,false,false) end
        end
        if hordeSpawn then hordeSpawn:reset() end
        self.fires={}; self.risePending={}; self.riseReady={}; self.seenHumans={}; self.risen={}
        self:restoreTraffic()
        worldReset(self)
        self.records={}; self.ordered={}; self.markers={}; self.inbox=nil; self.batch=nil;self.contractProtected=nil
        self.count=0; self.nearCount=0; self.humans=0; self.eliteCount=0;self.arcadeEliteCount=0; self.active=false; self.player=nil; self.age=99
        self.nextScan=0; self.scanClock=0; self.taskIndex=1; self.markClock=0; self.prevHP=nil; self.playerInside=nil; self.audioSheltered=false; self.signature=nil; self.worldClock=0; self.robberyAt=nil; self.robberyNoticeUntil=nil; self.started=false; self.horde=false; self.hordeAt=nil; self.noiseUntil=nil; self.nightActive=false; self.noiseClock=0
    end
    function r:treat(amount) self.exposure=math.max(0,self.exposure-amount) end
    function r:feed(kind,amount)
        if kind=="food" then self.hunger=math.min(100,self.hunger+amount)
        elseif kind=="drink" then self.hydration=math.min(100,self.hydration+amount) end
    end
    function r:isInfected(h)
        return self.active and self.records[h]~=nil and self.records[h].role=="zombie"
    end
    function r:partyAlly(h)
        return (h==allies.partner or (self.party and self.party:isMember(h))) and valid(h) and flag("ENTITY::IS_ENTITY_DEAD",false,h) or false
    end
    function r:canDeployAlly(h)
        if h==self.contractProtected or self:isInfected(h) or self.risePending[h] or self.riseReady[h] or self.risen[h]
            or response:isManaged(h) or (hordeSpawn and hordeSpawn:isSpawned(h)) then return false end
        local rec=self.records[h]
        local pending=self.batch and self.batch.found and self.batch.found[h]
        if pending and (pending.role=="zombie" or pending.cop or pending.military) then return false end
        if rec and (rec.role~="human" or rec.cop or rec.military) then return false end
        local ok,m=call("ENTITY::GET_ENTITY_MODEL","h->u32",h)
        return ok and not militaryModels[m]
    end
    -- Radiation uses the same fail-closed ambient/companion checks even when
    -- Outbreak is disabled. Active Outbreak must have classified a human.
    function r:radiationCandidate(h,player)
        if h==self.contractProtected or h==allies.partner or not ambient(h,player)
            or response:isManaged(h) or self.risePending[h] or self.riseReady[h] or self.risen[h]
            or (hordeSpawn and (hordeSpawn:isSpawned(h) or hordeSpawn:isPending(h))) then return nil end
        local rec=self.records[h]
        local pending=self.batch and self.batch.found and self.batch.found[h]
        if (self.active and (not rec or rec.role~="human")) or (rec and rec.role=="zombie")
            or (pending and pending.role=="zombie") then return nil end
        local ok,partner=call("PLAYER::_GET_PARTNER_PED","->h")
        if ok and h==partner then return nil end
        if indoors(h)~=false then return nil end
        local pos=position(h)
        if not pos or (self.shelter and self.shelter(pos)) then return nil end
        return pos
    end
    function r:contractActor(h)
        return self.active and ambient(h,self.player) and not response:isManaged(h)
            and not (hordeSpawn and hordeSpawn:isSpawned(h))
            and not self.risePending[h] and not self.riseReady[h] and not self.risen[h]
    end
    function r:canRecruit(h)
        if not self:canDeployAlly(h) or (self.records[h] and self.factions:hostile(self.records[h])) then return false end
        return not self.active or (self.records[h] and self.records[h].role=="human") or false
    end
    function r:detachAlly(h)
        if not self:canDeployAlly(h) then return false end
        local rec=self.records[h]
        if rec then release(rec,self.player);self.records[h]=nil end
        if self.batch and self.batch.found and self.batch.found[h] then
            self.batch.found[h]=nil
            for i=#self.batch.order,1,-1 do if self.batch.order[i].h==h then table.remove(self.batch.order,i) end end
        end
        for i=#self.ordered,1,-1 do if self.ordered[i].h==h then table.remove(self.ordered,i) end end
        self.seenHumans[h]=nil
        return true
    end
    function r:partyThreat(h,p)
        if not self.active then return nil end
        local best,d=nil,25^2
        for _,rec in ipairs(self.ordered) do
            if (rec.role=="zombie" or (rec.role=="human" and self.factions:hostile(rec) and rec.task=="fight" and rec.target==self.player)) and (not self.safeZones or rec.inside==false) then
                local q=dist(p,rec.pos)
                if q<d and ambient(rec.h,self.player) then best,d=rec.h,q end
            end
        end
        return best
    end
    function r:receive(p,list)
        if not self.active or p~=self.player or type(list)~="table" or #list>MAX_PEDS then return end
        self.inbox=list; self.age=0; response:receivePeds(p,list); if hordeSpawn then hordeSpawn:receive(p,list) end
    end
    local function queueDeath(self,h)
        if self.radiation and self.radiation:isVictim(h) then
            self.seenHumans[h]=nil;self.risePending[h]=nil;self.riseReady[h]=nil;return
        end
        if not self.reanimate or self:isInfected(h) or not self.seenHumans[h] or self.risen[h] or self.risePending[h] or self.riseReady[h] then return end
        if not valid(h) or not flag("ENTITY::IS_ENTITY_DEAD",true,h) then return end
        if not ambientIdentity(h,self.player,true) or (self.safeZones and indoors(h)~=false) then return end
        local prior=self.seenHumans[h]
        if (prior.cop and not self.infectPolice) or (prior.military and not self.infectMilitary) then return end
        self.risePending[h]={at=self.clock+0.8,expires=self.clock+24}
        self.seenHumans[h]=nil
    end
    function r:checkLoot(rec,pp)
        if not rec or (self.radiation and self.radiation:isVictim(rec.h)) then return end
        local factionCheck=self.factions.active and not rec.factionDeath and rec.pos
        local lootCheck=rec.role=="zombie" and not rec.lootDone
        local contractCheck=self.contractActive and self.onContractDeath and not rec.contractDeath and rec.pos
        if not (factionCheck or lootCheck or contractCheck) or not valid(rec.h) or not flag("ENTITY::IS_ENTITY_DEAD",true,rec.h) then return end
        if self.onIntelDeath then self.onIntelDeath(rec) end
        rec.contractDeath=true -- never reward a corpse first observed before accepting a contract
        if contractCheck then self.onContractDeath(rec,pp) end
        if factionCheck and ambientIdentity(rec.h,self.player,true) then
            self.factions:death(rec,self.ordered,self.player,function(w)return ambient(w.h,self.player) end)
        end
        if lootCheck then
            local loc=position(rec.h)
            if not loc or (loc.x==0 and loc.y==0 and loc.z==0) then loc=rec.pos end
            if not loc or (loc.x==0 and loc.y==0 and loc.z==0) then return end
            if rec.hunt and self.onHuntDeath then self.onHuntDeath(rec.h,loc,rec.huntHealthOK) end
            rec.lootDone=true
            if self.onArtifactDeath then self.onArtifactDeath(loc,rec.hunt and rec.special=="boss" and rec.huntHealthOK and "hunt" or rec.special or ((self.speed==1 or (self.speed==2 and (rec.variant or 1)>=3)) and "fast" or "normal"),rec.h) end
            if self.onCardDeath then self.onCardDeath(rec.h,loc,rec.special or ((self.speed==1 or (self.speed==2 and (rec.variant or 1)>=3)) and "fast" or "normal")) end
            if self.audioEnabled and self.voiceEnabled and self.clock>=(self.audioDeathNext or 0) and sound(self,7+rec.roll%2,loc,pp) then self.audioDeathNext=self.clock+0.45 end
            if rec.hunt and self.suppressHuntLoot and self.suppressHuntLoot(rec.h) then return end
            local chance=self.loot>0 and math.min(100,self.loot*(rec.special=="boss" and 2 or rec.special=="elite" and 1.5 or 1)+(self.horde and ((self.talentMods or {}).hordeLoot or 0)*100 or 0)) or 0
            if self.onEnemyDeath and loc then self.onEnemyDeath(rec.h,loc,rec.special,chance,rec.roll%100) end
            if chance>0 and rec.roll%100<chance and self.onLoot and loc then self.onLoot(loc,rec.roll,rec.special,rec.h) end
            if self.objectives then
                local ok,killer=call("PED::GET_PED_SOURCE_OF_DEATH","h->h",rec.h)
                if ok and killer==self.player then
                    self.objectiveKills+=1
                    if self.objectiveKills>=10 then
                        self.objectiveKills=0; self.objectiveDoneUntil=self.clock+5
                        if self.onLoot and loc then self.onLoot(loc,rec.roll,"objective",rec.h) end
                    end
                end
            end
        end
    end
    local function enroll(self,h,b)
        self:checkLoot(self.records[h],b.pos)
        if h==self.contractProtected or response:isManaged(h) or (self.party and self.party:isMember(h)) or (self.aviation and self.aviation:isManaged(h)) or (hordeSpawn and hordeSpawn:isPending(h)) then return nil end
        if not ambientIdentity(h,self.player,false) then
            queueDeath(self,h)
            if self.keepCorpses and corpses and not self.risePending[h] and not self.riseReady[h] and not self:isInfected(h) then corpses:hold(h,self.player,b.pos,self.clock) end
            return nil
        end
        local playerPos=b.pos
        local pos=position(h); if not pos or dist(pos,playerPos)>RADIUS^2 then return nil end
        local okIn,inCar=call("PED::IS_PED_IN_ANY_VEHICLE","h,b,b,b->b",h,false,false,false)
        if not okIn then return nil end
        if inCar then
            -- A crash victim may be tracked while alive and later reanimate
            -- when their corpse is outside the vehicle.
            if self.reanimate and not self.risen[h] and not self:isInfected(h) then
                local c,cop=call("PED::_IS_PED_A_COP","h->b",h)
                local m,model=call("ENTITY::GET_ENTITY_MODEL","h->u32",h)
                if c and m then self.seenHumans[h]={at=self.clock,cop=cop,military=militaryModels[model]==true} end
            end
            trafficEnroll(self,b,h,pos)
            return nil
        end
        if inCar~=false then return nil end
        local gun=armed(h)
        local ok,cop=call("PED::_IS_PED_A_COP","h->b",h)
        if hordeSpawn and hordeSpawn:isStreet(h) then
            -- The exact confirmed arcade ped can lack standard civilian
            -- classification data. Its fresh identity already passed guards.
            if gun==nil then gun=false end
            if not ok or type(cop)~="boolean" then cop=false;ok=true end
        end
        if gun==nil or not ok or type(cop)~="boolean" then return nil end
        local existing=self.records[h]
        local forced=self.riseReady[h]~=nil or self.risen[h]~=nil or (existing and existing.reanimated==true)
        local okModel,model=call("ENTITY::GET_ENTITY_MODEL","h->u32",h)
        local military=okModel and militaryModels[model]==true
        local inside=false; if self.safeZones then inside=indoors(h) end
        local security=cop or military
        local permitted=(not cop or self.infectPolice) and (not military or self.infectMilitary)
        if existing and existing.role=="zombie" and (inside~=false or not permitted) then release(existing,self.player); existing=nil end
        local rec=existing or {h=h,roll=seed(h),retry=0}
        rec.spawned=hordeSpawn and hordeSpawn:isSpawned(h) or false
        rec.arcade=hordeSpawn and hordeSpawn:isStreet(h) or false
        local tag=hordeSpawn and hordeSpawn.spawned[h] and hordeSpawn.spawned[h].hunt
        if tag then rec.hunt=tag end
        rec.pos=pos; rec.armed=gun; rec.cop=cop; rec.military=military; rec.medical=okModel and medicModel~=nil and model==medicModel; rec.inside=inside
        rec.canConvert=(rec.hunt or rec.role=="zombie" or not (self.safeZones and self.hasShelters and self.shelter and self.shelter(pos))) and inside==false and permitted and (not gun or security or forced or rec.spawned or (existing and existing.role=="zombie"))
        if not rec.canConvert then rec.role="human"
        elseif rec.hunt then
            rec.role="zombie";rec.special=rec.hunt.role=="boss" and "boss" or nil;rec.variant=rec.roll%#bloodIntensity+1
        elseif forced then
            if rec.role~="zombie" then rec.special=O.variant(rec.roll,rec.arcade,self.elites,self.arcadeElites) end
            rec.role="zombie"; rec.reanimated=true; rec.variant=rec.variant or rec.roll%#bloodIntensity+1
            self.riseReady[h]=nil; self.risen[h]=self.clock
        end
        return rec
    end
    local function finish(self,b)
        local count,z,closeZ,eligible=0,0,0,{}
        for _,rec in pairs(self.records) do
            if not b.found[rec.h] then
                if self.reanimate and rec.role=="human" and not rec.reanimated and not self.risen[rec.h] then
                    self.seenHumans[rec.h]=self.seenHumans[rec.h] or {at=self.clock,cop=rec.cop,military=rec.military}
                    queueDeath(self,rec.h)
                end
                self:checkLoot(rec,b.pos)
                if self.keepCorpses and corpses and not self.risePending[rec.h] and not self.riseReady[rec.h] then corpses:hold(rec.h,self.player,b.pos,self.clock) end
                release(rec,self.player)
            end
        end
        self.records=b.found
        for _,rec in ipairs(b.order) do
            if self.radiation and self.radiation:isVictim(rec.h) then rec.canConvert=false;rec.role="human" end
            count+=1
            if rec.role=="zombie" then z+=1; if dist(rec.pos,b.pos)<=CLOSE_RADIUS^2 then closeZ+=1 end
            elseif rec.canConvert and (rec.role==nil or self.respawn or self.horde) and (rec.spawned or (rec.pos.x-b.pos.x)^2+(rec.pos.y-b.pos.y)^2>=(self.spawnDistance or 60)^2) then table.insert(eligible,rec) end
        end
        -- Stable selection independent of traversal order, no changing a
        -- living actor back and forth just because a new scan arrives.
        table.sort(eligible,function(a,c)
            if a.spawned~=c.spawned then return a.spawned end
            local ad,cd=dist(a.pos,b.pos),dist(c.pos,b.pos)
            local ab,cb=math.floor(math.sqrt(ad)/15),math.floor(math.sqrt(cd)/15)
            if ab~=cb then return ab<cb end
            if a.roll==c.roll then return a.h<c.h end
            return a.roll<c.roll
        end)
        local share=self.horde and math.min(100,self.share+30) or self.share
        local reserved=0
        for _ in pairs(self.riseReady) do reserved+=1 end
        for _,q in pairs(self.risePending) do if q.submitted then reserved+=1 end end
        local target=share>0 and math.max(self.minimum,math.floor(count*share/100+0.5)) or 0
        local goal=math.min(math.max(0,self.limit-reserved),target)
        local fill=not self.started or self.respawn or self.horde
        if not fill then goal=z end
        for _,rec in ipairs(eligible) do
            local close=dist(rec.pos,b.pos)<=CLOSE_RADIUS^2
            if fill and z<math.max(0,self.limit-reserved) and (z<goal or (share>0 and close and closeZ<self.minimum) or rec.spawned) then
                rec.role="zombie"; z+=1; if close then closeZ+=1 end; rec.variant=rec.roll%#bloodIntensity+1
                rec.special=O.variant(rec.roll,rec.arcade,self.elites,self.arcadeElites)
                if rec.arcade and rec.special then
                    log("Outbreak: Street Thrash "..rec.special.." enrolled")
                end
            else rec.role="human" end
        end
        for _,rec in ipairs(b.order) do
            if not rec.role then rec.role="human" end
            if rec.role=="human" and self.reanimate and not self.risen[rec.h] then
                self.seenHumans[rec.h]={at=self.clock,cop=rec.cop,military=rec.military}
            else self.seenHumans[rec.h]=nil end
        end
        for v,rec in pairs(self.traffic) do
            if not b.vehicles[v] then trafficRelease(self,v,rec); self.traffic[v]=nil; self.trafficCount=math.max(0,self.trafficCount-1) end
        end
        self.started=self.started or count>0
        local eliteCount,arcadeEliteCount=0,0
        for _,rec in ipairs(b.order) do
            if rec.role=="zombie" and rec.special then
                eliteCount+=1;if rec.arcade then arcadeEliteCount+=1 end
            end
        end
        self.eliteCount=eliteCount;self.arcadeEliteCount=arcadeEliteCount
        self.factions:observe(b.order,b.pos)
        if self.onIntelSurvey then self.onIntelSurvey() end
        self.ordered=b.order; self.count=z; self.nearCount=closeZ; self.humans=count-z
        self.taskIndex=((self.taskIndex or 1)-1)%math.max(1,#b.order)+1; self.nextScan=self.clock+0.42; self.batch=nil
        if self.clock-self.lastLog>12 then
            self.lastLog=self.clock
            local confirmed,unverified=0,0
            for _,rec in ipairs(b.order) do if rec.role=="zombie" and self.blood then
                if rec.bloodVisible then confirmed+=1 elseif rec.bloodTried then unverified+=1 end
            end end
            log(string.format("Outbreak nearby: %d infected / %d humans (target %d%%, min %d, close %d) | blood confirmed %d, unconfirmed %d | panic drivers %d",z,count-z,self.share,self.minimum,closeZ,confirmed,unverified,self.trafficCount))
        end
    end
    local function targetFor(self,rec,playerPos)
        if self.safeZones and rec.inside~=false then return nil,0 end
        local best,bestD=nil,(self.nightActive and 75 or 55)^2
        local want=rec.role=="zombie" and "human" or "zombie"
        if rec.role=="zombie" and not self.ghost and (not self.safeZones or self.playerInside==false) then
            local d=dist(rec.pos,playerPos)
            if self.noiseUntil and self.clock<self.noiseUntil and d<=RADIUS^2 then return self.player,d end
            if d<bestD*(1-(self.artifactDetect or 0))^2 then best=self.player; bestD=d end
        end
        if rec.role=="human" and not self.ghost and self.factions:hostile(rec) and (not self.safeZones or (self.playerInside==false and not (self.shelter and self.shelter(playerPos)))) then
            local d=dist(rec.pos,playerPos);if d<bestD then best,bestD=self.player,d end
        end
        if rec.role=="zombie" and rec.target and self.clock<(rec.lockUntil or 0) then
            local prior=rec.target
            local old=self.records[prior]
            local legal=(prior==self.player and not self.ghost and (self.artifactDetect or 0)==0 and (not self.safeZones or self.playerInside==false))
                or (self:partyAlly(prior) and (not self.safeZones or indoors(prior)==false))
                or (old and (old.role=="human" or self.chaos) and (not self.safeZones or old.inside==false) and ambient(prior,self.player))
            if legal then
                local p=prior==self.player and playerPos or position(prior)
                if p and dist(rec.pos,p)<=RADIUS^2 then return prior,dist(rec.pos,p) end
            end
        end
        for _,other in ipairs(self.ordered) do
            if other.h~=rec.h and (other.role==want or self.chaos or (rec.role=="human" and self.factions:opposed(rec,other))) and (not self.safeZones or other.inside==false) then
                local d=dist(rec.pos,other.pos)
                if d<bestD then best=other.h; bestD=d end
            end
        end
        if rec.role=="zombie" and self.party then
            for _,ally in ipairs(self.party.partyTargets) do
                local d=dist(rec.pos,ally.pos)
                if d<bestD and self:partyAlly(ally.h) and (not self.safeZones or indoors(ally.h)==false) then best,bestD=ally.h,d end
            end
        end
        if rec.role=="zombie" and allies.partner and self:partyAlly(allies.partner) and (not self.safeZones or indoors(allies.partner)==false) then
            local p=position(allies.partner)
            if p then local d=dist(rec.pos,p);if d<bestD then best,bestD=allies.partner,d end end
        end
        return best,bestD
    end
    local function act(self,rec,playerPos)
        if response:isManaged(rec.h) or self.clock<(rec.retry or 0) then return end
        if not ambient(rec.h,self.player) then return end
        local loc=position(rec.h)
        if not loc then return end
        rec.pos=loc
        if self.safeZones then
            rec.inside=indoors(rec.h)
            if rec.inside~=false then clearTask(rec); rec.retry=self.clock+0.5; return end
        end
        if rec.role=="zombie" then
            allies:infect(rec)
            if self.clock>=(rec.rateNext or 0) then
                rec.rateNext=self.clock+0.6
                rec.rateSet=call("PED::SET_PED_MOVE_RATE_OVERRIDE","h,f32->",rec.h,(rec.hunt and (rec.huntRate or rec.hunt.speed) or rec.special=="boss" and self.bossRate or self.runRate)*(1-math.max(self.artifactSlow or 0,self.artifactFrost and (rec.artifactFrost or 0)>(self.artifactTime or 0) and .7 or 0))) or rec.rateSet
            end
            voice(self,rec,playerPos)
            if self.blood and self.bloodTrails and self.clock>=(self.poolAt or 0) and self.clock>=(rec.poolAt or 0)
                and dist(rec.pos,playerPos)<35^2 and flag("ENTITY::IS_ENTITY_ON_SCREEN",true,rec.h) then
                -- A supported native requests a blood decal at the ped. Bounded
                -- globally and per actor; no HP change and no forced injuries.
                call("GRAPHICS::_ADD_BLOOD_POOLS_FOR_PED","h->",rec.h)
                self.poolAt=self.clock+1.2; rec.poolAt=self.clock+9
            end
            if not rec.aiTried then
                rec.aiTried=true
                local ok,blocked=call("PED::_GET_BLOCKING_OF_NON_TEMPORARY_EVENTS","h->b",rec.h)
                if ok and blocked==false then
                    rec.blocked=call("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS","h,b->",rec.h,true)
                end
                local m,move=call("PED::GET_PED_COMBAT_MOVEMENT","h->i32",rec.h)
                if m and type(move)=="number" and move>=0 and move<=3 and move~=2 then
                    if call("PED::SET_PED_COMBAT_MOVEMENT","h,i32->",rec.h,2) then rec.combatMove=move end
                end
                local q,range=call("PED::GET_PED_COMBAT_RANGE","h->i32",rec.h)
                if q and type(range)=="number" and range>=0 and range<=3 and range~=0 then
                    if call("PED::SET_PED_COMBAT_RANGE","h,i32->",rec.h,0) then rec.combatRange=range end
                end
            end
            -- Use the documented full-strength blood pack, then the same
            -- damage-pack override sequence as stock scripts. Verify after
            -- streaming settles; keep a slow retry when the engine refuses it.
            if self.blood and self.clock>=(rec.bloodNext or 0) then
                local yes,bloody=call("PED::_IS_BLOODY","h->b",rec.h)
                rec.bloodVisible=yes and bloody==true
                if rec.bloodVisible then
                    rec.bloodNext=self.clock+8
                    if rec.bloodGlow then call("GRAPHICS::_SET_HIGHLIGHT_FOR_ENTITY","h,b,v3->",rec.h,false,0.0,0.0,0.0); rec.bloodGlow=false; rec.highlight=false end
                else
                    rec.bloodTried=true; rec.bloodAttempts=(rec.bloodAttempts or 0)+1
                    if not rec.bloodOverride then rec.bloodOverride=call("PED::_SET_OVERRIDE_PED_DAMAGE_PACKS","h,b->",rec.h,true) end
                    if call("PED::APPLY_PED_DAMAGE_PACK","h,u32,f32,f32->",rec.h,BLOOD_PACK,0.0,1.0) then
                        rec.bloodApplied=true; rec.packHash=BLOOD_PACK
                    end
                    rec.bloodNext=self.clock+(rec.bloodAttempts<=3 and 0.75 or 6)
                    if rec.bloodAttempts>=3 and not rec.special and not rec.highlight then
                        rec.highlight=call("GRAPHICS::_SET_HIGHLIGHT_FOR_ENTITY","h,b,v3->",rec.h,true,0.8,0.04,0.04)
                        rec.bloodGlow=rec.highlight
                    end
                end
            end
            -- Every infected, including resurrected armed humans, must be
            -- unarmed before pursuit or combat. Do not delete owned weapons.
            local gun=armed(rec.h)
            local weapon=held(rec.h)
            local unarmed=weapon==UNARMED or (weapon==nil and gun==false)
            if not unarmed then
                if weapon and weapon~=0 and weapon~=UNARMED then rec.originalWeapon=rec.originalWeapon or weapon end
                if selectionDisabled(rec.h)==true and rec.weaponLocked then
                    call("WEAPON::_ENABLE_WEAPON_SELECTION_FOR_PED","h,b->",rec.h,true); rec.weaponLocked=false
                end
                draw(rec.h,UNARMED)
                clearTask(rec); rec.retry=self.clock+0.2; return
            end
            if self.clock>=(rec.weaponNext or 0) then
                rec.weaponNext=self.clock+1
                if selectionDisabled(rec.h)==false then
                    if call("WEAPON::_DISABLE_WEAPON_SELECTION_FOR_PED","h,b,i32->",rec.h,true,0) then rec.weaponLocked=true end
                end
            end
            if rec.huntEnraged and not rec.enrageTint then
                rec.enrageTint=call("GRAPHICS::_SET_HIGHLIGHT_FOR_ENTITY","h,b,v3->",rec.h,true,1.0,0.12,0.03);rec.highlight=rec.enrageTint or rec.highlight
            end
            if rec.special and (self.glow or rec.hunt) and not rec.glowTried then
                rec.glowTried=true
                local red,green,blue=0.70,0.22,1.0
                if rec.special=="boss" then red,green,blue=1.0,0.68,0.12 end
                rec.highlight=call("GRAPHICS::_SET_HIGHLIGHT_FOR_ENTITY","h,b,v3->",rec.h,true,red,green,blue)
            end
            local multiplier=self.healthScale*(rec.special=="boss" and 3 or rec.special=="elite" and 1.7 or 1)
            if self.scaling then multiplier*=1+math.min(1.5,(self.level-1)*0.0015) end
            if rec.hunt then multiplier=rec.hunt.health end
            if (multiplier>1 or rec.hunt) and not rec.healthTried then
                rec.healthTried=true
                local hp,max=health(rec.h)
                if hp and max then
                    local target=math.min(100000,math.round(max*multiplier))
                    if rec.hunt and target==max then rec.huntHealthOK=true end
                    if call("ENTITY::SET_ENTITY_MAX_HEALTH","h,i32->",rec.h,target) then
                        local _,actual=health(rec.h)
                        if actual==target then
                            rec.originalMax=max; rec.healthCap=target
                            local wanted=math.max(1,math.round(hp*target/max))
                            setHP(rec.h,wanted)
                            if rec.hunt then local actualHP=health(rec.h);rec.huntHealthOK=actualHP==wanted end
                        end
                    end
                end
            end
            if not rec.speedTried then
                rec.speedTried=true
                rec.speedSet=call("PED::SET_PED_MAX_MOVE_BLEND_RATIO","h,f32->",rec.h,pursuitSpeed(self,rec))
            end
        end
        local h,d=targetFor(self,rec,playerPos)
        -- A local simulated robbery: an armed survivor confronts an unarmed
        -- civilian, who flees. No money or stock event script is touched.
        if self.robberies and not self.chaos and rec.role=="human" and rec.armed and not rec.cop and not rec.military
            and self.clock>=(self.robberyAt or 0) and (not h or d>144) then
            for _,other in ipairs(self.ordered) do
                if other.h~=rec.h and other.role=="human" and not other.armed and not other.cop and not other.military
                    and (not self.safeZones or other.inside==false) and dist(rec.pos,other.pos)<144 and ambient(other.h,self.player) and (not self.safeZones or indoors(other.h)==false) then
                    self.robberyAt=self.clock+8; self.robberyNoticeUntil=self.clock+5
                    h=other.h; d=dist(rec.pos,other.pos)
                    call("TASK::TASK_FLEE_PED","h,h,i32,u64->",h,rec.h,0,"0x0000000000000000")
                    other.task="flee"; other.target=rec.h; other.retry=self.clock+3
                    break
                end
            end
        end
        if not h or not valid(h) or (h~=self.player and not ambient(h,self.player) and not (rec.role=="zombie" and self:partyAlly(h))) or (self.safeZones and indoors(h)~=false) then
            clearTask(rec)
            if rec.desired then call("TASK::_CLEAR_PED_DESIRED_MOVE_BLEND_RATIO","h->",rec.h); rec.desired=false end
            if rec.minMove then call("PED::_CLEAR_PED_MIN_MOVE_BLEND_RATIO","h->",rec.h); rec.minMove=false end
            rec.retry=self.clock+0.8; return
        end
        -- Armed humans and cops defend. A stable fraction of ordinary
        -- unarmed survivors fight when close; others flee until cornered.
        local fight=rec.role=="zombie" or rec.armed or rec.cop or rec.military or self.chaos or (not self.panic and d<=9) or (rec.roll%100<self.defense and d<=144)
        local action=fight and "fight" or "flee"
        local actual=position(h)
        if actual then d=dist(rec.pos,actual) end
        if rec.role=="zombie" then
            if rec.target~=h then rec.lockUntil=self.clock+6 end
            if d>CHASE_DISTANCE^2 and (rec.task~="fight" or rec.target~=h or d>6^2) then action="chase" end
            local speed=pursuitSpeed(self,rec)
            if action~="chase" then
                if rec.desired then call("TASK::_CLEAR_PED_DESIRED_MOVE_BLEND_RATIO","h->",rec.h); rec.desired=false end
                if rec.minMove then call("PED::_CLEAR_PED_MIN_MOVE_BLEND_RATIO","h->",rec.h); rec.minMove=false end
            elseif not rec.desired or rec.task~="chase" then
                rec.desired=call("TASK::SET_PED_DESIRED_MOVE_BLEND_RATIO","h,f32->",rec.h,speed)
                rec.minMove=call("PED::SET_PED_MIN_MOVE_BLEND_RATIO","h,f32->",rec.h,math.min(speed,1.6))
            end
        end
        if rec.role=="human" and d>30^2 and not (self.panic and action=="flee" and d<=55^2) then clearTask(rec); rec.retry=self.clock+0.8; return end
        if rec.role=="human" and self.panic and action=="flee" then
            if self.crowdAudio and self.audioEnabled and self:isInfected(h) and self.clock>=(self.crowdAt or 0) and d<40^2 and dist(rec.pos,playerPos)<40^2 then
                local nearby=0
                for _,other in ipairs(self.ordered) do
                    if other.role=="human" and not other.armed and not other.cop and not other.military and (not self.safeZones or other.inside==false) and dist(rec.pos,other.pos)<16^2 then nearby+=1 end
                end
                if nearby>=2 and sound(self,10+rec.roll%5,rec.pos,playerPos) then self.crowdAt=self.clock+9 end
            end
            -- Keep a fleeing survivor in a running gait while near a threat.
            if not rec.desired then rec.desired=call("TASK::SET_PED_DESIRED_MOVE_BLEND_RATIO","h,f32->",rec.h,3.0) end
            if not rec.minMove then rec.minMove=call("PED::SET_PED_MIN_MOVE_BLEND_RATIO","h,f32->",rec.h,2.3) end
        elseif rec.role=="human" then
            if rec.desired then call("TASK::_CLEAR_PED_DESIRED_MOVE_BLEND_RATIO","h->",rec.h); rec.desired=false end
            if rec.minMove then call("PED::_CLEAR_PED_MIN_MOVE_BLEND_RATIO","h->",rec.h); rec.minMove=false end
        end
        if self.eliteFire and rec.special and h~=self.player and rec.role=="zombie"
            and self.clock>=(rec.fireAt or 0) and fight and d<=9 then
            local loc=position(h)
            if loc and dist(rec.pos,loc)<=9 and flag("FIRE::IS_ENTITY_ON_FIRE",false,h) then
                if call("FIRE::START_ENTITY_FIRE","h,f32,i32,i32->",h,0.0,0,0) then self.fires[h]=self.clock+15 end
            end
            rec.fireAt=self.clock+8
        end
        if rec.target==h and rec.task==action and self.clock<(rec.expires or 0) then
            local ok,doing
            if action=="fight" then ok,doing=call("PED::IS_PED_IN_COMBAT","h,h->b",rec.h,h)
            elseif action=="chase" then ok,doing=true,true
            else ok,doing=call("PED::IS_PED_FLEEING","h->b",rec.h) end
            if ok and doing==true then rec.retry=self.clock+0.4; return end
        end
        local ok
        if action=="chase" then
            local speed=pursuitSpeed(self,rec)
            ok=call("TASK::TASK_GO_TO_ENTITY","h,h,i32,f32,f32->",rec.h,h,3500,1.4,speed)
            if ok then rec.desired=call("TASK::SET_PED_DESIRED_MOVE_BLEND_RATIO","h,f32->",rec.h,speed) end
        elseif action=="fight" then
            -- GTA VI (8 script cells): actor, target, flags, threat response,
            -- duration ms, extra hash. Finite combat lease avoids global AI changes.
            ok=call("TASK::TASK_COMBAT_PED","h,h,i32,i32,i32,u32->",rec.h,h,0,16,6500,0)
        else
            -- VISE 1.0.2.1 disassembly audit: flee style i32, flags u64.
            if self.panic and rec.role=="human" then
                ok=call("TASK::_TASK_FLEE_PED_ADVANCED","h,h,i32,u64,f32,i32,h->",rec.h,h,0,"0x0000000000000000",65.0,6000,string.rep(string.char(0),16))
            end
            if not ok then ok=call("TASK::TASK_FLEE_PED","h,h,i32,u64->",rec.h,h,0,"0x0000000000000000") end
        end
        if ok then rec.task=action; rec.target=h; rec.expires=self.clock+(action=="chase" and 1.7 or 3.4) end
        rec.retry=self.clock+(ok and (action=="chase" and 0.35 or 0.55) or 1.0)
    end
    local function mark(self)
        self.markers={}
        -- World-to-screen is verified for this build: packed v3 plus two
        -- independent float output buffers. Project only nearby visible peds.
        local pp=position(self.player); if not pp then return end
        local seen=0
        for _,rec in ipairs(self.ordered) do
            if rec.role=="zombie" and seen<12 and valid(rec.h) and dist(rec.pos,pp)<35^2 then
                seen+=1
                local a,visible=call("ENTITY::IS_ENTITY_ON_SCREEN","h->b",rec.h)
                local b,occluded=call("ENTITY::IS_ENTITY_OCCLUDED","h->b",rec.h)
                if a and visible==true and b and occluded==false and flag("ENTITY::IS_ENTITY_DEAD",false,rec.h) then
                    local p=position(rec.h)
                    if p then
                        local bx,by=buffer.create(4),buffer.create(4)
                        buffer.writef32(bx,0,-1); buffer.writef32(by,0,-1)
                        local yes,ok=call("GRAPHICS::GET_SCREEN_COORD_FROM_WORLD_COORD","v3,buf,buf->b",p.x,p.y,p.z+1.1,bx,by)
                        local x,y=buffer.readf32(bx,0),buffer.readf32(by,0)
                        if yes and ok==true and finite(x) and finite(y) and x>0.01 and x<0.99 and y>0.02 and y<0.98 then
                            table.insert(self.markers,{x=x,y=y,variant=rec.variant,special=rec.special,arcade=rec.arcade})
                        end
                    end
                end
            end
        end
    end
    function r:tick(dt,player,allowed,settings,ghost,gameplay,level)
        self.clock+=dt
        if not settings.outbreak or not allowed or not valid(player) then
            if self.active then self:reset(not settings.outbreak and "disabled" or "not free roam") end
            return
        end
        local signature=table.concat({settings.outbreakHealth,
            tostring(settings.outbreakBlood),tostring(settings.outbreakPolice),tostring(settings.outbreakMilitary),
            tostring(settings.outbreakSafe),tostring(settings.outbreakNoWanted),settings.outbreakWeather,tostring(settings.outbreakElites),tostring(settings.outbreakGlow),tostring(settings.outbreakEliteFire)},":")
        if self.active and (self.player~=player or self.signature~=signature) then
            self:reset("settings or character changed")
        end
        if not self.active then
            if self.exposurePlayer~=player then self.exposure=0; self.hunger=100; self.hydration=100; self.objectiveKills=0; self.exposurePlayer=player end
            self.active=true; self.player=player; self.share=settings.outbreakShare; self.signature=signature
            self.limit=settings.outbreakLimit; self.minimum=math.min(self.limit,settings.outbreakMinimum or 5); self.speed=settings.outbreakSpeed; self.healthScale=settings.outbreakHealth
            self.infectPolice=settings.outbreakPolice; self.infectMilitary=settings.outbreakMilitary; self.safeZones=settings.outbreakSafe
            self.blood=settings.outbreakBlood; self.age=0; self.nextScan=0
            log("Outbreak active: target "..self.share.."% infected")
        end
        self.share=settings.outbreakShare;self.limit=settings.outbreakLimit;self.minimum=math.min(self.limit,settings.outbreakMinimum or 5);self.speed=settings.outbreakSpeed
        self.spawnDistance=math.clamp(settings.outbreakSpawnDistance or 60,15,65)
        self.keepCorpses=settings.outbreakCorpses==true
        if not self.keepCorpses then self:releaseCorpses() end
        self.trafficLaws=settings.outbreakTrafficLaws~=false
        self.trafficChaos=math.clamp(settings.outbreakTrafficChaos or 3,0,3)
        self.runRate=math.clamp(settings.outbreakRunRate or 2,1,4)
        self.bossRate=math.clamp(settings.outbreakBossRate or 4,1,4)
        self.panic=settings.outbreakPanic~=false
        if self.trafficLaws and next(self.traffic) then self:restoreTraffic() end
        self.factions:tick(gameplay==false and 0 or dt,settings)
        if gameplay==false then self:stopAudio(); self.markers={}; return end
        allies:tick(self.clock,settings,player,self.records,self.party)
        self.audioVolume=math.clamp((settings.outbreakAudioVolume or 70)/100,0,1)
        self.voiceEnabled=settings.outbreakAudio==true
        self.crowdAudio=settings.outbreakCrowdAudio==true
        if (self.voiceEnabled or self.crowdAudio) and self.audioVolume>0 and (not self.safeZones or not self.audioSheltered) then
            self.audioEnabled=true
            if self.clock>=(self.audioKeepAt or 0) then audioEvent("keep"); self.audioKeepAt=self.clock+0.4 end
        else self:stopAudio() end
        self.bloodTrails=settings.outbreakBloodTrails~=false
        self.defense=settings.outbreakDefense; self.ghost=ghost==true; self.age+=dt
        self.loot=settings.outbreakLoot; self.chaos=settings.outbreakChaos; self.robberies=settings.outbreakRobberies
        self.level=math.max(1,level or 1); self.elites=settings.outbreakElites;self.arcadeElites=settings.outbreakArcadeElites~=false; self.scaling=settings.outbreakScaling
        self.glow=settings.outbreakGlow; self.eliteFire=settings.outbreakEliteFire; self.reanimate=settings.outbreakReanimate
        self.respawn=settings.outbreakRespawn; self.objectives=settings.outbreakObjectives
        if settings.outbreakSurvival then
            local mod=self.talentMods or {}
            local common=(mod.outbreakResist or 0)+(self.nightActive and (mod.nightSurvival or 0) or 0)
            self.hunger=math.max(0,self.hunger-dt*0.065*(1-math.min(0.6,(mod.hunger or 0)+common+(self.satiety or 0))))
            self.hydration=math.max(0,self.hydration-dt*0.10*(1-math.min(0.6,(mod.thirst or 0)+common+(self.drinkBuff or 0))))
        end
        if settings.outbreakHordes and self.share>0 then
            self.hordeAt=self.hordeAt or self.clock+15
            if self.clock>=self.hordeAt then self.hordeUntil=self.clock+45; self.hordeAt=self.clock+90 end
            self.horde=self.hordeUntil~=nil and self.clock<self.hordeUntil
        else self.horde=false; self.hordeAt=nil; self.hordeUntil=nil end
        if settings.outbreakNoise then
            self.noiseClock=(self.noiseClock or 0)+dt
            if self.noiseClock>=0.12 then
                self.noiseClock=0
                local ok,shot=call("PED::IS_PED_SHOOTING","h->b",player)
                if ok and shot then self.noiseUntil=self.clock+9 end
            end
        else self.noiseUntil=nil end
        self.worldClock=(self.worldClock or 0)+dt
        if self.worldClock>=0.5 then
            self.worldClock=0; world(self,settings)
            for h,untilTime in pairs(self.fires) do
                if not valid(h) or self.clock>=untilTime then self.fires[h]=nil end
            end
            if settings.outbreakNight then
                local ok,hour=call("CLOCK::GET_CLOCK_HOURS","->i32")
                self.nightActive=ok and type(hour)=="number" and (hour>=20 or hour<6)
            else self.nightActive=false end
        end
        if self.safeZones then
            local inside=indoors(player)
            if inside~=false and self.playerInside==false then
                for _,rec in ipairs(self.ordered) do if rec.target==player then clearTask(rec) end end
            end
            self.playerInside=inside
            if inside~=false then self:stopAudio(); self.audioSheltered=true else self.audioSheltered=false end
        end
        if settings.outbreakInfection then
            local ok,hp=call("ENTITY::GET_ENTITY_HEALTH","h->i32",player)
            if ok and type(hp)=="number" then
                if self.prevHP and hp>0 and hp<self.prevHP then
                    local yes,src=call("ENTITY::GET_LAST_ENTITY_TO_DAMAGE_ENTITY","h->h",player)
                    if yes and self:isInfected(src) then self.exposure=math.min(100,self.exposure+math.max(0.1,math.min(25,self.prevHP-hp)*(1-self:infectionResistance()))) end
                end
                self.prevHP=hp
            end
        else self.prevHP=nil; self.exposure=0 end
        if self.clock>=(self.strainAt or 0) then
            self.strainAt=self.clock+15
            local strain=(settings.outbreakSurvival and (self.hunger<=0 or self.hydration<=0) and 0.01 or 0)
                +(settings.outbreakInfection and self.exposure>=100 and 0.02 or 0)
            if strain>0 then
                local hp,max=health(player)
                if hp and hp>1 then
                    local target=math.max(1,hp-math.max(1,math.floor(max*strain)))
                    if setHP(player,target) then
                        local yes,after=call("ENTITY::GET_ENTITY_HEALTH","h->i32",player)
                        if yes and after==target then self.prevHP=after;if self.onStrain then self.onStrain(player,hp,after) end end
                    end
                end
            end
        end
        if self.share>0 and self.nearCount<self.minimum and self.respawn and (not self.safeZones or self.playerInside==false) then
            -- Supported frame-scoped density native: encourages ambient production.
            -- The engine may not supply enough peds, so a minimum is a target.
            call("PED::SET_PED_DENSITY_MULTIPLIER_THIS_FRAME","f32->",2.0)
        end
        if not self.trafficLaws and self.trafficChaos>0 and (not self.safeZones or self.playerInside==false) then
            local density=1+self.trafficChaos*0.35
            call("VEHICLE::SET_VEHICLE_DENSITY_MULTIPLIER_THIS_FRAME","f32->",density)
            call("VEHICLE::SET_RANDOM_VEHICLE_DENSITY_MULTIPLIER_THIS_FRAME","f32->",density)
        end
        self.scanClock+=dt
        if self.scanClock>=0.55 then
            self.scanClock=0
            if host.events and host.events.emit then pcall(host.events.emit,"fieldkit.progress.scan") end
        end
        if self.age>3 then
            if next(self.records) or next(self.traffic) or next(response.units) or response.job or (hordeSpawn and hordeSpawn.job) then self:reset("nearby bridge stale"); return end
            self.markers={}; return
        end
        local pp=position(player); if not pp then return end
        if #self.ordered>0 then
            for i=1,math.min(6,#self.ordered) do
                self.lootCursor=(self.lootCursor or 0)%#self.ordered+1
                self:checkLoot(self.ordered[self.lootCursor],pp)
            end
        end
        if corpses and self.clock>=(self.corpseAt or 0) then self.corpseAt=self.clock+0.5;corpses:update(pp,self.clock,self.keepCorpses) end
        local outside=not self.safeZones or self.playerInside==false
        response:tick(self.clock,player,pp,settings,self.records,self.count,outside,(hordeSpawn and hordeSpawn.job~=nil) or (self.party and (self.party.job~=nil or self.party.buy~=nil)) or (self.pets and (self.pets.job~=nil or self.pets.pending~=nil)) or (self.aviation and self.aviation.job~=nil))
        if hordeSpawn then
            local reserved=0
            for _ in pairs(self.riseReady) do reserved+=1 end
            for _,q in pairs(self.risePending) do if q.submitted then reserved+=1 end end
            hordeSpawn:tick(self.clock,player,pp,settings,self.records,self.count,self.nearCount,self.horde,outside,response.vehicles,reserved,response.job~=nil or (self.party and (self.party.job~=nil or self.party.buy~=nil)) or (self.pets and (self.pets.job~=nil or self.pets.pending~=nil)) or (self.aviation and self.aviation.job~=nil))
        end
        if self.reanimate and self.share>0 then
            if self.clock>=(self.deathScanAt or 0) then
                self.deathScanAt=self.clock+0.4
                for h,prior in pairs(self.seenHumans) do
                    if not valid(h) or self.clock-prior.at>15 then self.seenHumans[h]=nil
                    elseif not self.records[h] then queueDeath(self,h) end
                end
                for h in pairs(self.risen) do if not valid(h) then self.risen[h]=nil end end
            end
            local reserved=0
            for h,expires in pairs(self.riseReady) do
                if self.clock>=expires or not valid(h) then self.riseReady[h]=nil else reserved+=1 end
            end
            for _,q in pairs(self.risePending) do if q.submitted then reserved+=1 end end
            for h,q in pairs(self.risePending) do
                if (self.radiation and self.radiation:isVictim(h)) or self.clock>=q.expires or not ambientIdentity(h,player,true) then
                    self.risePending[h]=nil
                    if self.keepCorpses and corpses then corpses:hold(h,player,pp,self.clock) end
                elseif q.submitted then
                    if flag("ENTITY::IS_ENTITY_DEAD",false,h) then
                        self.riseReady[h]=self.clock+6; self.risen[h]=self.clock; self.risePending[h]=nil
                        log("Outbreak: observed NPC reanimated")
                    end
                elseif self.clock>=q.at and self.count+reserved<self.limit and ambient(h,player,true) then
                    local pos=position(h)
                    if not pos or dist(pos,pp)>RADIUS^2 or (self.safeZones and (indoors(h)~=false or (self.hasShelters and self.shelter and self.shelter(pos)))) or not flag("ENTITY::IS_ENTITY_DEAD",true,h) then
                        self.risePending[h]=nil
                    else
                        -- Exactly one resurrection request for an observed corpse.
                        q.submitted=true; q.expires=self.clock+3
                        if not call("PED::RESURRECT_PED","h->",h) then self.risePending[h]=nil end
                        break
                    end
                end
            end
        else self.risePending={}; self.riseReady={}; self.seenHumans={} end
        if not self.batch and self.inbox and self.clock>=self.nextScan then
            local vehicle=nil; if not self.trafficLaws then vehicle=currentVehicle(player) end
            self.batch={list=hordeSpawn and hordeSpawn:append(self.inbox,pp) or self.inbox,at=1,found={},order={},pos=pp,vehicles={},playerVehicle=vehicle}; self.inbox=nil
        end
        local b=self.batch
        if b then
            -- Limit expensive native guard work per frame.
            for _=1,(#b.list>48 and 8 or 4) do
                local h=b.list[b.at]
                if not h then finish(self,b); break end
                b.at+=1
                if not b.found[h] then
                    local rec=enroll(self,h,b)
                    if rec then b.found[h]=rec; table.insert(b.order,rec) end
                end
            end
        end
        if #self.ordered>0 then
            for _=1,(#self.ordered>48 and 4 or 2) do
                self.taskIndex=(self.taskIndex-1)%#self.ordered+1
                act(self,self.ordered[self.taskIndex],pp)
                self.taskIndex+=1
                if #self.ordered==1 then break end
            end
        end
        if allies.partner and self.clock>=(self.partnerCheckAt or 0) then
            self.partnerCheckAt=self.clock+1
            local p=position(allies.partner)
            if p and dist(p,pp)<=35^2 and (not self.safeZones or indoors(allies.partner)==false) then
                local target=self:partyThreat(allies.partner,p)
                if target then local q=position(target);if q and dist(q,p)<=15^2 then allies:assist(self.clock,target) end end
            end
        end
        self.markClock=(self.markClock or 0)+dt
        if settings.outbreakMarkers and self.markClock>=0.15 then self.markClock=0; mark(self)
        elseif not settings.outbreakMarkers then self.markers={} end
    end
    return r
end
return O

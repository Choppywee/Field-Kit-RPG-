-- Offline game-native state-machine test (no live game).
math.atan2=math.atan2 or function(y,x)return math.atan(y,x) end
buffer={create=function()return {} end,writestring=function(b,o,h)b.h=h end}
local S=dofile("scripts/lib/fieldkit_party_store.luau")
local A=dofile("scripts/lib/fieldkit_aviation.luau")
local function H(i)return string.rep(string.char(i),16) end
local player=H(1)
local pedModel="0xFBC6586561543E14" -- supplied confirmed ordinary model, primary deliberately invalid
local IDs={jet="0x0000000000000002",shamal="0x0000000000000003",lazer="0x0000000000000004",buzzard="0x0000000000000005",s_m_x_aa_coastguardtacticallight_00="0x0000000000000033",s_m_x_aa_coastguardtacticalheavy_00=pedModel}
local entities={[player]={ped=true,model=pedModel,x=0,y=0,z=0,mission=false}}
local serial=8;local wanted=0;local last=nil;local current=nil;local logs={};local failureCalls=0;local creations={}
local function spawn(m,x,y,z,ped)
 serial=serial+1;local h=H(serial)
 entities[h]={model=m,x=x,y=y,z=z,ped=ped,mission=true,health=1,engine=true,vx=0,vy=0,vz=0}
 return h
end
local host={native={handle_valid=function(h)return entities[h]~=nil end},mm3_64=function(n)return IDs[n] end,events={emit=function()end}}
local function call(n,s,h,...)
 local a={...};local e=entities[h] or {}
 if n=="ENTITY::GET_ENTITY_MODEL" then return true,e.model end
 if n=="ENTITY::GET_ENTITY_COORDS" then return true,e.x,e.y,e.z end
 if n=="ENTITY::IS_ENTITY_A_PED" or n=="PED::IS_PED_HUMAN" then return true,e.ped==true end
 if n=="ENTITY::IS_ENTITY_A_VEHICLE" then return true,e.ped==false end
 if n=="ENTITY::IS_ENTITY_A_MISSION_ENTITY" then return true,e.mission==true end
 if n=="ENTITY::SET_ENTITY_AS_MISSION_ENTITY" then e.mission=true;return true end
 if n=="PED::IS_PED_A_PLAYER" then return true,h==player end
 if n=="ENTITY::IS_ENTITY_DEAD" then return true,e.dead==true end
 if n=="INTERIOR::GET_INTERIOR_FROM_ENTITY" then return true,0 end
 if n=="INTERIOR::IS_VALID_INTERIOR" then return true,false end
 if n=="PED::GET_VEHICLE_PED_IS_USING" then return true,current end
 if n=="PLAYER::GET_PLAYERS_LAST_VEHICLE" then return true,last end
 if n=="VEHICLE::GET_DRIVER_OF_VEHICLE" then return true,e.driver end
 if n=="PATH::GET_APPROX_HEIGHT_FOR_POINT" then return true,0 end
 if n=="PATH::IS_POINT_ON_ROAD" then return true,true end
 if n=="STREAMING::IS_MODEL_VALID" or n=="STREAMING::HAS_MODEL_LOADED" then return true,h==pedModel or h==IDs.jet or h==IDs.shamal or h==IDs.lazer or h==IDs.buzzard end
 if n=="STREAMING::IS_MODEL_A_PED" then return true,h==pedModel end
 if n=="STREAMING::IS_MODEL_A_VEHICLE" then return true,h~=pedModel end
 if n=="VEHICLE::IS_THIS_MODEL_A_PLANE" then return true,h==IDs.jet or h==IDs.shamal or h==IDs.lazer end
 if n=="VEHICLE::IS_THIS_MODEL_A_HELI" then return true,h==IDs.buzzard end
 if n=="VISE::_CREATE_VEHICLE" or n=="VISE::_CREATE_PED" then
   local v=spawn(h,a[1],a[2],a[3],n=="VISE::_CREATE_PED");creations[#creations+1]=v;return true,1
 end
 if n=="PED::SET_PED_INTO_VEHICLE" then entities[a[1]].driver=h;return true end
 if n=="ENTITY::SET_ENTITY_COORDS_NO_OFFSET" then e.x,e.y,e.z=a[1],a[2],a[3];return true end
 if n=="ENTITY::FREEZE_ENTITY_POSITION" then e.frozen=a[1];return true end
 if n=="ENTITY::SET_ENTITY_VELOCITY" then e.vx,e.vy,e.vz=a[1],a[2],a[3];return true end
 if n=="ENTITY::GET_ENTITY_VELOCITY" then return true,e.vx,e.vy,e.vz end
 if n=="ENTITY::GET_ENTITY_HEIGHT_ABOVE_GROUND" then return true,e.z end
 if n=="VEHICLE::SET_VEHICLE_ENGINE_HEALTH" then failureCalls=failureCalls+1;e.health=a[1];return true end
 if n=="VEHICLE::SET_VEHICLE_ENGINE_ON" then e.engine=a[1];return true end
 if n=="ENTITY::SET_VEHICLE_AS_NO_LONGER_NEEDED" or n=="ENTITY::SET_PED_AS_NO_LONGER_NEEDED" then entities[h.h].mission=false;return true end
 if n:find("WANTED") then wanted=wanted+1 end
 return true
end
local r=A.new(host,call,function(s)logs[#logs+1]=s end,S,dofile("scripts/lib/fieldkit_spawn_point.luau"),dofile("scripts/lib/fieldkit_recruit_catalog.luau"))
local cfg={worldSecurity=false,airTrafficEnabled=true,airTrafficRate=10,airCrashes=false,airCrashChance=100}
local function step(dt,blocked)
 local p,v={},{}
 for h,e in pairs(entities) do if h~=player then if e.ped then p[#p+1]=h else v[#v+1]=h end end end
 r:receivePeds(player,p);r:receiveVehicles(player,v)
 r:tick(dt or .25,player,true,true,cfg,blocked)
end
for i=1,45 do step(.25) end
assert(r.counts.commercial and r.counts.commercial>=1,"commercial airframe and crew confirmed")
local v,u
for h,t in pairs(r.units) do if t.kind=="commercial" then v,u=h,t;break end end
assert(v and entities[v].z>=75 and entities[v].engine and not entities[v].frozen and entities[v].driver==u.h)
assert(entities[v].vx~=0 or entities[v].vy~=0)
assert(r.flightRate==10,"requested frequency retained")
-- Turn off extra spawning while still simulating crash rolls. Ambient
-- non-mission aircraft, but not player current/last or other mission aircraft.
cfg.airTrafficEnabled=false;cfg.airCrashes=true
local plane=spawn(IDs.jet,100,100,60,false);entities[plane].mission=false
local protected=spawn(IDs.jet,120,100,60,false);entities[protected].mission=false;current=protected
local mission=spawn(IDs.jet,130,100,60,false)
step(.25,true);assert(r.pending[plane] and not r.pending[protected] and not r.pending[mission])
local due=r.pending[plane].due
while r.clock+.25<due do step(.25,true);assert(failureCalls==0,"five-second delay must not fail early") end
step(.25,true);assert(failureCalls>=1 and entities[plane].health==0 and not entities[plane].engine and entities[plane].vz<0)
assert(entities[protected].health==1 and entities[mission].health==1 and wanted==0)
-- Disable cancels pending failures; new world-security aircraft are independently
-- requested, without requiring an actual wanted level.
cfg.airCrashes=false;cfg.worldSecurity=true;current=nil
for i=1,45 do step(.25) end
assert(r.counts.helicopter>=1 and wanted==0,"security heli activity without wanted changes")
local heli
for h,t in pairs(r.units) do if t.kind=="helicopter" then heli=h end end
assert(heli and entities[heli].z>=45)
cfg.worldSecurity=false;step(.25)
assert(not next(r.units) and not r.job and not next(r.pending))
print("PASS aviation: rejected primary pilot replaced by validated fallback, model validation, airframe/crew/seat confirmation, altitude/velocity, 10x request setting, player/mission exclusion, 5-second delayed failures, security helicopter and toggle cleanup; no wanted call")

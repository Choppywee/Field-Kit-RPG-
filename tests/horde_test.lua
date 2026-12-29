package.path="scripts/lib/?.luau;"..package.path
-- New queue is intentionally plain Lua-compatible; run with Luau or texlua.
table.clone=table.clone or function(t) local out={};for k,v in pairs(t) do out[k]=v end;return out end
table.find=table.find or function(t,v) for i,x in ipairs(t) do if x==v then return i end end end
math.atan2=math.atan2 or function(y,x) return math.atan(y,x) end
local M=assert(loadfile("scripts/lib/fieldkit_horde.luau"))()
local function H(i) return string.rep(string.char(i),16) end
local player=H(1);local old=H(2);local new=H(3)
local A="0x0000000000000001";local B="0x0000000000000002"
local actors={[player]={x=0,y=0,human=true},[old]={x=4,y=0,human=true,hash=A}}
local peds={player,old}
local host={mm3_64=function()return B end,native={handle_valid=function(h)return actors[h]~=nil end,resolve=function(n)return n=="VISE::_CREATE_PED" end},events={emit=function()end}}
local creates=0;local requested=nil
local function call(n,s,h,...)
    local a={...};local v=actors[h] or {}
    if n=="ENTITY::GET_ENTITY_COORDS" then return true,v.x or 0,v.y or 0,0 end
    if n=="ENTITY::GET_ENTITY_MODEL" then return true,v.hash end
    if n=="ENTITY::IS_ENTITY_A_PED" or n=="PED::IS_PED_HUMAN" then return true,v.human==true end
    if n=="PED::IS_PED_A_PLAYER" then return true,h==player end
    if n=="ENTITY::IS_ENTITY_A_MISSION_ENTITY" then return true,v.mission==true end
    if n=="PED::IS_PED_IN_GROUP" or n=="PED::IS_PED_IN_ANY_VEHICLE" then return true,false end
    if n=="ENTITY::IS_ENTITY_DEAD" then return true,v.dead==true end
    if n=="INTERIOR::GET_INTERIOR_FROM_ENTITY" then return true,0 end
    if n=="INTERIOR::IS_VALID_INTERIOR" then return true,false end
    if n=="PATH::GET_APPROX_HEIGHT_FOR_POINT" then return true,0 end
    if n=="PATH::IS_POINT_ON_ROAD" then return true,true end
    if n=="STREAMING::IS_MODEL_VALID" or n=="STREAMING::IS_MODEL_A_PED" or n=="STREAMING::HAS_MODEL_LOADED" then return true,h==A or h==B end
    if n=="STREAMING::REQUEST_MODEL" then requested=h;return true end
    if n=="VISE::_CREATE_PED" then
        creates=creates+1
        actors[new]={x=a[1],y=a[2],human=true,hash=h};peds[#peds+1]=new;return true,1
    end
    return true
end
local cfg={outbreakHordes=true,outbreakShare=50,outbreakRespawn=true,outbreakLimit=60,outbreakMinimum=5}
local r=M.new(host,call,function()end,{alternatePercent=100,useUfoCandidates=true,ufoCandidates={"example_ufo_candidate"}})
local pp={x=0,y=0,z=0};local records={[old]={h=old,inside=false}}
local function tick(t,outside,other,count)
    r:receive(player,peds);r:receiveVehicles(player,{})
    r:tick(t,player,pp,cfg,records,count or 0,0,true,outside,{},0,other)
end
tick(0,true,false)
tick(3,true,true);assert(not r.job,"shared queue must wait for response job")
tick(4,true,false);assert(r.job and r.job.stage=="load" and requested==B,"validated optional model requested")
tick(5,true,false);assert(creates==1 and r.job.stage=="arrive")
tick(6,true,false);assert(r:isSpawned(new) and not r:isSpawned(old) and creates==1,"confirm only new actor")
assert(r.target==35 and r.count==1)
local appended=r:append({player,old},pp);assert(#appended==3 and appended[3]==new,"tracked actor kept even if scan omits it")
tick(8,false,false);assert(not r.job and creates==1,"indoor mode blocks new spawns")
cfg.outbreakShare=0;tick(20,true,false);assert(not r.job,"zero population blocks spawning")
cfg.outbreakShare=50;cfg.outbreakLimit=10
tick(21,true,false,10);assert(not r.job,"global cap honored")
r:reset();assert(not r:isSpawned(new) and r.count==0)
print("PASS horde: alternate model validation, queue arbitration, arrival confirmation, scan merge, safe zones, zero population, cap and cleanup")
-- Exact arcade hashes intentionally bypass generic pre-load type lookup, but
-- require loaded state + newly confirmed ped. Test dedicated trials without
-- ordinary hordes, the independent toggle, and non-human arcade classification.
local arcade="0xFBC06C02C6060292"
local newArcade=H(4)
local createdArcade=0
local function arcadeCall(n,s,h,...)
    if n=="STREAMING::IS_MODEL_VALID" or n=="STREAMING::IS_MODEL_A_PED" then if h==arcade then return true,false end end
    if n=="STREAMING::HAS_MODEL_LOADED" and h==arcade then return true,true end
    if n=="VISE::_CREATE_PED" and h==arcade then
        local a={...};actors[newArcade]={x=a[1],y=a[2],human=false,hash=arcade};peds[#peds+1]=newArcade;createdArcade=createdArcade+1;return true,1
    end
    if n=="ENTITY::IS_ENTITY_A_PED" and h==newArcade then return true,true end
    return call(n,s,h,...)
end
local ar=M.new(host,arcadeCall,function()end,{streetThrashModels={arcade}})
local ac={outbreakHordes=false,outbreakStreetThrash=true,outbreakShare=50,outbreakRespawn=true,outbreakLimit=60,outbreakMinimum=5}
-- remove actor from previous test to isolate inventory
actors[new]=nil;peds={player,old}
local function at(t)
 ar:receive(player,peds);ar:receiveVehicles(player,{})
 ar:tick(t,player,pp,ac,records,20,20,false,true,{},0,false)
end
at(0);at(3);at(4);assert(ar.job and ar.job.street and ar.job.hash==arcade)
ac.outbreakStreetThrash=false;at(5);assert(not ar.job and createdArcade==0)
ac.outbreakStreetThrash=true;at(19);at(20);assert(ar.job and ar.job.street)
at(21);assert(createdArcade==1 and ar.job.stage=="arrive")
at(22);assert(ar:isStreet(newArcade))
print("PASS Street Thrash: exact hash, pre-validation fallback, dedicated trial, toggle cancellation, verified non-human arcade ped")
-- A full arcade pool must not prevent the rest of an ordinary horde from spawning.
for i=5,6 do
 local h=H(i);actors[h]={x=4+i,y=2,human=false,hash=arcade};peds[#peds+1]=h
 ar.spawned[h]={hash=arcade,street=true}
end
-- Make sure the mock knows these recognized arcade identities are peds.
for i=5,6 do actors[H(i)].human=true end
ac.outbreakHordes=true
local function allAt(t)
 ar:receive(player,peds);ar:receiveVehicles(player,{})
 ar:tick(t,player,pp,ac,records,20,0,true,true,{},0,false)
end
allAt(24);allAt(25)
assert(ar.streetCount==3 and ar.job and not ar.job.street and ar.job.hash~=arcade,"arcade cap must retain ordinary horde variety")
print("PASS arcade population cap: three confirmed arcade recruits, ordinary horde still loads")

-- A new creator-owned mission-tagged arcade ped is only released if its
-- exact requested hash and clear spawn location correlate. Existing actors
-- with mission ownership are never touched.
buffer={create=function()return{}end,writestring=function(b,o,h)b.h=h end}
local spawnedMission=H(15);local untouched=H(16);local releases=0
actors={[player]={x=0,y=0,human=true},[untouched]={x=2,y=2,hash=arcade,human=false,mission=true}}
peds={player,untouched}
local function missionCall(n,s,h,...)
    if n=="STREAMING::HAS_MODEL_LOADED" and h==arcade then return true,true end
    if n=="VISE::_CREATE_PED" and h==arcade then
        local a={...}
        -- Physical spawn must be close enough for player's nearby-ped scan.
        assert(a[1]^2+a[2]^2>=35^2 and a[1]^2+a[2]^2<=85^2)
        actors[spawnedMission]={x=a[1],y=a[2],human=false,hash=arcade,mission=true}
        peds[#peds+1]=spawnedMission;return true,1
    end
    if n=="ENTITY::IS_ENTITY_A_PED" and (h==spawnedMission or h==untouched) then return true,true end
    if n=="ENTITY::SET_PED_AS_NO_LONGER_NEEDED" then
        assert(h.h==spawnedMission,"never release preexisting mission entity")
        actors[h.h].mission=false;releases=releases+1;return true
    end
    return call(n,s,h,...)
end
local q=M.new(host,missionCall,function()end,{streetThrashModels={arcade}})
local mc={outbreakHordes=false,outbreakStreetThrash=true,outbreakShare=50,outbreakRespawn=true,outbreakLimit=60,outbreakMinimum=5}
local function mt(t)
 q:receive(player,peds);q:receiveVehicles(player,{})
 q:tick(t,player,pp,mc,{},0,0,false,true,{},0,false)
end
mt(0);mt(3);mt(4);mt(5);mt(6)
assert(q:isStreet(spawnedMission) and releases==1 and actors[untouched].mission)
print("PASS Street Thrash: nearby exact model correlation and creator mission ownership release, existing mission ped protected")

-- Minimum stand-off is verified again after streaming; moving into the
-- planned location cancels before CREATE_PED, even if the model is loaded.
actors={[player]={x=0,y=0,human=true},[old]={x=4,y=0,human=true,hash=A}}
peds={player,old}
pp={x=0,y=0,z=0}
local m=M.new(host,call,function()end,{alternatePercent=100,useUfoCandidates=true,ufoCandidates={"example_ufo_candidate"}})
local dc={outbreakHordes=true,outbreakShare=50,outbreakRespawn=true,outbreakLimit=60,outbreakMinimum=5,outbreakSpawnDistance=65}
local function dt(t)
 m:receive(player,peds);m:receiveVehicles(player,{})
 m:tick(t,player,pp,dc,records,0,0,true,true,{},0,false)
end
dt(0);dt(3);dt(4)
assert(m.job and m.job.point.x^2+m.job.point.y^2>=65^2 and m.job.point.x^2+m.job.point.y^2<=85^2)
local c0=creates
pp={x=m.job.point.x,y=m.job.point.y,z=m.job.point.z}
actors[player].x=pp.x;actors[player].y=pp.y
dt(5)
assert(not m.job and creates==c0,"player approached pending spawn point; no create")
print("PASS spawn distance: 65m slider, nav point constraint, moved player cancels before create")

-- Fracture request uses the same spawn queue without requiring ambient hordes.
pp={x=0,y=0,z=0};actors[player].x=0;actors[player].y=0
local huntActor=H(11)
new=huntActor
local hcfg={outbreakHordes=false,outbreakStreetThrash=false,outbreakShare=0,outbreakRespawn=false,outbreakLimit=40,outbreakMinimum=5}
local hunt=M.new(host,call,function()end,{alternatePercent=100,useUfoCandidates=true,ufoCandidates={"example_ufo_candidate"}})
local req={id=1,role="boss",minimum=35,site={x=0,y=0,z=0},radius=150,health=10}
local confirmed
hunt.huntRequest=req;hunt.onHuntSpawn=function(h,j)confirmed=h;assert(j==req);return true end
local function ht(t)
    hunt:receive(player,peds);hunt:receiveVehicles(player,{})
    hunt:tick(t,player,pp,hcfg,records,0,0,false,true,{},0,false)
end
ht(0);ht(3);ht(4);assert(hunt.job and hunt.job.hunt==req,"Fracture request reaches existing queue")
ht(5);ht(6);assert(confirmed==huntActor and hunt.spawned[huntActor].hunt==req,"exact verified reinforcement carries immutable hunt tag")
print("PASS Fractured horde bridge: independent request, validated spawn and exact actor tag")

actors={[player]={x=0,y=0,human=true},[old]={x=4,y=0,human=true,hash=A}}
peds={player,old}
local exact,decoy=H(21),H(22)
local state=1;local released=0;local tracked=0;local legacyBefore=creates
host.native.resolve=function(n)return n end
local function trackedCall(n,s,h,...)
    local a={...}
    if n=="VISE::_CREATE_PED_TRACKED" then
        tracked=tracked+1
        actors[exact]={x=a[1],y=a[2],human=true,hash=h}
        actors[decoy]={x=a[1],y=a[2],human=true,hash=h}
        peds[#peds+1]=decoy
        return true,55
    elseif n=="VISE::_CREATE_RESULT" then assert(h==55);return true,state,exact
    elseif n=="VISE::_CREATE_RELEASE" then assert(h==55);released=released+1;return true,true end
    return call(n,s,h,...)
end
local t=M.new(host,trackedCall,function()end,{alternatePercent=100,useUfoCandidates=true,ufoCandidates={"example_ufo_candidate"}})
local cc={outbreakHordes=true,outbreakShare=50,outbreakRespawn=true,outbreakLimit=60,outbreakMinimum=5}
local function tt(clock)
 t:receive(player,peds);t:receiveVehicles(player,{})
 t:tick(clock,player,pp,cc,records,0,0,true,true,{},0,false)
end
tt(0);tt(3);tt(4);tt(5);assert(t.job and t.job.request==55 and tracked==1)
tt(6);assert(t.job and not t:isSpawned(decoy))
state=2;tt(7);assert(t:isSpawned(exact) and not t:isSpawned(decoy) and released==1 and creates==legacyBefore)
t:reset();assert(released==1)
print("PASS VISE 1.0 tracked horde: exact actor without proximity scan, decoy ignored, request released once")

local R=require("../scripts/lib/fieldkit_response")
local S=require("../scripts/lib/fieldkit_settings")
local function H(i) return string.rep(string.char(i),16) end
local player,zombie,ems,police,fire,mil,car,last=H(1),H(2),H(3),H(4),H(5),H(6),H(7),H(8)
local actors,hashes={},{}
local function hash(s)
    if not hashes[s] then local n=0;for _ in pairs(hashes) do n+=1 end;hashes[s]=string.format("0x%016X",n+1) end
    return hashes[s]
end
local function ped(h,x) actors[h]={x=x};return h end
local function vehicle(h,x,name,d)
    actors[h]={x=x,vehicle=true,model=hash(name),driver=d};return h
end
ped(player,0);ped(zombie,20)
vehicle(ems,25,"ambulance",ped(H(11),25))
vehicle(police,30,"riot",ped(H(12),30))
vehicle(fire,35,"firetruk2",ped(H(13),35))
vehicle(mil,40,"patriot3",ped(H(14),40))
vehicle(car,37,"sedan",nil);actors[car].fire=true
vehicle(last,15,"ambulance",ped(H(15),15))
local host={mm3_64=hash,native={handle_valid=function(h)return actors[h]~=nil end,resolve=function(n)return n end},events={emit=function() end}}
local requests,halts,extinguished,spawns=0,0,0,0
local vs={ems,police,fire,mil,car,last}
local ps={player,zombie,H(11),H(12),H(13),H(14),H(15)}
local function call(n,s,h,...)
    local a={...};local q=actors[h] or {}
    if n=="ENTITY::GET_ENTITY_COORDS" then return true,q.x or 0,q.y or 0,0 end
    if n=="ENTITY::GET_ENTITY_MODEL" then return true,q.model end
    if n=="PLAYER::GET_PLAYERS_LAST_VEHICLE" then return true,last end
    if n=="PED::GET_VEHICLE_PED_IS_USING" then return true,nil end
    if n=="ENTITY::IS_ENTITY_A_VEHICLE" then return true,q.vehicle==true end
    if n=="PED::IS_PED_A_PLAYER" then return true,h==player end
    if n=="ENTITY::IS_ENTITY_DEAD" or n=="ENTITY::IS_ENTITY_A_MISSION_ENTITY" or n=="PED::IS_PED_IN_GROUP" or n=="PED::_IS_PED_A_COP" then return true,false end
    if n=="VEHICLE::GET_DRIVER_OF_VEHICLE" then return true,q.driver end
    if n=="VEHICLE::IS_VEHICLE_DRIVEABLE" then return true,q.vehicle==true end
    if n=="VEHICLE::IS_VEHICLE_ON_FIRE" then return true,q.fire==true end
    if n=="PATH::IS_POINT_ON_ROAD" then return true,true end
    if n=="PATH::GET_APPROX_HEIGHT_FOR_POINT" then return true,0 end
    if n=="VEHICLE::IS_VEHICLE_SIREN_ON" then return true,q.siren==true end
    if n=="VEHICLE::SET_VEHICLE_SIREN" then q.siren=a[1];return true end
    if n=="TASK::TASK_VEHICLE_DRIVE_TO_COORD" then assert(s=="h,h,v3,f32,i32,u64,i32,f32,f32->");requests+=1;return true end
    if n=="VEHICLE::BRING_VEHICLE_TO_HALT" then halts+=1;return true end
    if n=="FIRE::STOP_ENTITY_FIRE" then assert(h==car);q.fire=false;extinguished+=1;return true end
    if n=="STREAMING::IS_MODEL_VALID" or n=="STREAMING::HAS_MODEL_LOADED" then return true,true end
    if n=="VISE::_CREATE_VEHICLE" then
        assert(s=="u64,v3,f32->i32");spawns+=1
        local v=H(30);actors[v]={x=a[1],y=a[2],vehicle=true,model=h};table.insert(vs,v);return true,1
    end
    if n=="VISE::_CREATE_PED" then
        assert(s=="u64,v3,f32->i32");spawns+=1
        local p=H(31);actors[p]={x=a[1],y=a[2],model=h};table.insert(ps,p);return true,1
    end
    if n=="PED::SET_PED_INTO_VEHICLE" then actors[a[1]].driver=h;return true end
    return true
end
local r=R.new(host,call,function()end)
local s=S.defaults();s.outbreakReinforcements=false
local pp={x=0,y=0,z=0}
local records={[zombie]={h=zombie,role="zombie",inside=false,pos={x=20,y=0,z=0}}}
local function tick(t)
    r:receivePeds(player,ps);r:receiveVehicles(player,vs)
    r:tick(t,player,pp,s,records,1,true)
end
tick(0);tick(1);tick(2);tick(4);tick(5)
assert(r.counts.ambulance==1 and r.counts.police==1 and r.counts.fire==1 and r.counts.military==1)
assert(not r.units[last] and actors[ems].siren and requests>=2 and extinguished==1)
assert(r.checkpoint)
actors[mil].x=r.checkpoint.x;actors[mil].y=r.checkpoint.y
tick(9);assert(r.units[mil].held and halts>=2)
r:reset();assert(not next(r.units) and not actors[ems].siren)
-- Simulated VISE acceptance creates the exact new model; confirm seat before assignment.
vs={};ps={player,zombie};s.outbreakReinforcements=true;s.outbreakPoliceResponse=false;s.outbreakFireResponse=false;s.outbreakCheckpoints=false
for t=10,17 do tick(t) end
assert(r.counts.ambulance==1 and spawns==2 and actors[H(30)].driver==H(31))
r:reset()
print("PASS 0.9.6 emergency response: ambient dispatch, player vehicle exclusion, nearby fire suppression, checkpoint halt, native create/crew confirmation, reset")

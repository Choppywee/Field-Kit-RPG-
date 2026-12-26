-- Stock-independent tests of new ammo rows, persistence claim/release and model toggles.
local root="scripts/lib/"
local A=assert(loadfile(root.."fieldkit_ammo_shop.luau"))()
local C=assert(loadfile(root.."fieldkit_corpses.luau"))()
local price=function(d)return d.price end
local rows=A.rows({
    [1]={hash=1,kind="side",label="Pistol",ammoType=123,stored=false},
    [2]={hash=2,kind="side",label="Another pistol",ammoType=123,stored=true},
    [3]={hash=3,kind="throw",label="Frag Grenade",ammoType=777,stored=false},
    [4]={hash=4,kind="utility",label="Flashlight",ammoType=888},
    [5]={hash=5,kind="long",label="No type",ammoType=0}
},{[1]={category="pistols"},[3]={category="explosives"}},price)
assert(#rows==2 and rows[1].throwable and rows[1].qty==5 and rows[2].qty==30)
assert(rows[2].weaponHash==1 and rows[2].hash==123)
local n,p=A.quote(rows[2],7,price);assert(n==7 and p==14)
assert(not A.quote(rows[1],0,price))
print("PASS ammo shop: deduplication, compatible types, throwable packs, partial capacity and price")
local function H(i)return string.rep(string.char(i),16) end
local ped=H(1);local dead=H(2);local alive=H(3);local mission=H(4)
local actors={[ped]={dead=false},[dead]={dead=true},[alive]={dead=false},[mission]={dead=true,mission=true}}
local host={native={handle_valid=function(h)return actors[h]~=nil end}}
buffer={create=function()return {} end,writestring=function(b,_,s)b.value=s end}
local claimed,released=0,0
local function call(name,sig,h,...)
 local v=actors[h]
 if name=="ENTITY::SET_PED_AS_NO_LONGER_NEEDED" then actors[h.value].mission=false;released=released+1;return true end
 if not v then return false end
 if name=="ENTITY::IS_ENTITY_A_PED" or name=="PED::IS_PED_HUMAN" then return true,true end
 if name=="PED::IS_PED_A_PLAYER" then return true,h==ped end
 if name=="PED::IS_PED_IN_GROUP" or name=="PED::IS_PED_IN_ANY_VEHICLE" then return true,false end
 if name=="ENTITY::IS_ENTITY_DEAD" then return true,v.dead==true end
 if name=="ENTITY::IS_ENTITY_A_MISSION_ENTITY" then return true,v.mission==true end
 if name=="ENTITY::GET_ENTITY_COORDS" then return true,v.x or 0,0,0 end
 if name=="ENTITY::GET_ENTITY_MODEL" then return true,"0x1234" end
 if name=="ENTITY::SET_ENTITY_AS_MISSION_ENTITY" then assert(v.dead and not v.mission);v.mission=true;claimed=claimed+1;return true end
 return false
end
local r=C.new(host,call,function()end);local pp={x=0,y=0,z=0}
assert(not r:hold(alive,ped,pp,0) and not r:hold(mission,ped,pp,0))
assert(r:hold(dead,ped,pp,0) and r:confirmedCount()==1)
assert(not r:hold(dead,ped,pp,0) and claimed==1)
r:update({x=151,y=0,z=0},2,true);assert(released==1 and r.count==0 and not actors[dead].mission)
assert(r:hold(dead,ped,pp,3));r:update(pp,4,false);assert(released==2 and r.count==0)
r.limit=1;assert(r:hold(dead,ped,pp,5));actors[alive].dead=true;assert(r:hold(alive,ped,pp,6))
assert(r.count==1 and released==3);r:clear();assert(r.count==0 and released==4 and actors[mission].mission)
print("PASS corpse retention: alive/mission guards, duplicate refusal, verified claim, distance release, toggle, cap and reset")

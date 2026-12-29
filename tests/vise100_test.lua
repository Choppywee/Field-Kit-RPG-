package.path="scripts/lib/?.luau;"..package.path
local T=require("fieldkit_tracked_spawn")
local Map=require("fieldkit_fracture_map")
local Pool=require("fieldkit_pool_fallback")
local function H(i)return string.rep(string.char(i),16)end
local player,near,far=H(1),H(2),H(3)
buffer={}
function buffer.create(n)return {s=string.rep("\0",n)}end
function buffer.writei32(b,o,v)b.s=string.pack("<i4",v)end
function buffer.readi32(b,o)return string.unpack("<i4",b.s)end
local host={native={resolve=function(n)return n end,handle_valid=function(h)return h==player or h==near or h==far end}}
local legacy,tracked,releases=0,0,0
local request,state=0,1
local function sc(n,s,...)
 if n=="VISE::_CREATE_PED_TRACKED" then tracked=tracked+1;return true,request end
 if n=="VISE::_CREATE_PED" then legacy=legacy+1;return true,1 end
 if n=="VISE::_CREATE_RESULT" then return true,state,near end
 if n=="VISE::_CREATE_RELEASE" then releases=releases+1;return true,true end
end
local t=T.new(host,sc);local j={}
assert(not t:start(j,"hash",{x=1,y=2,z=3},0) and legacy==0 and tracked==1)
request=7;assert(t:start(j,"hash",{x=1,y=2,z=3},0) and j.request==7)
assert(#t:results(j,{far})==0)
state=2;assert(t:results(j,{far})[1]==near)
state=3;assert(t:results(j,{far})==nil)
t:release(j);t:release(j);assert(releases==1)
host.native.resolve=function(n)return n=="VISE::_CREATE_PED" end
assert(t:start(j,"hash",{x=1,y=2,z=3},0) and legacy==1)
print("PASS VISE tracked creation: refusal, pending, exact result, failure, once-only release, legacy fallback")
host.native.resolve=function(n)return n end
local made,removed,active=0,0,false
local function mc(n,s,h,...)
 if n=="MAP::BLIP_ADD_FOR_COORDS" then made=made+1;active=true;return true,123 end
 if n=="MAP::DOES_BLIP_EXIST" then return true,active end
 if n=="MAP::REMOVE_BLIP" then assert(buffer.readi32(h,0)==123);removed=removed+1;active=false;buffer.writei32(h,0,0);return true end
 return true,true
end
local m=Map.new(host,mc);local site={id=1,x=5,y=6,z=7}
m:tick(0,true,site);m:tick(2,true,site);assert(made==1 and m.status=="Active")
m:tick(4,false,site);assert(removed==1 and not m.id)
m:tick(6,true,site);m:clear();assert(made==2 and removed==2)
print("PASS Fracture map: own marker only, no duplicate, toggle cleanup, explicit cleanup")
do
 local created=0
 local function entityCall(n,s,h,...)
    if n=="MAP::BLIP_ADD_FOR_ENTITY" then
        assert(s=="u32,h,u32,i32,v3,b->i32" and (...)==near)
        created=created+1;active=true;return true,123
    end
    return mc(n,s,h,...)
 end
 local target={entity=near,id=near}
 local mark=Map.new(host,entityCall)
 mark:tick(0,true,target);mark:tick(3,true,target);assert(created==1 and made==2)
 mark:clear();assert(not active and removed==3)
 host.native.resolve=function(n)return n~="MAP::BLIP_ADD_FOR_ENTITY" end
 mark:tick(6,true,target);assert(created==1 and not mark.id)
 host.native.resolve=function(n)return n end
 print("PASS native boss blip attachment, duplicate guard, cleanup and missing API")
end
local scans=0;local count=3
local function pc(n,s,h,...)
 if n=="ENTITY::GET_ENTITY_COORDS" then return true,h==far and 500 or h==near and 10 or 0,0,1 end
 if n=="VISE::_POOL_SNAPSHOT" then scans=scans+1;return true,count end
 if n=="VISE::_POOL_SNAPSHOT_AT" then return true,({player,near,far})[(...)+1] end
end
local p=Pool.new(host,pc)
p:note(0,10);assert(p:scan(0,11,player)==nil and scans==0)
local r=p:scan(0,13,player);assert(#r.peds==1 and r.peds[1]==string.rep("02",16))
assert(p:scan(0,13.1,player)==nil and scans==1)
count=65;assert(p:scan(0,15,player)==nil)
p:note(0,15);assert(p:scan(0,16,player)==nil)
print("PASS VISE pool fallback: freshness, proximity, throttling, oversized snapshot refused, bridge recovery")

-- Live VISE pool occupancy reduces the effective request without touching settings.
local cap,used,reads,applied=100,50,0,nil
local d=Pool.new(host,function(n,s,h,...)
 if n=="VISE::_POOL_GET_CAPACITY" then reads=reads+1;return true,cap end
 if n=="VISE::_POOL_GET_COUNT" then return true,used end
 if n=="PED::SET_PED_DENSITY_MULTIPLIER_THIS_FRAME" then applied=h;return true end
end)
for i=1,50 do d:density(.02,100) end
assert(reads==1 and applied>5)
used=93;for i=1,60 do d:density(.02,100) end
assert(reads==2 and applied==1)
used=50;for i=1,120 do d:density(.02,100) end
assert(applied>1)
local last=reads;d:density(.02,1);assert(reads==last and not d.densityValue)
host.native.resolve=function()return nil end
d:reset();for i=1,10 do d:density(.02,5) end
assert(applied>1 and reads==last)
print("PASS VISE ped-pool pressure guard: throttled native reads, saturation, recovery and older-runner fallback")

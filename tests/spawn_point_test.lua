local S=dofile("scripts/lib/fieldkit_spawn_point.luau")
local pp={x=0,y=0,z=0}
local function d(q)return q.x*q.x+q.y*q.y end
local mode="nearBlocked"
local function call(n,s,x,y,z)
    if n=="PATH::GET_APPROX_HEIGHT_FOR_POINT" then
        if mode=="allBlocked" or (mode=="nearBlocked" and x*x+y*y<16^2) then return true,100 end
        return true,0
    end
    if n=="PATH::_FIND_CLOSEST_NAVMESH_POINT" then return true,x,y,z end
    if n=="PATH::IS_POINT_ON_ROAD" then return true,false end
end
local p=S.find(call,pp,{},{},function()end,1)
assert(p and d(p)>=16^2 and d(p)<=24^2,"extended safe ring")
mode="allBlocked"
local q,reason=S.find(call,pp,{},{},function()end,1)
assert(not q and reason=="no verified ground/navmesh")
mode="allClear"
local people,cars={},{}
local coords={}
for i=1,15 do
    local a=(1+i)*2.399963;local r=i<=6 and (7+(i%3)*3) or (16+(i%3)*4)
    coords[i]={x=math.cos(a)*r,y=math.sin(a)*r,z=0}
    if i%2==0 then cars[#cars+1]=i else people[#people+1]=i end
end
local reads=0
q,reason=S.find(call,pp,people,cars,function(h)reads=reads+1;return coords[h] end,1)
assert(not q and reason:find("occupied") and reads==15,"reject occupied points, cache coords once")
print("PASS shared staging: blocked near ring fallback; reject all bad ground; reject occupied rings; each entity position fetched once")

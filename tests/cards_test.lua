local C=dofile("scripts/lib/fieldkit_cards.luau")
assert(#C.catalog==100)
local seen={}
for _,e in ipairs(C.catalog) do assert(not seen[e.name]);seen[e.name]=true end
for i,n in ipairs({40,25,20,10,5}) do assert(#C.pools[i]==n) end
for key,w in pairs(C.weights) do
 local sum=0;for _,x in ipairs(w) do sum=sum+x end;assert(sum==100,key)
end
local low=function(a,b)return a end
local high=function(a,b)return b end
assert(not C.roll("boss",{outbreakCards=false},low))
assert(not C.roll("normal",{outbreakCardNormal=0},low))
assert(not C.roll("normal",{},high))
assert(C.roll("boss",{},high)==100)
assert(C.roll("fast",{},low)==1)
local saved,refuse,notifications=nil,false,0
local host={storage={get=function()return saved end,set=function(_,v)if refuse then return false end;saved=v;return true end}}
local r=C.new(host,function()notifications=notifications+1 end)
assert(r:load());assert(r:drop({x=10,y=20,z=30},"boss",{},high))
assert(#r.drops==1 and not r.owned[100])
local s=C.new(host);assert(s:load() and #s.drops==1)
assert(s:collect({x=10,y=20,z=34})==0)
refuse=true;assert(r:collect({x=10,y=20,z=30})==0 and #r.drops==1 and not r.owned[100])
refuse=false;assert(r:collect({x=10,y=20,z=30})==1 and r.owned[100]==1 and #r.drops==0)
assert(not r:drop({x=0,y=0,z=0},"boss",{},high))
assert(r:drop({x=10,y=20,z=30},"boss",{},high));assert(r:collect({x=10,y=20,z=30})==1 and r.owned[100]==2)
assert(not r.toast.new and notifications==2)
local t=C.new(host);assert(t:load() and t.owned[100]==2)
assert(t:collect({x=10,y=20,z=30})==0)
local btn="down";t:input({bind=function(k)return k==btn end});assert(t.cursor==4)
btn="pagedown";t:input({bind=function(k)return k==btn end});assert(t.cursor==10)
local images={};local noop=function()end
local p={dark={},muted={},text={},accent={},panel={},selected={}}
t:draw(noop,noop,p,function(id)table.insert(images,id)end);assert(#images==0)
t.cursor=100;t:draw(noop,noop,p,function(id)table.insert(images,id)end);assert(#images==2 and images[1]=="100")
saved="FKCARD1\nC 101 1\n";local corrupt=C.new(host);assert(not corrupt:load());assert(not corrupt:drop({x=1,y=1,z=1},"boss",{},high));assert(saved=="FKCARD1\nC 101 1\n")
print("PASS Leonida Wilds: 100 distinct IDs, tier counts, configurable chances, shared persistence, rollback, duplicates, navigation and hidden/revealed art")
saved=nil
local v=C.new(host)
assert(v:drop({x=25,y=25,z=10},"boss",{},high))
buffer={create=function()return {}end,readf32=function(t)return t.x end}
local function native(name,sig,...)
 if name=="ENTITY::GET_ENTITY_COORDS" then return true,20,25,10 end
 if name=="GRAPHICS::GET_SCREEN_COORD_FROM_WORLD_COORD" then local _,_,_,a,b=...;a.x=.5;b.x=.4;return true,true end
 error(name)
end
v:tick(.31,"player",native,true);assert(#v.markers==1 and v.markers[1].d==5 and #v.drops==1)
v:tick(.31,"player",native,false);assert(#v.markers==0 and #v.drops==1)
v:tick(.31,"player",function(name)return true,25,25,10 end,true);assert(v.owned[100]==1 and #v.drops==0 and #v.markers==0)
print("PASS card tick: native coordinate tuple, marker projection, disable and 3m pickup")

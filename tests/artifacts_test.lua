local A=dofile("scripts/lib/fieldkit_artifacts.luau")
assert(#A.catalog==28 and #A.pools.L+#A.pools.M==28 and A.catalog[9].mods.run==.45)
local names={};for _,e in ipairs(A.catalog) do assert(not names[e.name] and next(e.mods));names[e.name]=true end
local function low(a,b)return a end
local function high(a,b)return b end
assert(not A.roll("hunt",{artifactDrops=false},low))
assert(not A.roll("normal",{artifactNormal=0},low))
assert(not A.roll("normal",{},high))
assert(A.roll("hunt",{artifactHunt=100},high)~=nil)
local saved,refuse=nil,false
local host={time={now=function()return 1800000000 end},storage={get=function()return saved end,set=function(_,s)if refuse then return false end;saved=s;return true end}}
local hp=50;local max=200
local function call(n,s,...)
 local h,v=...
 if n=="ENTITY::GET_ENTITY_HEALTH" then return true,hp end
 if n=="PED::GET_PED_MAX_HEALTH" then return true,max end
 if n=="ENTITY::SET_ENTITY_HEALTH" then hp=v;return true end
 if n=="ENTITY::GET_ENTITY_COORDS" then return true,10,10,10 end
 return false
end
local r=A.new(host,function()end,call);r:bind(1,true)
assert(not r:equip(9))
-- deterministic discovery of the shoe: legendary pool index 5? find it.
local j;for k,id in ipairs(A.pools.L) do if id==9 then j=k end end
local calls=0;local function shoe(a,b)calls=calls+1;if calls==1 then return 1 elseif calls==2 then return 100 else return j end end
assert(r:drop({x=10,y=10,z=10},"normal",{},shoe))
refuse=true;assert(r:collect({x=10,y=10,z=10})==0 and #r.state.drops==1)
refuse=false;assert(r:collect({x=10,y=10,z=10})==1 and r.state.owned[9]==1)
assert(r:equip(9) and r:bind(1,true).run==.45)
assert(not next(r:bind(2,true)))
assert(r:equip(9) and r:bind(2,true).run==.45)
local reload=A.new(host,function()end,call);assert(reload:bind(1,true).run==.45)
assert(reload:equip(9) and not next(reload:bind(1,true)))
assert(reload:bind(2,true).run==.45)
refuse=true;assert(not reload:equip(9) and reload:bind(2,true).run==.45);refuse=false
assert(not next(reload:bind(2,false)))
-- Insert confirmed owned ids through normal persisted ledger to exercise runtime.
local function acquire(id)
 local e=A.catalog[id];local idx;for k,v in ipairs(A.pools[e.tier]) do if v==id then idx=k end end
 local n=0;local function rng(a,b)n=n+1;if n==1 then return 1 elseif n==2 then return e.tier=="M" and 1 or 100 else return idx end end
 assert(reload:drop({x=10,y=10,z=10},"boss",{},rng));assert(reload:collect({x=10,y=10,z=10})==1);assert(reload:equip(id));reload:bind(2,true)
end
acquire(3);hp=50;reload:tick(1,"p",true,{},false);assert(hp==60)
acquire(6);hp=50;reload:kill("p");assert(hp==80)
acquire(15);hp=20;reload:tick(.5,"p",true,{},false);assert(hp==200)
local again=A.new(host,function()end,call);again:bind(2,true);hp=20;again:tick(.5,"p",true,{},false);assert(hp==20,"persisted emergency cooldown")
local images={};local p={accent={},text={},muted={},dark={},panel={},selected={}}
again.cursor=9;again:draw(function()end,function()end,p,function(id)images[#images+1]=id end)
assert(#images>=2)
saved="FKART1\nE 1 9\n";local bad=A.new(host,function()end,call);assert(not bad:load());assert(not bad:equip(9))
print("PASS artifacts: 28 distinct IDs, rarity pools, configurable odds, rollback, per-character single slot, persistence, Tomas +45%, regen, kill heal, persistent rescue cooldown, gallery and invalid ledger")

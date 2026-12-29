local F=dofile("scripts/lib/fieldkit_factions.luau")
assert(#F.defs==6 and F.defs[6].initial==-100)
for i=1,6 do
 for j=1,6 do assert(F.enemy(i,j)==F.enemy(j,i)) end
 assert(not F.enemy(i,i))
 if i<6 then assert(F.enemy(6,i)) end
end
local saved,fail,writes=nil,false,0
local warSaved=nil
local host={storage={get=function(k)if k=="fieldkit.faction_war.v1" then return warSaved end;return saved end,set=function(k,s)if fail then return false end;if k=="fieldkit.faction_war.v1" then warSaved=s else saved=s;writes=writes+1 end;return true end}}
local calls={};local killer="player";local dead={}
local function native(n,s,h)
 calls[n]=(calls[n] or 0)+1
 if n=="PED::GET_PED_SOURCE_OF_DEATH" then return true,killer end
 if n=="ENTITY::IS_ENTITY_DEAD" then return true,dead[h]==true end
 return false
end
local function new()return F.new(host,native,function()end) end
local r=new()
r:bind(1);r:tick(1,{outbreakFactions=true,outbreakFactionWar=true})
assert(r.active and r.war and r:rep(2)==-60 and r:hostile({role="human",faction=2}))
assert(not r:hostile({role="human",faction=3}))
local function rec(n,i,x,role)return {h=n,role=role or "human",faction=i,pos={x=x or 10,y=10,z=5},roll=123456} end
local a,b,c,d=rec("a",1),rec("b",3),rec("c",3),rec("d",4,100)
local z=rec("z",nil,10,"zombie")
assert(F.id(z)==6 and r:hostile(z) and r:opposed(a,z) and r:opposed(a,rec("r",2)))
local people={a,b,c,d,z}
assert(r:death(z,people,"player"))
assert(r:rep(1)==12 and r:rep(3)==27 and r:rep(4)==-20 and r:rep(6)==-100 and writes==1)
assert(not r:death(z,people,"player") and writes==1)
assert(r:death(b,people,"player") and r:rep(3)==15)
killer="npc";assert(not r:death(a,people,"player") and r:rep(1)==12)
killer="player";fail=true
assert(not r:death(rec("new",1),people,"player") and r:rep(1)==12)
fail=false;assert(r:death(rec("new2",1),people,"player") and r:rep(1)==0)
local fresh=new();fresh:bind(1);assert(fresh:rep(1)==0 and fresh:rep(3)==15)
fresh:bind(2);assert(fresh:rep(1)==10 and fresh:rep(3)==25)
fresh:bind(1);assert(fresh:rep(3)==15)
r:tick(1,{outbreakFactions=false,outbreakFactionWar=true})
assert(not r.active and not r.war and not r:hostile(rec("r",2)) and r:hostile(z))
r:tick(1,{outbreakFactions=true,outbreakFactionWar=false});assert(r.active and not r:opposed(a,rec("r",2)))
local x=rec("mil",nil);x.cop=true;r:assign(x);assert(x.faction==1 or x.faction==5)
local f=x.faction;x.pos.x=1000;r:assign(x);assert(x.faction==f)
x.role="zombie";r:assign(x);assert(F.id(x)==6 and x.faction==nil)
local seen={}
for n=-20,20 do local k=F.cell({x=n*240,y=30});seen[r:owner(k)]=true;assert(r:owner(k)==fresh:owner(k));assert(F.band(k)==F.band(k)) end
for i=1,5 do assert(seen[i],"procedural territory coverage") end
local pos={x=10,y=10,z=5};local k=F.cell(pos);local rival=r:owner(k)%5+1
local squad={rec("1",rival),rec("2",rival),rec("3",rival)}
r:observe(squad,pos);assert(r:owner(k)~=rival)
r:tick(9,{outbreakFactions=true});r:observe(squad,pos);assert(r:owner(k)~=rival)
r:tick(2,{outbreakFactions=true});r:observe(squad,pos);assert(r:owner(k)==rival)
local reload=new();reload:bind(1);assert(reload:owner(k)==rival)
r:observe({z},pos);assert(r.localCounts[6]==1 and r:owner(k)==rival)
local horde={rec("z1",nil,10,"zombie"),rec("z2",nil,12,"zombie"),rec("z3",nil,15,"zombie")}
r:observe(horde,pos);r:tick(16,{outbreakFactions=true});r:observe(horde,pos);assert(r:owner(k)==6)
local human=rec("h",nil);r:assign(human);assert(human.faction>=1 and human.faction<=5)
local emt=rec("emt",nil);emt.medical=true;r:assign(emt);assert(emt.faction==3)
local reload2=new();reload2:bind(1);assert(reload2:owner(k)==6)
r:clear();assert(not r.active and not next(r.counts) and not r.sector and r:rep(3)==15)
saved="invalid";local corrupt=new();corrupt:bind(1);corrupt:tick(4,{outbreakFactions=true})
assert(not corrupt.active and corrupt.corrupt and saved=="invalid")
print("PASS factions: six factions, locked infected hostility, symmetric rivalries, stable randomized affiliation, verified attributed kills and witness dedup, save rollback, character isolation, sustained territory capture, persistence, disable and corrupt-ledger protection")

-- Separate world diplomacy and the original version-one player/territory ledger.
saved=nil;warSaved=nil;fail=false;killer="player"
local w=new();w:bind(1)
local cfg={outbreakFactions=true,outbreakFactionWar=true}
w:tick(1,cfg)
assert(w:atWar(1,2) and w:atWar(2,3) and not w:atWar(1,3))
assert(select(2,w:relation(2,3))=="LOCKED WAR")
for i=1,5 do assert(w:atWar(i,6) and w:atWar(6,i)) end
assert(w:rep(1)==10 and w:rep(3)==25)
local old=w:relation(1,2);fail=true
assert(not w:warDeath(1,2) and w:relation(1,2)==old and warSaved==nil)
fail=false
-- A verified NPC death changes only world diplomacy, once.
killer="killer"
local victim=rec("victim",1);local assailant=rec("killer",3)
assert(w:death(victim,{victim,assailant},"player"))
assert(not w:death(victim,{victim,assailant},"player"))
assert(w:relation(1,3)==-5 and w:rep(1)==10 and saved==nil)
assert(w.diplomacy["1:3"].lossA==1)
-- A sustained contested sector escalates a previously peaceful pair.
local k
for n=-30,30 do local q=F.cell({x=n*240,y=0});if w:owner(q)==1 then k=q;break end end
assert(k)
local sx,sy=k:match("^(%-?%d+):(%-?%d+)$")
local here={x=tonumber(sx)*240+10,y=tonumber(sy)*240+10,z=5}
local rivals={}
for j=1,4 do local q=rec("crowd"..j,j<=2 and 1 or 3);q.pos=here;q.armed=true;rivals[j]=q end
for i=1,4 do w:tick(30,cfg);w:observe(rivals,here) end
assert(w:atWar(1,3) and w:relation(1,3)<=-40 and w:opposed(rec("aa",1),rec("bb",3)))
local restored=new();restored:bind(2);restored:tick(1,cfg)
assert(restored:atWar(1,3) and restored:rep(1)==10 and restored.diplomacy["1:3"].lossA==1)
-- Exhaustion creates ceasefires, not a change to permanent enemies.
for i=1,20 do w:tick(30,cfg);w:advanceWar(k,{[1]=1,[2]=1,[3]=1,[4]=1,[5]=1}) end
assert(not w:atWar(1,3) and not w:atWar(1,2) and w:atWar(2,3) and w:atWar(6,3))
assert(select(2,w:relation(2,3))=="LOCKED WAR")
-- Explicit truce blocks renewed war, even when further deaths occur.
local tr=new();tr:bind(1);tr:tick(1,cfg)
-- Three confirmed killings of formerly neutral groups create a new war.
for i=1,4 do assert(tr:warDeath(1,5)) end
assert(tr:atWar(1,5))
while tr:atWar(1,5) do assert(tr:warDeath(1,5)) end
assert(select(2,tr:relation(1,5))=="CEASEFIRE")
for i=1,10 do assert(tr:warDeath(1,5)) end
assert(not tr:atWar(1,5) and select(2,tr:relation(1,5))=="CEASEFIRE")
local unchanged=warSaved;tr:tick(300,{outbreakFactions=true,outbreakFactionWar=false});tr:advanceWar(k,{[1]=9,[5]=9})
assert(warSaved==unchanged and not tr:opposed(rec("a",2),rec("b",3)) and tr:hostile(z))
-- Shared infected threats foster alliances among peaceful human factions.
local ally=new();ally:bind(1);ally:tick(1,cfg)
for i=1,8 do ally:tick(30,cfg);ally:advanceWar(k,{[1]=1,[3]=1},3) end
assert(select(2,ally:relation(1,3))=="ALLIED")
assert(ally:atWar(2,3) and ally:atWar(1,6))
-- Corrupt diplomacy does not destroy legacy faction state or mutate the file.
warSaved="bad";local broken=new();broken:bind(1);broken:tick(5,cfg)
assert(broken.active and not broken.war and broken.warCorrupt and warSaved=="bad")
print("PASS faction warfare: diplomacy migration, symmetric persistent dynamic wars, contested sectors, confirmed casualties and deduplication, locked rivals, ceasefire, character isolation, save rollback, disable, corrupt diplomacy protection")

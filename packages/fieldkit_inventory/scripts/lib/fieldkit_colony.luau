-- FieldKit 1.8: compact character-bound expansion records. No native calls.
-- Settlement warfare is an abstract campaign, not an NPC spawn engine.
local C={}
local Farm=require("@/fieldkit_farm")
C.farm=Farm
C.fx={{"EUR",1/1.0677,.025},{"RUB",82,.07},{"CNY",7.1355/1.0677,.025}}
C.roles={"Scavenging","Settlement defense","Medical support","Reconnaissance","Supply transportation"}
C.facilities={{"Housing",8000},{"Food production",6500},{"Water supply",6500},{"Heating",5000},{"Medical care",9000},{"Radiation protection",11000},{"Training",10000},{"Fortifications",12500}}
C.prefix={"Ash","Cedar","Harbor","Iron","Hollow","Red","Pine","Silver","Coral","North","Sun","Wolf","Palm","Cinder","Stone","Willow","Cold","Black","Dawn","Salt"}
C.suffix={"Haven","Crossing","Watch","Point","Station","Landing","Camp","Outpost","Gate","Refuge"}
C.first={"Alex","Maya","Eli","Noah","Sofia","Leah","Jules","Reese","Avery","Kai","Sasha","Morgan","Riley","Nico","Dani","Sam","Iris","Milo","Tess","Eden"}
C.last={"Reed","Vega","Cole","Santos","Brooks","Kim","Hayes","Stone","Rivera","Park","Lane","Diaz","Fox","Shaw","Vale"}
C.settlerArmCost=2500
C.cap=100;C.stashLimit=2000;C.stashTypes=256;C.logLimit=10
local function int(x,a,b)return type(x)=="number" and x==math.floor(x) and x>=a and x<=b end
local function name(x)return type(x)=="string" and #x>=1 and #x<=22 and x:match("^[%w %-]+$")~=nil end
local function clone(t)local n={};for k,v in pairs(t or {}) do n[k]=type(v)=="table" and clone(v) or v end;return n end
local function count(t)local n=0;for _ in pairs(t or {})do n+=1 end;return n end
local function hash(n)return (n*48271+16807)%2147483647 end
function C.personName(id,seed)
 local h=hash(id*137+(seed or 1));return C.first[h%#C.first+1].." "..C.last[math.floor(h/20)%#C.last+1]
end
function C.siteName(i,seed)
 local h=hash(i*591+(seed or 1));return C.prefix[h%#C.prefix+1].." "..C.suffix[(math.floor(h/20)+i)%#C.suffix+1].." "..string.format("%02d",i)
end
function C.rate(i,d)
 local r=C.fx[i];if not r then return 1 end
 if d==0 then return r[2] end
 return r[2]*math.exp(r[3]*(math.sin(d*.23+i)-math.sin(i)+.45*math.sin(d*.87)))
end
function C.bank(p)return p and p.fx or {day=0,currency={0,0,0},history={}} end
function C.copy(p,n)
 for _,k in ipairs({"fx","colony","stash","stashGuns","companionProfiles"}) do if p[k] then n[k]=clone(p[k]) end end
end
function C.newColony(seed)
 local s={seed=seed or 1,step=0,food=30,water=30,happiness=75,stress=15,radiation=0,people={},sites={},levels={1,1,1,1,1,1,1,1},name="Last Light"}
 for i=1,5 do s.people[i]={level=1,role=(i-1)%5+1,armed=false,left=0} end
 -- 40 sites, four per district; military has the smallest population and
 -- strongest per-unit strength; infected are numerous, weak and infectious.
 for i=1,40 do
  local f=(i*7+math.floor((i-1)/4))%6+1
  s.sites[i]={owner=f,pop=f==1 and 16+i%8 or f==6 and 85+i%26 or 30+i%20}
 end
 return s
end
function C.profile(p,id)
 local a=p and p.companionProfiles and p.companionProfiles[id]
 return a or {loyalty=50,morale=75,role=(id-1)%5+1,skill=0,injury=0,arms=0,missions=0}
end
function C.canProfile(p,id)
 return p.companionProfiles and p.companionProfiles[id]~=nil or count(p.companionProfiles)<200
end
function C.encode(p,lines)
 local f=p.fx
 if f then
  lines[#lines+1]=string.format("X8F,%d,%d,%d,%d,%d",f.date or 0,f.day,f.currency[1],f.currency[2],f.currency[3])
  for i,a in ipairs(f.history) do lines[#lines+1]=string.format("X8H,%d,%d,%d,%d,%d",i,a.kind,a.amount,a.currency,a.day) end
  if f.pending then local a=f.pending;lines[#lines+1]=string.format("X8T,%d,%d,%d,%d,%d,%d,%d,%d",a.kind,a.amount,a.currency,a.units,a.wallet,a.bank,a.dw,a.db) end
 end
 local s=p.colony
 if s then
  lines[#lines+1]=string.format("X8C,%d,%d,%d,%d,%d,%d,%d,%s",s.seed,s.step,s.food,s.water,s.happiness,s.stress,s.radiation,s.name)
  lines[#lines+1]="X8U,"..table.concat(s.levels,",")
  for i,a in ipairs(s.people) do lines[#lines+1]=string.format("X8P,%d,%d,%d,%d,%d,%s",i,a.level,a.role,a.armed and 1 or 0,a.left,a.name or "-") end
  for i,a in ipairs(s.sites) do lines[#lines+1]=string.format("X8W,%d,%d,%d",i,a.owner,a.pop) end
  Farm.encode(s,lines)
  local q=s.campaign
  if q then
   lines[#lines+1]=string.format("X8J,%d,%d,%d,%d",q.wins,q.failures,q.lost,q.last)
   for i=1,40 do if q.claimed[i] then lines[#lines+1]=string.format("X8K,%d,%d",i,q.claimed[i]) end end
   for i=1,#s.people do if q.injured[i] then lines[#lines+1]=string.format("X8N,%d,%d",i,q.injured[i]) end end
  end
 end
 for k,v in pairs(p.stash or {}) do lines[#lines+1]="X8S,"..k..","..v end
 for h in pairs(p.stashGuns or {}) do lines[#lines+1]=string.format("X8G,%08X",h) end
 for id,a in pairs(p.companionProfiles or {}) do
  lines[#lines+1]=string.format("X8A,%d,%d,%d,%d,%d,%d,%d,%d,%s",id,a.loyalty,a.morale,a.role,a.skill,a.injury,a.arms,a.missions,a.name or "-")
 end
end
local function nums(line,pattern)
 local v={line:match(pattern)};for i,n in ipairs(v) do v[i]=tonumber(n) end;return table.unpack(v)
end
function C.decode(p,line,B)
 local code=line:sub(1,4)
 if code=="X8F," then
  local a,b,c,d,e=nums(line,"^X8F,(%d+),(%d+),(%d+),(%d+),(%d+)$")
  if p.fx or not int(a,0,5000000) or not int(b,0,5000000) or not int(c,0,1e14) or not int(d,0,1e14) or not int(e,0,1e14) then return false end
  p.fx={date=a,day=b,currency={c,d,e},history={}};return true
 elseif code=="X8H," then
  local i,k,a,c,d=nums(line,"^X8H,(%d+),(%d+),(%d+),(%d+),(%d+)$")
  if not p.fx or not int(i,1,C.logLimit) or i~=#p.fx.history+1 or not int(k,1,4) or not int(a,1,2147483647) or not int(c,0,3) or not int(d,0,5000000) or (k>=3)~=(c>0) then return false end
  p.fx.history[i]={kind=k,amount=a,currency=c,day=d};return true
 elseif code=="X8T," then
  local k,a,c,u,w,b,dw,db=nums(line,"^X8T,(%d+),(%d+),(%d+),(%d+),(%d+),(%d+),(%-?%d+),(%-?%d+)$")
  if not p.fx or p.fx.pending or not int(k,1,4) or not int(a,1,2147483647) or not int(c,0,3) or not int(u,0,1e14) or not int(w,0,2147483647) or not int(b,0,2147483647) or not int(dw,-2147483647,2147483647) or not int(db,-2147483647,2147483647) then return false end
  if (k==1 and (dw~=-a or db~=a or c~=0 or u~=0)) or (k==2 and (dw~=a or db~=-a or c~=0 or u~=0)) or (k>=3 and (c==0 or u<1 or dw~=0 or db~=(k==3 and -a or a))) or not int(w+dw,0,2147483647) or not int(b+db,0,2147483647) then return false end
  p.fx.pending={kind=k,amount=a,currency=c,units=u,wallet=w,bank=b,dw=dw,db=db};return true
 elseif code=="X8C," then
  local a,b,c,d,e,f,g,n=line:match("^X8C,(%d+),(%d+),(%d+),(%d+),(%d+),(%d+),(%d+),(.+)$")
  a,b,c,d,e,f,g=tonumber(a),tonumber(b),tonumber(c),tonumber(d),tonumber(e),tonumber(f),tonumber(g)
  if p.colony or not int(a,1,2147483646) or not int(b,0,100000000) or not int(c,0,100000) or not int(d,0,100000) or not int(e,0,100) or not int(f,0,100) or not int(g,0,100) or not name(n) then return false end
  p.colony={seed=a,step=b,food=c,water=d,happiness=e,stress=f,radiation=g,name=n,levels={},people={},sites={}};return true
 elseif code=="X8U," then
  if not p.colony or #p.colony.levels>0 then return false end
  local a={nums(line,"^X8U,(%d+),(%d+),(%d+),(%d+),(%d+),(%d+),(%d+),(%d+)$")}
  if #a~=8 then return false end
  for _,v in ipairs(a) do if not int(v,1,10) then return false end end;p.colony.levels=a;return true
 elseif code=="X8P," then
  local i,l,r,a,t,n=line:match("^X8P,(%d+),(%d+),(%d+),([01]),(%d+),(.+)$");i,l,r,a,t=tonumber(i),tonumber(l),tonumber(r),tonumber(a),tonumber(t)
  if not p.colony or not int(i,1,C.cap) or i~=#p.colony.people+1 or not int(l,1,1000) or not C.roles[r] or not int(t,0,20) or (n~="-" and not name(n)) then return false end
  p.colony.people[i]={level=l,role=r,armed=a==1,left=t,name=n~="-" and n or nil};return true
 elseif code=="X8W," then
  local i,f,n=nums(line,"^X8W,(%d+),(%d+),(%d+)$")
  if not p.colony or not int(i,1,40) or i~=#p.colony.sites+1 or not int(f,1,7) or not int(n,1,300) then return false end
  p.colony.sites[i]={owner=f,pop=n};return true
 elseif code=="X8Y," or code=="X8Z," then
  return Farm.decode(p.colony,line)
 elseif code=="X8J," then
  local w,f,l,r=nums(line,"^X8J,(%d+),(%d+),(%d+),(%d+)$")
  if not p.colony or p.colony.campaign or not int(w,0,100000000) or not int(f,0,100000000) or not int(l,0,100000000) or not int(r,0,3) then return false end
  p.colony.campaign={wins=w,failures=f,lost=l,last=r,claimed={},injured={}};return true
 elseif code=="X8K," or code=="X8N," then
  local q=p.colony and p.colony.campaign;if not q then return false end
  local i,v=nums(line,code=="X8K," and "^X8K,(%d+),(%d+)$" or "^X8N,(%d+),(%d+)$")
  local t=code=="X8K," and q.claimed or q.injured
  if not int(i,1,code=="X8K," and 40 or #p.colony.people) or not int(v,code=="X8K," and 0 or 1,code=="X8K," and 6 or 12) or t[i] then return false end
  t[i]=v;return true
 elseif code=="X8S," then
  local k,n=line:match("^X8S,([%w_]+),(%d+)$");n=tonumber(n)
  if not k or not int(n,1,C.stashLimit) or not (B.byId[k] or (k:match("^a%x%x%x%x%x%x%x%x$") and B.validHash(tonumber(k:sub(2),16)))) then return false end
  p.stash=p.stash or {};if p.stash[k] or count(p.stash)>=C.stashTypes then return false end;p.stash[k]=n;return true
 elseif code=="X8G," then
  local hex=line:match("^X8G,(%x%x%x%x%x%x%x%x)$");local h=hex and tonumber(hex,16)
  if not B.validHash(h) then return false end;p.stashGuns=p.stashGuns or {};if p.stashGuns[h] then return false end;p.stashGuns[h]=true;return true
 elseif code=="X8A," then
  local i,l,m,r,s,j,a,q,n=line:match("^X8A,(%d+),(%d+),(%d+),(%d+),(%d+),(%d+),(%d+),(%d+),(.+)$")
  i,l,m,r,s,j,a,q=tonumber(i),tonumber(l),tonumber(m),tonumber(r),tonumber(s),tonumber(j),tonumber(a),tonumber(q)
  if not int(i,1,1000000000) or not int(l,0,100) or not int(m,0,100) or not C.roles[r] or not int(s,0,100) or not int(j,0,100) or not int(a,0,1) or not int(q,0,1000000) or (n~="-" and not name(n)) then return false end
  p.companionProfiles=p.companionProfiles or {};if p.companionProfiles[i] or count(p.companionProfiles)>=200 then return false end
  p.companionProfiles[i]={loyalty=l,morale=m,role=r,skill=s,injury=j,arms=a,missions=q,name=n~="-" and n or nil};return true
 end
 return false
end
function C.valid(p)
 if count(p.companionProfiles)>200 or count(p.stash)>C.stashTypes then return false end
 local f=p.fx
 if f and f.pending and f.pending.kind>=3 then local a=f.pending;local after=f.currency[a.currency]+(a.kind==3 and a.units or -a.units);if not int(after,0,1e14) then return false end end
 local s=p.colony
 if s and (#s.people<5 or #s.people>C.cap or #s.levels~=8 or #s.sites~=40 or not Farm.valid(s) or not C.campaignValid(s)) then return false end
 for h in pairs(p.stashGuns or {}) do if not p.weaponLoot[h] or p.weaponLoot[h].state~="s" then return false end end
 return true
end
function C.stashMove(B,p,kind,id,amount,deposit)
 if not p or p.pending or not int(amount,1,500) then return end
 local n=B.copy(p);n.stash=n.stash or {}
 if kind=="gun" then
  local g=p.weaponLoot[id];if not g or g.state~="s" or amount~=1 then return end
  n.stashGuns=n.stashGuns or {}
  if deposit==(n.stashGuns[id]==true) then return end
  n.stashGuns[id]=deposit and true or nil
 else
  local k=kind=="ammo" and string.format("a%08X",id) or id
  local have=n.stash[k] or 0
  if deposit then
   if have+amount>C.stashLimit or (have==0 and count(n.stash)>=C.stashTypes) or not B.take(n,kind,id,amount) then return end
   n.stash[k]=have+amount
  else
   if have<amount or not B.add(n,kind,id,amount) then return end
   n.stash[k]=have>amount and have-amount or nil
  end
 end
 return n
end
-- Settlement equipment is a persistent campaign flag, not a player weapon item.
-- Shared action order keeps the row, detail panel and controller input in sync.
function C.settlerActions(a,injured)
 if not a or a.left>0 or injured then return {} end
 if a.armed then
  if a.level>=1000 then return {"role"} end
  return {"train","role"}
 end
 return {"buy","cache","role"}
end
function C.settlerTraining(a)
 local n=math.min(10,1000-a.level)
 return n,n*(1000+a.level*25)
end
function C.strength(s)
 local a,d=0,0
 for i,p in ipairs(s.people) do if p.left==0 and not C.injured(s,i) then
  a+=math.floor((p.armed and 10 or 2)*(1+p.level/20)*(p.role==2 and 1.5 or 1));d+=math.floor((p.armed and 8 or 3)*(1+p.level/25))
 end end
 return math.floor(a*(1+s.levels[7]*.12)*(0.5+s.happiness/200)),math.floor(d*(1+s.levels[8]*.25))
end
local factors={20,4,3,4,6,1.6}
function C.sitePower(a)return math.floor(a.pop*(factors[a.owner] or 4)) end
function C.neighbors(i,j,districts)
 local x,y=(i-1)%4,math.floor((i-1)/4)
 local u,v=(j-1)%4,math.floor((j-1)/4)
 if not districts then return math.abs(x-u)+math.abs(y-v)==1 end
 if y==v then return math.abs(x%2-u%2)+math.abs(math.floor(x/2)-math.floor(u/2))==1 end
 for _,other in ipairs(districts[y+1][6]) do if other==v+1 and x==u then return true end end
 return false
end
-- Character-bound bounded campaign; no extra files, actors or native hooks.
function C.campaign(s)
 return s.campaign or {wins=0,failures=0,lost=0,last=0,claimed={},injured={}}
end
function C.campaignValid(s)
 if not s.campaign then return true end
 local q=s.campaign
 if type(q)~="table" or not int(q.wins,0,100000000) or not int(q.failures,0,100000000) or not int(q.lost,0,100000000) or not int(q.last,0,3) or type(q.claimed)~="table" or type(q.injured)~="table" then return false end
 for i,v in pairs(q.claimed) do if not int(i,1,40) or not int(v,0,6) then return false end end
 for i,v in pairs(q.injured) do if not int(i,1,#s.people) or not int(v,1,12) or s.people[i].left>0 then return false end end
 return true
end
function C.injured(s,i)return s.campaign and s.campaign.injured[i] end
function C.capacity(s)return math.min(C.cap,s.levels[1]*10) end
function C.hirePrice(s)return 1500+150*math.max(0,#s.people-5) end
function C.hire(s)
 if #s.people>=C.capacity(s) then return false end
 local i=#s.people+1;s.people[i]={level=1,role=hash(s.seed+i*59)%5+1,armed=false,left=0};return true
end
function C.holdings(s,faction)
 local held=0;local q=C.campaign(s)
 for i,a in ipairs(s.sites) do if a.owner==7 and (not faction or q.claimed[i]==faction) then held+=1 end end
 return held
end
-- Same distributed home defense used by the campaign resolver and territory UI.
function C.siteDefense(s,i)
 local a=s.sites[i];if not a then return 0 end
 local defense=C.sitePower(a)
 if a.owner==7 then local _,d=C.strength(s);defense+=math.floor(d/math.max(1,C.holdings(s))) end
 return defense
end
function C.income(s,standing)
 local food,water=0,0;local q=C.campaign(s)
 for i,a in ipairs(s.sites) do if a.owner==7 then
  local ally=q.claimed[i] and q.claimed[i]>0 and standing and standing(q.claimed[i])>=40
  food+=(ally and 4 or 2);water+=(ally and 4 or 2)
 end end
 return food,water
end
function C.claimQuote(s,i,standing)
 local a=s.sites[i];if not a or a.owner==7 then return end
 local q=C.campaign(s);local attack=C.strength(s);local defense=C.siteDefense(s,i)
 local rep=a.owner==6 and -100 or math.clamp(type(standing)=="number" and standing==standing and standing or 0,-100,100)
 local odds=attack<=0 and 0 or math.clamp(math.floor(100*attack/math.max(1,attack+defense)+rep*.22+(rep>=40 and 20 or 0)),5,95)
 local first=not q.claimed[i]
 return {index=i,seed=s.seed,owner=a.owner,pop=a.pop,attack=attack,defense=defense,rep=rep,odds=odds,wins=q.wins,failures=q.failures,
  food=first and (12+math.floor(a.pop/3)) or 0,water=first and (12+math.floor(a.pop/4)) or 0,
  risk=math.min(12,3+math.floor(defense/100))}
end
local function wound(s,q,turns)
 for i,p in ipairs(s.people) do if p.left==0 and not q.injured[i] then
  q.injured[i]=turns;return
 end end
end
function C.claim(s,i,standing)
 local v=C.claimQuote(s,i,standing);if not v or v.attack<=0 then return nil end
 local q=C.campaign(s);s.campaign=q
 -- Replaying a failed write cannot reroll the outcome.
 local roll=hash((s.seed+i*29173+q.wins*7919+q.failures*31337)%2147483647)%100+1
 if roll<=v.odds then
  q.wins=math.min(100000000,q.wins+1);q.last=1
  q.claimed[i]=q.claimed[i] or v.owner
  local a=s.sites[i];a.owner=7;a.pop=math.max(1,math.floor(a.pop*.65))
  s.food=math.min(100000,s.food+v.food);s.water=math.min(100000,s.water+v.water)
  s.happiness=math.min(100,s.happiness+5);s.stress=math.min(100,s.stress+3)
  return true
 end
 q.failures=math.min(100000000,q.failures+1);q.last=2
 s.food=math.max(0,s.food-5);s.water=math.max(0,s.water-5)
 s.happiness=math.max(0,s.happiness-5);s.stress=math.min(100,s.stress+10)
 wound(s,q,v.risk);return false
end
function C.territoryLost(s,i)
 if not s.sites[i] or s.sites[i].owner~=7 then return false end
 local q=C.campaign(s);s.campaign=q;q.claimed[i]=q.claimed[i] or 0;q.lost=math.min(100000000,q.lost+1);q.last=3
 s.food=math.max(0,s.food-3);s.water=math.max(0,s.water-3);s.happiness=math.max(0,s.happiness-4);s.stress=math.min(100,s.stress+8)
 wound(s,q,4);return true
end
function C.nextStep(s)
 -- Keep rare saturated legacy counters from freezing the simulation.
 return s.step>=100000000 and 1 or s.step+1
end
function C.advance(s,war,atWar,rad,powered,boost,districts,standing)
 s.step=C.nextStep(s)
 if s.campaign then
  for i,v in pairs(s.campaign.injured) do
   local left=v-(powered and s.levels[5]>=3 and 2 or 1)
   s.campaign.injured[i]=left>0 and left or nil
  end
 end
 if s.step%6==0 then
  local f,w=C.income(s,standing);s.food=math.min(100000,s.food+f);s.water=math.min(100000,s.water+w)
 end
 local pop=#s.people;local present=0
 for _,p in ipairs(s.people) do
  if p.left>0 then
   p.left-=1
   if p.left==0 then
    local yield=3+math.floor(p.level/20)
    if p.role==1 or p.role==5 then s.food=math.min(100000,s.food+yield);s.water=math.min(100000,s.water+yield)
    elseif p.role==3 then s.stress=math.max(0,s.stress-5);s.water=math.min(100000,s.water+yield)
    elseif p.role==4 then s.happiness=math.min(100,s.happiness+3);s.food=math.min(100000,s.food+yield)
    else s.stress=math.max(0,s.stress-3);s.food=math.min(100000,s.food+yield) end
   end
  else present+=1 end
 end
 local food=math.ceil(present/5);local water=math.ceil(present/5)
 s.food=math.clamp(s.food+(powered and s.levels[2]+(boost or 0) or 0)-food,0,100000)
 s.water=math.clamp(s.water+(powered and s.levels[3]+(boost or 0) or 0)-water,0,100000)
 local ok=s.food>0 and s.water>0 and pop<=s.levels[1]*10
 s.radiation=math.clamp(s.radiation+(rad and math.max(0,5-s.levels[6]) or -2)-(powered and s.levels[6] or 0),0,100)
 s.happiness=math.clamp(s.happiness+(ok and 2 or -4)+(powered and math.floor(s.levels[4]/2) or -1)-math.floor(s.radiation/25),0,100)
 s.stress=math.clamp(s.stress+(ok and -2 or 4)+math.floor(s.radiation/20)-(powered and s.levels[5] or 0),0,100)
 if s.step%6==0 and ok and s.happiness>=50 and pop<math.min(C.cap,s.levels[1]*10) then s.people[pop+1]={level=1,role=hash(s.seed+s.step)%5+1,armed=false,left=0} end
 if war then
  -- one deterministic neighbor attack per tick, honoring the real diplomacy ledger
  local i=hash(s.seed+s.step*71)%40+1;local a=s.sites[i]
  local j0=hash(s.seed+s.step*131)%40+1
  for k=0,39 do
   local j=(j0+k-1)%40+1;local b=s.sites[j]
   if C.neighbors(i,j,districts) and a.owner~=b.owner and a.owner~=7 and (a.owner==6 or b.owner==6 or atWar(a.owner,b.owner)) then
    local defense=C.siteDefense(s,j)
    if C.sitePower(a)>defense*1.08 then
     local loss=math.max(1,math.floor(b.pop*.15))
     if b.owner==7 then C.territoryLost(s,j) end
     a.pop=math.max(1,a.pop-math.ceil(loss*.4));b.owner=a.owner
     b.pop=math.clamp(a.owner==6 and math.floor(b.pop*.75)+10 or math.floor(a.pop*.35),1,300)
    else
     b.pop=math.max(1,b.pop-math.max(1,math.floor(a.pop*.045)))
     a.pop=math.max(1,a.pop-math.max(1,math.floor(b.pop*.04)))
     if a.owner==6 then a.pop=math.min(300,a.pop+math.floor(b.pop*.045)) end
    end
    break
   end
  end
 end
end
return C

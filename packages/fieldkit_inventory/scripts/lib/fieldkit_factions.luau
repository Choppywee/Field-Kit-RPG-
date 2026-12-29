-- Original survivor factions. One ledger, one Outbreak scan/AI coordinator.
-- Cells are procedural territories, not asserted map district names.
local F={}
F.defs={
 {name="The Remnants",short="REMNANTS",color={.40,.69,.96,1},initial=10,desc="Military remnants and law enforcement.",rivals={2,4}},
 {name="The Forsaken",short="FORSAKEN",color={.96,.48,.26,1},initial=-60,desc="Raider crews and armed criminals.",rivals={1,3,5}},
 {name="The Sanctuary",short="SANCTUARY",color={.51,.89,.66,1},initial=25,desc="Civilian survivors and medical volunteers.",rivals={2}},
 {name="The Ascended",short="ASCENDED",color={.74,.51,.94,1},initial=-20,desc="Human devotees of the LAZARUS infection.",rivals={1,5}},
 {name="The Black Division",short="BLACK DIV.",color={.92,.79,.43,1},initial=-5,desc="Research personnel and surviving security.",rivals={2,4}},
 {name="The Infected",short="INFECTED",color={.96,.28,.35,1},initial=-100,desc="LAZARUS infected. Permanently hostile.",rivals={1,2,3,4,5}},
}
local KEY="fieldkit.factions.v1"
local CELL=240
local function finite(v)return type(v)=="number" and v==v and math.abs(v)<1000000 end
local function cell(p)
 if not p or not finite(p.x) or not finite(p.y) then return end
 return math.floor(p.x/CELL)..":"..math.floor(p.y/CELL)
end
F.cell=cell
local function hash(s)
 local n=5381
 for i=1,#s do n=(n*33+s:byte(i))%2147483647 end
 return n
end
local function sq(a,b) return (a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2 end
local function copy(t)local n={};for k,v in pairs(t) do n[k]=v end;return n end
local function validChar(n)return type(n)=="number" and n>=0 and n<=4294967295 and n%1==0 end
local function read(s)
 local t={rep={},zones={}}
 if s==nil then return t end
 if type(s)~="string" or #s>18000 or s:sub(1,7)~="FKFAC1\n" then return end
 local count=0
 for l in s:sub(8):gmatch("[^\n]+") do
  local c,id,v=l:match("^R (%d+) (%d+) (%-?%d+)$")
  if c then
   c,id,v=tonumber(c),tonumber(id),tonumber(v)
   if not validChar(c) or id<1 or id>5 or v<-100 or v>100 then return end
   t.rep[c]=t.rep[c] or {}
   if t.rep[c][id]~=nil then return end
   t.rep[c][id]=v
  else
   local x,y,f=l:match("^T (%-?%d+):(%-?%d+) (%d+)$")
   if not x or math.abs(tonumber(x))>4167 or math.abs(tonumber(y))>4167 then return end
   f=tonumber(f);local k=x..":"..y
   count=count+1
   if f<1 or f>6 or t.zones[k] or count>256 then return end
   t.zones[k]=f
  end
 end
 return t
end
local function encode(t)
 local l={}
 for c,rows in pairs(t.rep) do for id,v in pairs(rows) do l[#l+1]=string.format("R %d %d %d",c,id,v) end end
 for k,v in pairs(t.zones) do l[#l+1]="T "..k.." "..v end
 table.sort(l)
 return "FKFAC1\n"..table.concat(l,"\n").."\n"
end
function F.id(rec)return rec and (rec.role=="zombie" and 6 or rec.faction) end
function F.enemy(a,b)
 if not F.defs[a] or not F.defs[b] or a==b then return false end
 if a==6 or b==6 then return true end
 for _,i in ipairs(F.defs[a].rivals) do if i==b then return true end end
 return false
end
local WAR_KEY="fieldkit.faction_war.v1"
-- World diplomacy is deliberately separate from per-character standing and the
-- legacy territory ledger. Older releases still read their original data.
local START_WAR,END_WAR,INTERVAL=-40,-15,30
local function pair(a,b)
 if type(a)~="number" or type(b)~="number" or a%1~=0 or b%1~=0 or a<1 or b<1 or a>5 or b>5 or a==b then return end
 if a>b then a,b=b,a end
 return a..":"..b,a,b
end
local function locked(a,b)return pair(a,b)=="2:3" end
local function defaults()
 local t={}
 for a=1,4 do for b=a+1,5 do
  local hostile=F.enemy(a,b)
  t[pair(a,b)]={score=locked(a,b) and -100 or hostile and -65 or 10,war=hostile,lossA=0,lossB=0,truce=0}
 end end
 return t
end
local function readWar(s)
 if s==nil then return defaults() end
 if type(s)~="string" or #s>2048 or s:sub(1,7)~="FKWAR1\n" then return end
 local t={};local n=0
 for l in s:sub(8):gmatch("[^\n]+") do
  local a,b,v,w,la,lb,tr=l:match("^W (%d+) (%d+) (%-?%d+) ([01]) (%d+) (%d+) (%d+)$")
  if not a then return end
  a,b,v,w,la,lb,tr=tonumber(a),tonumber(b),tonumber(v),tonumber(w),tonumber(la),tonumber(lb),tonumber(tr)
  local k=pair(a,b)
  if not k or a>=b or t[k] or v<-100 or v>100 or la>999999 or lb>999999 or tr>4 or (w==1 and (v>=END_WAR or tr~=0)) or (w==0 and tr==0 and v<=START_WAR) then return end
  t[k]={score=v,war=w==1,lossA=la,lossB=lb,truce=tr};n=n+1
 end
 if n~=10 then return end
 local fixed=t["2:3"];fixed.score=-100;fixed.war=true;fixed.truce=0
 return t
end
local function encodeWar(t)
 local lines={}
 for a=1,4 do for b=a+1,5 do
  local r=t[pair(a,b)]
  lines[#lines+1]=string.format("W %d %d %d %d %d %d %d",a,b,r.score,r.war and 1 or 0,r.lossA,r.lossB,r.truce)
 end end
 return "FKWAR1\n"..table.concat(lines,"\n").."\n"
end
local function evolve(r,delta)
 r.score=math.max(-100,math.min(100,r.score+delta))
 if r.war and r.score>=END_WAR then r.war=false;r.truce=4
 elseif not r.war and r.truce==0 and r.score<=START_WAR then r.war=true end
end
local bands={"Outpost","Enclave","Watch","Hold","Cell","Company","Camp","Station"}
function F.band(k)return bands[hash("band:"..k)%#bands+1].." "..string.format("%03d",hash(k)%1000) end
function F.standing(v)
 if v<=-40 then return "HOSTILE" elseif v<0 then return "WARY" elseif v<40 then return "NEUTRAL" else return "ALLIED" end
end
function F.new(host,call,log)
 local r={ready=false,state={rep={},zones={}},clock=0,nextLoad=0,active=false,war=false,index=1,counts={},localCounts={},notice=nil,diplomacy=defaults(),warReady=false,warNextLoad=0,warAt=0}
 function r:load()
  if self.ready then return true end
  if self.clock<self.nextLoad or not host.storage then return false end
  self.nextLoad=self.clock+3
  local ok,s=pcall(host.storage.get,KEY);if not ok then return false end
  local t=read(s)
  if not t then if not self.corrupt then log("Factions: invalid ledger; preserved without overwriting") end;self.corrupt=true;return false end
  self.ready=true;self.corrupt=false;self.state=t;return true
 end
 function r:commit(t)
  if not self.ready then return false end
  local ok,w=pcall(host.storage.set,KEY,encode(t))
  if not ok or w~=true then return false end
  self.state=t;return true
 end
 function r:loadWar()
  if self.warReady then return true end
  if self.clock<self.warNextLoad or not host.storage then return false end
  self.warNextLoad=self.clock+3
  local ok,s=pcall(host.storage.get,WAR_KEY);if not ok then return false end
  local t=readWar(s)
  if not t then
   if not self.warCorrupt then log("Faction warfare: invalid diplomacy ledger; preserved, warfare suspended") end
   self.warCorrupt=true;return false
  end
  self.diplomacy=t;self.warReady=true;self.warCorrupt=false;return true
 end
 function r:commitWar(t)
  if not self.warReady then return false end
  local ok,w=pcall(host.storage.set,WAR_KEY,encodeWar(t))
  if not ok or w~=true then return false end
  local notices={}
  for a=1,4 do for b=a+1,5 do
   local k=pair(a,b)
   if t[k].war~=self.diplomacy[k].war then notices[#notices+1]=F.defs[a].short.." / "..F.defs[b].short..(t[k].war and " — WAR DECLARED" or " — CEASEFIRE") end
  end end
  self.diplomacy=t
  if #notices>0 then
   self.warNotice=notices[1]..(#notices>1 and (" (+"..(#notices-1).." changes)") or "")
   self.warNoticeUntil=self.clock+12
   log("Faction warfare: "..table.concat(notices,"; "))
  end
  return true
 end
 function r:relation(a,b)
  if F.defs[a] and F.defs[b] and a~=b and (a==6 or b==6) then return -100,"PERMANENT ENEMY",true end
  local k=pair(a,b);local v=k and self.diplomacy[k]
  if not v then return 0,"—",false end
  return v.score,locked(a,b) and "LOCKED WAR" or v.war and "AT WAR" or v.truce>0 and "CEASEFIRE" or v.score<0 and "TENSE" or v.score>=40 and "ALLIED" or "NEUTRAL",v.war
 end
 function r:atWar(a,b)
  local _,_,war=self:relation(a,b);return war
 end
 function r:advanceWar(k,armed,infected)
  if not self.war or self.clock<self.warAt then return end
  self.warAt=self.clock+INTERVAL
  local t=copy(self.diplomacy);local changed=false
  local owner=self:owner(k)
  for a=1,4 do for b=a+1,5 do
   local k2=pair(a,b);local old=t[k2];local v=copy(old)
   if locked(a,b) then
    -- The Forsaken and Sanctuary never negotiate a ceasefire.
   elseif old.war then
    -- Exhaustion only advances where both armed sides actually coexist.
    if (armed[a] or 0)>0 and (armed[b] or 0)>0 then evolve(v,5) end
   elseif old.truce>0 then
    v.truce=old.truce-1
    evolve(v,5)
   elseif (infected or 0)>=3 and (armed[a] or 0)>=1 and (armed[b] or 0)>=1 then
    -- A shared infected threat improves peaceful inter-faction relations.
    -- It does not override existing wars or protected permanent rivalries.
    evolve(v,5)
   elseif (owner==a or owner==b) and (armed[a] or 0)>=2 and (armed[b] or 0)>=2 then
    -- Two competing armed groups contest a claimed sector. Tension builds
    -- slowly enough to avoid a declaration on a single streamed snapshot.
    evolve(v,-10)
   end
   if v.score~=old.score or v.war~=old.war or v.truce~=old.truce then t[k2]=v;changed=true end
  end end
  if changed then self:commitWar(t) end
 end
 function r:warDeath(victim,killer)
  if not self.war then return false end
  local k,a=pair(victim,killer);if not k then return false end
  local t=copy(self.diplomacy);local v=copy(t[k]);t[k]=v
  local field=victim==a and "lossA" or "lossB"
  v[field]=math.min(999999,v[field]+1)
  -- Verified fatalities destabilize peace and exhaust existing wars. Truces
  -- cannot be bypassed by repeated attacks during the cooling-off period.
  if not locked(victim,killer) then evolve(v,v.war and 3 or (v.truce>0 and 0 or -15)) end
  return self:commitWar(t)
 end
 function r:bind(c)
  if self.character~=c then self:clear();self.colony=nil;self.notice=nil end
  self.character=validChar(c) and c or nil
  if self.character then self:load();self:loadWar() end
 end
 function r:clear()
  self.active=false;self.war=false;self.warAt=self.clock+INTERVAL;self.counts={};self.localCounts={};self.sector=nil;self.candidate=nil;self.candidateSince=nil
 end
 function r:tick(dt,cfg)
  self.clock=self.clock+dt
  if self.character then self:load() end
  self.active=cfg.outbreakFactions==true and self.character~=nil and self.ready
  local wasWar=self.war
  self.war=self.active and cfg.outbreakFactionWar==true and self:loadWar()
  if self.war and not wasWar then self.warAt=self.clock+INTERVAL end
  if not self.active then self.counts={};self.localCounts={};self.sector=nil;self.candidate=nil end
 end
 function r:rep(id)
  if id==6 then return -100 end
  local row=self.state.rep[self.character]
  return row and row[id] or F.defs[id].initial
 end
 function r:hostile(rec)
  local id=F.id(rec)
  return id==6 or (self.active and id~=nil and self:rep(id)<=-40)
 end
 function r:opposed(a,b)
  return self.war and self:atWar(F.id(a),F.id(b))
 end
 function r:owner(k)
  if not k then return nil end
  return self.state.zones[k] or hash("Leonida:"..k)%5+1
 end
 function r:assign(rec)
  if rec.role~="human" then if rec.faction then rec.factionDeath=nil end;rec.faction=nil;return end
  if not self.active or rec.faction then return end
  local owner=self:owner(cell(rec.pos));if owner==6 then owner=nil end
  local roll=rec.roll%100
  if rec.medical then rec.faction=3
  elseif rec.military or rec.cop then rec.faction=roll<82 and 1 or 5
  elseif rec.armed then
   if owner~=3 and owner and roll<42 then rec.faction=owner
   else rec.faction=({2,2,4,5,1})[math.floor(rec.roll/100)%5+1] end
  else
   if owner and roll<55 then rec.faction=owner
   else rec.faction=({3,3,3,4,2,5,1})[math.floor(rec.roll/100)%7+1] end
  end
 end
 function r:observe(rows,p)
  if not self.active then return end
  local k=cell(p);if not k then return end
  local count,localCount,armed={},{},{}
  for _,rec in ipairs(rows) do
   self:assign(rec)
   local id=F.id(rec)
   if id then
    count[id]=(count[id] or 0)+1
    if cell(rec.pos)==k then
     localCount[id]=(localCount[id] or 0)+1
     if id<6 and (rec.armed or rec.cop or rec.military) and rec.inside~=true then armed[id]=(armed[id] or 0)+1 end
    end
   end
  end
  self.counts=count;self.localCounts=localCount
  if self.sector~=k then self.sector=k;self.candidate=nil end
  self:advanceWar(k,armed,localCount[6])
  -- Contested territories change only after a sustained local majority.
  -- Infected control never makes a human actor infected or allied.
  local leader,total,best=nil,0,0
  for i=1,6 do local n=localCount[i] or 0;total=total+n;if n>best then leader,best=i,n end end
  if not leader or best<3 or best*2<=total or leader==self:owner(k) then self.candidate=nil;return end
  if self.war and not self:atWar(leader,self:owner(k)) then self.candidate=nil;return end
  if self.candidate~=leader then self.candidate=leader;self.candidateSince=self.clock;return end
  if self.clock-self.candidateSince<10 or self.clock<(self.nextCapture or 0) then return end
  self.nextCapture=self.clock+15
  local z=copy(self.state.zones);local n=0;for _ in pairs(z) do n=n+1 end
  -- A bounded ledger, no arbitrary eviction of completed capture history.
  if not z[k] and n>=256 then return end
  z[k]=leader
  if self:commit({rep=self.state.rep,zones=z}) then self.candidate=nil;self.notice="Territory claimed by "..F.defs[leader].name;self.noticeUntil=self.clock+8 end
 end
 function r:death(rec,rows,player,eligible)
  if not self.active or not rec or rec.factionDeath then return false end
  rec.factionDeath=true -- one event per observed actor life, not per scan
  local id=F.id(rec);if not id then return false end
  local ok,killer=call("PED::GET_PED_SOURCE_OF_DEATH","h->h",rec.h)
  if not ok then return false end
  if killer~=player then
   if self.war and id<6 then
    for _,w in ipairs(rows) do
     if w.h==killer and w.h~=rec.h and F.id(w) and F.id(w)<6 and sq(w.pos,rec.pos)<=80^2 and (not eligible or eligible(w)) then
      return self:warDeath(id,F.id(w))
     end
    end
   end
   return false
  end
  local changes={}
  if id==6 then
   for _,w in ipairs(rows) do
    local f=F.id(w)
    if f and f~=6 and not changes[f] and sq(w.pos,rec.pos)<=45^2 and (not eligible or eligible(w)) then
     local a,dead=call("ENTITY::IS_ENTITY_DEAD","h->b",w.h)
     if a and dead==false then changes[f]=2 end
    end
   end
  else changes[id]=-12 end
  local rep=copy(self.state.rep);local row=copy(rep[self.character] or {});local changed=false
  for i,v in pairs(changes) do
   local old=self:rep(i);local new=math.max(-100,math.min(100,old+v))
   if new~=old then row[i]=new;changed=true end
  end
  if not changed then return false end
  rep[self.character]=row
  if not self:commit({rep=rep,zones=self.state.zones}) then return false end
  self.notice=id==6 and "Survivor reputation improved (+2 per witnessing faction)" or (F.defs[id].name.." reputation -12")
  self.noticeUntil=self.clock+6
  return true
 end
 -- A player-held contract only changes a contested hostile cell through
 -- the same validated, bounded persistent territory ledger.
 function r:claimContract(k,original)
  if not self.active or not self.ready or self.sector~=k or not F.defs[original] or original==6 then return false end
  local owner=self:owner(k)
  if not owner then return false end
  if owner==3 or self:rep(owner)>-40 then return true end
  local z=copy(self.state.zones);local n=0;for _ in pairs(z) do n=n+1 end
  if not z[k] and n>=256 then return false end
  z[k]=3
  return self:commit({rep=self.state.rep,zones=z})
 end
 function r:input(X)
  if X.bind("up") then self.index=(self.index-2)%6+1 elseif X.bind("down") then self.index=self.index%6+1 end
 end
 function r:draw(rect,txt,p)
  rect(0,28,1600,835,p.background,8)
  txt(32,42,"FIELDKIT / FACTIONS",29,p.accent,true)
  txt(1568,48,self.active and "OUTBREAK  /  ACTIVE" or "OUTBREAK FACTIONS  /  INACTIVE",15,self.active and p.accent or p.muted,true,2)
  txt(32,82,"PLAYER STANDING",15,p.muted,true)
  local id=self.index;local def=F.defs[id]
  for i,f in ipairs(F.defs) do
   local y=113+(i-1)*99;local v=self:rep(i)
   rect(32,y,678,91,i==id and p.selected or p.card,6)
   rect(32,y,5,91,f.color,3)
   txt(51,y+10,f.name,23,p.text,true)
   txt(690,y+14,i==6 and "LOCKED ENEMY" or F.standing(v),15,f.color,true,2)
   rect(52,y+48,452,7,p.black,3);rect(278,y+46,1,11,p.muted,0)
   if v~=0 then rect(v<0 and 278+v*2.26 or 278,y+48,math.abs(v)*2.26,7,v<0 and F.defs[6].color or F.defs[3].color,3) end
   txt(52,y+64,"Standing "..string.format("%+d",v),14,p.muted,false)
   txt(690,y+64,tostring(self.counts[i] or 0).." nearby",14,p.muted,false,2)
   if self.colony and self.colonyHoldings then txt(280,y+64,"HOLDINGS",12,p.muted,true,0,125);txt(435,y+64,tostring(self.colonyHoldings(self.colony,i)),14,p.accent,true,2) end
  end
  rect(729,113,839,310,p.panel,7);rect(729,113,839,4,def.color,2)
  txt(751,133,def.name,29,def.color,true)
  txt(751,176,def.desc,17,p.text)
  local wars=0
  for a=1,4 do for b=a+1,5 do if self:atWar(a,b) then wars=wars+1 end end end
  txt(751,220,"WORLD DIPLOMACY",15,p.muted,true)
  txt(1543,220,self.war and (wars.." ACTIVE HUMAN WARS") or "WARFARE PAUSED",14,self.war and p.accent or p.muted,true,2)
  local y=248
  for i,f in ipairs(F.defs) do if i~=id then
   local score,status,war=self:relation(id,i)
   local col=war and F.defs[6].color or status=="CEASEFIRE" and F.defs[5].color or score<0 and F.defs[2].color or p.accent
   txt(751,y,f.name,16,p.text)
   local pk,a=pair(id,i);local v=pk and self.diplomacy[pk]
   if v then
    txt(1105,y,"LOSSES "..(a==id and v.lossA or v.lossB).." / "..(a==id and v.lossB or v.lossA),12,p.muted,true,2)
   end
   txt(1310,y,string.format("%+d",score),15,col,true,2)
   txt(1543,y,status,15,col,true,2);y=y+31
  end end
  rect(729,439,839,258,p.panel,7)
  txt(751,456,"LOCAL TERRITORY",19,p.accent,true)
  if self.colony then
   local rep=self:rep(id)
   txt(1543,456,rep>=40 and "ALLIED TRADE BONUS" or rep<=-40 and "HOSTILE RAID RISK" or "NEUTRAL RELATIONS",14,rep<=-40 and F.defs[6].color or p.accent,true,2,390)
  end
  local owner=self:owner(self.sector)
  txt(751,490,self.sector and ("Sector "..self.sector.."  /  "..F.defs[owner].name.."  /  "..F.band(self.sector)) or "Enter Outbreak free roam to survey a sector.",18,owner and F.defs[owner].color or p.muted,true)
  local total=0;for i=1,6 do total=total+(self.localCounts[i] or 0) end
  for i,f in ipairs(F.defs) do
   local y2=531+(i-1)*24;local n=self.localCounts[i] or 0
   txt(751,y2,f.short,12,f.color,true);rect(900,y2+4,165,9,p.black,2)
   if n>0 then rect(900,y2+4,165*n/math.max(1,total),9,f.color,2) end
   txt(1101,y2,tostring(n),13,p.text,true,2)
  end
  if self.sector then
   local sx,sy=self.sector:match("^([%-]?%d+):([%-]?%d+)$")
   if sx then
    for dy=-1,1 do for dx=-1,1 do
     local k=(tonumber(sx)+dx)..":"..(tonumber(sy)+dy)
     local f=F.defs[self:owner(k)];local x=1126+(dx+1)*138;local yy=524+(1-dy)*47
     rect(x,yy,130,42,p.card,3);rect(x,yy,130,3,f.color,2)
     txt(x+65,yy+10,dx==0 and dy==0 and "YOU" or f.short,12,f.color,true,1)
     if dx==0 and dy==0 then rect(x,yy+38,130,4,p.accent,2) end
    end end
    txt(1126,670,"Nearby claim projections  /  240 m sectors",12,p.muted)
   end
  else txt(1126,552,"Territory map available in free roam.",12,p.muted) end
  txt(32,731,"UP / DOWN  Select faction    |    Standing: -100 to +100    |    Allied at +40; hostile at -40",16,p.muted)
  txt(32,758,"Kill infected near living survivors: +2 per faction.  Kill a survivor: -12 with their faction.",16,p.text)
  txt(32,785,self.corrupt and "Faction save unreadable; no changes written." or self.warCorrupt and "Diplomacy save unreadable; warfare suspended." or
   (self.warNotice and self.clock<(self.warNoticeUntil or 0) and self.warNotice or self.notice and self.clock<(self.noticeUntil or 0) and self.notice or "Armed groups contest sectors. Rival wars exhaust into ceasefires; player standing is independent."),15,p.accent)
  txt(32,812,"Settings > Outbreak > Faction warfare. Infected remain permanent enemies.",15,p.muted)
 end
 return r
end
function F.codex(rect,txt,p)
 txt(96,230,"FACTION WARFARE / FIELD MANUAL",27,p.accent,true)
 local rows={
  {"Enable","Settings > Outbreak: enable Survivor factions and Faction warfare. Chaos mode overrides allegiances."},
  {"Diplomacy","Factions starts with established rivalries. Human relations from -100 to +100 are shared across both characters."},
  {"War","Armed groups contesting a sector lose 10 relations per 30-second survey; -40 declares war. Shared infected threats give peaceful groups +5."},
  {"Casualties","Confirmed faction-on-faction kills affect diplomacy and the pair's loss totals. Player standing is separate."},
  {"Ceasefire","Exhaustion: +5 per 30-second survey with both armed sides present; +3 per confirmed fatality. At -15, war ends."},
  {"Truce","After a ceasefire, four 30-second surveys prevent another declaration. Permanent rivalries never negotiate."},
  {"Permanent enemies","The Infected remain enemies of all survivors; the Forsaken and Sanctuary remain locked rivals."},
  {"Territory","A sustained local majority can take enemy territory. Territory contracts use existing captures and protected actor checks."}
 }
 for j,r in ipairs(rows) do local y=270+(j-1)*66;rect(96,y,1408,60,p.panel,5);txt(112,y+7,r[1],18,p.accent,true);txt(112,y+32,r[2],14,p.text) end
end
return F

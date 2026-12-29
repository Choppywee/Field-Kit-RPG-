-- Contracts of Leonida: scoped, persistent objective ledger and one tracked
-- world objective. No new spawn queue, mission engine, or independent economy.
local C={}
local Map=require("@/fieldkit_fracture_map")
local Frontier=require("@/fieldkit_frontier")
local F=require("@/fieldkit_factions")
C.defs={
 {"Extermination",25000,250000,"Eliminate infected",true},
 {"Assassination",50000,300000,"Eliminate a marked hostile faction field commander",true,true},
 {"Recovery",20000,150000,"Recover a sealed supply cache at a marked site",false,false,true},
 {"Rescue",30000,200000,"Locate a survivor and escort them to extraction",true,false,true},
 {"Defense",50000,350000,"Clear infected near a site and hold the perimeter",true,false,true},
 {"Research",25000,200000,"Deliver LAZARUS biological samples from your backpack"},
 {"Bounty",75000,500000,"Hunt verified elite or boss infected",true},
 {"Territory",100000,750000,"Clear hostile faction defenders and secure their sector",true,true,true},
 {"Convoy",50000,300000,"Escort an existing emergency supply vehicle",true},
 {"Black Operations",250000,2500000,"Eliminate a boss and deliver classified biological material",true},
}
C.difficulties={"Normal","Veteran","Nightmare","Extinction","Fractured"}
C.multipliers={1,2,4,7,10}
C.colors={{.42,.85,.60,1},{.40,.68,1,1},{.72,.52,.95,1},{1,.64,.30,1},{1,.32,.44,1}}
local first={"Dead","Silent","Eternal","Black","Hollow","Iron","Ashen","Fallen","Crimson","Broken","Ghost","Last","Pale","Dark"}
local last={"Signal","Crown","Watch","Genesis","Horizon","Harbor","Dawn","Veil","Ember","Gate","Oath","Echo","Night","Sanctuary"}
local function int(n,a,b)return type(n)=="number" and n==math.floor(n) and n>=a and n<=b end
local function finite(n)return type(n)=="number" and n==n and math.abs(n)<1000000 end
local function validPos(p)return p and finite(p.x) and finite(p.y) and finite(p.z) and (p.x~=0 or p.y~=0 or p.z~=0) end
local function dist(a,b) return a and b and math.sqrt((a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2) or math.huge end
local function rng(n)return (n*48271)%2147483647 end
local function nextSeed(n)return math.max(1,rng(n)) end
function C.offer(kind,rank,seed)
 local d=C.defs[kind];if not d or not C.difficulties[rank] or not int(seed,1,2147483646) then return end
 local m=C.multipliers[rank];local goal=1
 if kind==1 then goal=50*m
 elseif kind==3 then goal=math.min(5,1+rank)
 elseif kind==5 or kind==8 then goal=math.min(25,3+rank*3)
 elseif kind==6 then goal=3+rank*3
 elseif kind==7 then goal=rank>=4 and 2 or 1
 elseif kind==9 then goal=200+rank*100
 elseif kind==10 then goal=1 end
 local price=math.min(d[3],math.floor(d[2]*m/1000)*1000)
 return {kind=kind,rank=rank,seed=seed,goal=goal,price=price,name="Operation "..first[seed%#first+1].." "..last[math.floor(seed/17)%#last+1]}
end
function C.new()return {serial=0,seed=51731,completed=0,failed=0,earned=0,active={}} end
function C.state(p)return p and p.contracts or C.new() end
function C.copy(p,n)
 if not p.contracts then return end
 local t=table.clone(p.contracts);t.active={}
 for _,a in ipairs(p.contracts.active) do local b=table.clone(a);b.site=a.site and table.clone(a.site);t.active[#t.active+1]=b end
 n.contracts=t
end
function C.offers(s)
 local r={};local seed=s.seed
 for k=1,#C.defs do seed=nextSeed(seed);r[k]=C.offer(k,seed%5+1,seed) end
 return r
end
function C.encode(p,lines)
 local s=p.contracts;if not s then return end
 lines[#lines+1]=string.format("CT,%d,%d,%d,%d,%d",s.serial,s.seed,s.completed,s.failed,s.earned)
 for _,a in ipairs(s.active) do
  local v=a.site or {x=0,y=0,z=0}
  lines[#lines+1]=string.format("CA,%d,%d,%d,%d,%d,%d,%d,%d,%.2f,%.2f,%.2f",a.id,a.kind,a.rank,a.seed,a.progress,a.stage,a.hold or 0,a.faction or 0,v.x,v.y,v.z)
 end
end
function C.decode(p,line)
 if line:sub(1,3)=="CT," then
  if p.contracts then return false end
  local a,b,c,d,e=line:match("^CT,(%d+),(%d+),(%d+),(%d+),(%d+)$")
  a,b,c,d,e=tonumber(a),tonumber(b),tonumber(c),tonumber(d),tonumber(e)
  if not int(a,0,1000000000) or not int(b,1,2147483646) or not int(c,0,a or 0) or not int(d,0,(a or 0)-(c or 0)) or not int(e,0,1000000000000) then return false end
  p.contracts={serial=a,seed=b,completed=c,failed=d,earned=e,active={}};return true
 end
 local s=p.contracts;if not s or #s.active>=5 then return false end
 local id,k,r,q,n,st,h,f,x,y,z=line:match("^CA,(%d+),(%d+),(%d+),(%d+),(%d+),(%d+),(%d+),(%d+),([%-%.%d]+),([%-%.%d]+),([%-%.%d]+)$")
 id,k,r,q,n,st,h,f,x,y,z=tonumber(id),tonumber(k),tonumber(r),tonumber(q),tonumber(n),tonumber(st),tonumber(h),tonumber(f),tonumber(x),tonumber(y),tonumber(z)
 local a=C.offer(k,r,q)
 if not a or not int(id,1,s.serial) or not int(n,0,a.goal) or not int(st,0,2) or (st>0 and n~=a.goal) or not int(h,0,60) or not int(f,0,5) then return false end
 if C.defs[k][7] then if not validPos({x=x,y=y,z=z}) then return false end;a.site={x=x,y=y,z=z}
 elseif x~=0 or y~=0 or z~=0 then return false end
 if (k==8 and f==0) or (k~=8 and f~=0) then return false end
 for _,old in ipairs(s.active) do if old.id==id then return false end end
 a.id=id;a.progress=n;a.stage=st;a.hold=h;a.faction=f;s.active[#s.active+1]=a
 return true
end
function C.valid(p)
 local s=p.contracts
 return not s or s.completed+s.failed+#s.active<=s.serial
end
local function fmt(n)
 local t=tostring(math.floor(n));return "$"..(t:reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,",""))
end
function C.objective(a)
 local k=a.kind;local g=a.goal
 if k==1 then return "Eliminate "..g.." infected"
 elseif k==2 then return "Eliminate 1 marked hostile faction field commander"
 elseif k==3 then return "Recover "..g.." sealed supply packages"
 elseif k==4 then return "Extract 1 living survivor"
 elseif k==5 then return "Eliminate "..g.." infected near the site, then hold "..(15+a.rank*5).."s"
 elseif k==6 then return "Deliver "..g.." tissue samples"..(a.rank>=3 and " + "..(a.rank-2).." mutant strains" or "")
 elseif k==7 then return "Eliminate "..g..(a.rank>=4 and " boss infected" or " elite/boss infected")
 elseif k==8 then return "Eliminate "..g.." hostile faction defenders, then secure sector"
 elseif k==9 then return "Escort supply vehicles for "..g.." m"
 else return "Eliminate 1 infected boss + deliver "..a.rank.." mutant strains and 1 alpha core" end
end
local function find(s,id)for i,a in ipairs(s.active) do if a.id==id then return a,i end end end
function C.newRuntime(host,B,call,cb)
 local r={clock=0,index=1,section=1,track=nil,map=Map.new(host,call),enabled=false,info="Enter free roam",pending={},targets={},hold={},travel={},banner=nil}
 local function valid(h)return type(h)=="string" and #h==16 and host.native.handle_valid(h) end
 local function pos(h)
  if not valid(h) then return end
  local ok,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
  local p={x=x,y=y,z=z};if ok and validPos(p) then return p end
 end
 local function flag(n,h,wanted)
  if not valid(h) then return false end
  local ok,v=call(n,"h->b",h);return ok and v==wanted
 end
 local function live(h)return flag("ENTITY::IS_ENTITY_DEAD",h,false) end
 local function model(h)local ok,v=call("ENTITY::GET_ENTITY_MODEL","h->u32",h);if ok and type(v)=="number" then return v end end
 local function pack()return cb.get() end
 local function write(fn)
  local p=pack();if not p or p.pending then return false end
  local n=B.copy(p);n.contracts=n.contracts or C.new()
  if fn(n.contracts,n)==false then return false end
  return cb.commit(n)
 end
 function r:msg(s)self.info=s;cb.notice(s) end
 function r:available(a)
  if not self.enabled then return false,"Resume free roam to accept or act" end
  local d=C.defs[a.kind]
  if d[5] and not self.cfg.outbreak then return false,"Enable Outbreak in Settings" end
  if d[6] and not self.cfg.outbreakFactions then return false,"Enable Outbreak survivor factions" end
  return true
 end
 function r:releaseRescue()
  local t=self.rescue
  if t and t.followed and t.model==model(t.h) and self.enabled and self.outbreak:contractActor(t.h) then
   call("TASK::CLEAR_PED_TASKS","h,b->",t.h,false)
  end
  if self.outbreak then self.outbreak.contractProtected=nil end
  self.rescue=nil
 end
 function r:clearTracking()
  self:releaseRescue();self.targets={};self.convoy=nil;self.map:clear();self.track=nil
 end
 function r:suspend()
  self.enabled=false;self:clearTracking();self.banner=nil;if self.outbreak then self.outbreak.contractActive=false end
 end
 function r:begin(dt,player,key,enabled,cfg,outbreak,gameplay)
  self.clock=self.clock+dt
  if key~=self.key or player~=self.player then
   self:suspend();self.key=key;self.player=player;self.pending={};self.hold={};self.travel={};self.index=1;self.section=1
  end
  self.cfg=cfg;self.outbreak=outbreak
  if not enabled or not cfg.contracts or not cfg.backpack or not pack() then
   -- A native story transition may already own actor tasks. The finite
   -- follow timeout expires by itself; do not clear tasks in that context.
   self.enabled=false;outbreak.contractActive=false
   if self.track or self.rescue or self.map.id then self:clearTracking() end
   return
  end
  self.enabled=true;self.gameplay=gameplay
  local s=pack().contracts;outbreak.contractActive=s~=nil and #s.active>0
  if not s then return end
  if self.track and not find(s,self.track) then self:clearTracking() end
  if not self.track and #s.active>0 then
   for _,a in ipairs(s.active) do if a.stage==0 then self.track=a.id;break end end
  end
 end
 function r:accept(a)
  local ok,why=self:available(a);if not ok then self:msg(why);return false end
  local s=C.state(pack());local offered=C.offers(s)[a.kind];if not offered or offered.seed~=a.seed or offered.rank~=a.rank or offered.goal~=a.goal or offered.price~=a.price then self:msg("Offer changed; select again");return false end
  if #s.active>=5 or s.serial>=1000000000 then self:msg("Five active contracts maximum");return false end
  local site,faction=nil,0
  if C.defs[a.kind][7] then
   local pp=pos(self.player);if not pp or not cb.outdoor(self.player) then self:msg("Stand outdoors to locate a contract site");return false end
   for i=1,3 do
    site=Frontier.find(call,pp,self.cfg,a.seed%99999900+i*4,function(p)
     if not validPos(p) or cb.blocked(p) then return true end
     for _,v in ipairs(s.active) do if v.site and dist(p,v.site)<85 then return true end end
     if a.kind==8 then local f=self.outbreak.factions;local owner=f:owner(F.cell(p));return not f.active or not owner or owner>5 or f:rep(owner)>-40 end
    end)
    if site then break end
   end
   if not site then self:msg("No validated contract site nearby; travel and try again");return false end
   if a.kind==8 then faction=self.outbreak.factions:owner(F.cell(site)) end
  end
  local id=s.serial+1;local n=table.clone(a);n.id=id;n.progress=0;n.stage=0;n.hold=0;n.site=site;n.faction=faction
  if write(function(t)if #t.active>=5 or t.serial~=s.serial then return false end;t.serial=id;t.seed=nextSeed(t.seed);table.insert(t.active,n) end) then
   self:clearTracking();self.track=id;self.section=2;self.index=#C.state(pack()).active;self.banner={title="CONTRACT ACCEPTED",a=n,at=self.clock};self:msg(n.name.." accepted");return true
  end
  self:msg("Contract save refused");return false
 end
 function r:refresh()
  if not self.enabled then return false end
  if write(function(s)s.seed=nextSeed(s.seed) end) then self:msg("Contract board refreshed");return true end
  self:msg("Contract refresh refused");return false
 end
 function r:abandon(id)
  if not self.enabled then return false end
  local a=find(C.state(pack()),id);if not a then return false end
  if write(function(s)local q,i=find(s,id);if not q then return false end;table.remove(s.active,i);s.failed=s.failed+1 end) then
   self.pending[id]=nil;self.hold[id]=nil;self.travel[id]=nil
   if self.track==id then self:clearTracking() end
   self:msg(a.stage==2 and "Uncertain receipt dismissed; no additional cash issued" or "Contract abandoned");return true
  end
  return false
 end
 function r:progress(id,n,finish,hold)
  if not self.enabled then return false end
  return write(function(s)local a=find(s,id);if not a or a.stage~=0 then return false end
   a.progress=math.min(a.goal,a.progress+n);if hold then a.hold=math.min(60,hold) end
   if finish and a.progress>=a.goal then a.stage=1 end
  end)
 end
 -- The Outbreak death hook is fired once per observed actor life, before loot
 -- suppression/corpse cleanup. Recheck attribution and preserve pending events.
 function r:death(rec,pp)
  if not self.enabled or not rec.pos or not pack() then return end
  local s=C.state(pack());if #s.active==0 then return end
  local ok,killer=call("PED::GET_PED_SOURCE_OF_DEATH","h->h",rec.h)
  if not ok or killer~=self.player then return end
  local best,priority=nil,-1
  for _,a in ipairs(s.active) do
   if a.stage==0 and a.progress+(self.pending[a.id] or 0)<a.goal then
    local k=a.kind;local z=rec.role=="zombie";local weight=-1
    if k==1 and z then weight=1
    elseif k==2 and self.targets[a.id] and self.targets[a.id].h==rec.h and rec.role=="human" and self.outbreak.factions:hostile(rec) then weight=8
    elseif k==5 and z and dist(rec.pos,a.site)<=65 and dist(pp,a.site)<=65 then weight=5
    elseif k==7 and z and (rec.special=="boss" or (a.rank<4 and rec.special=="elite")) and (not rec.hunt or rec.huntHealthOK) then weight=6
    elseif k==8 and rec.role=="human" and rec.faction==a.faction and self.outbreak.factions:hostile(rec) and dist(rec.pos,a.site)<=65 and dist(pp,a.site)<=65 then weight=7
    elseif k==10 and z and rec.special=="boss" and (not rec.hunt or rec.huntHealthOK) then weight=9 end
    if weight>priority then priority=weight;best=a end
   end
  end
  if best then self.pending[best.id]=(self.pending[best.id] or 0)+1 end
 end
 function r:flush()
  if not next(self.pending) then return end
  if write(function(s)
   for id,n in pairs(self.pending) do local a=find(s,id);if a and a.stage==0 then
    a.progress=math.min(a.goal,a.progress+n)
    if a.progress==a.goal and (a.kind==1 or a.kind==2 or a.kind==7) then a.stage=1 end
   end end
  end) then self.pending={} end
 end
 function r:turnIn(a)
  local ok,why=self:available(a);if not ok then self:msg(why);return false end
  if a.stage~=0 then return false end
  local k=a.kind
  if k==3 then
   if dist(pos(self.player),a.site)>5 then self:msg("Approach the marked cache within 5 m");return false end
   local item=({"rare_kit","medkit","ammo_cache"})[a.seed%3+1]
   if not write(function(s,n)local q=find(s,a.id);if not q or q.stage~=0 or not B.add(n,"supply",item,q.goal) then return false end;q.progress=q.goal;q.stage=1 end) then self:msg("Backpack full or recovery save refused");return false end
   self:msg("Supply packages recovered into your backpack");return true
  elseif k==6 or (k==10 and a.progress==a.goal) then
   if not write(function(s,n)
    local q=find(s,a.id);if not q or q.stage~=0 then return false end
    local tissue=k==6 and q.goal or 0;local mutant=k==6 and math.max(0,q.rank-2) or q.rank;local core=k==10 and 1 or 0
    for _,v in ipairs({{"lazarus_tissue",tissue},{"lazarus_mutation",mutant},{"lazarus_core",core}}) do if v[2]>0 and not B.take(n,"supply",v[1],v[2]) then return false end end
    q.progress=q.goal;q.stage=1
   end) then self:msg("Required samples missing or save refused");return false end
   self:msg("Biological materials delivered");return true
  end
  self:msg("Complete the tracked objective in the world");return false
 end
 function r:pay(a)
  if not self.enabled or a.stage~=1 then return false end
  local before,bucket,label=cb.balance();if not int(before,0,1000000000000) then return false end
  -- Persist a non-repeatable reservation BEFORE calling the native. An
  -- interrupted or uncertain credit is never retried blindly.
  if not write(function(s)local q=find(s,a.id);if not q or q.stage~=1 then return false end;q.stage=2 end) then return false end
  local after=cb.credit(bucket,a.price)
  local check=cb.read(bucket)
  if after==before+a.price and check==after then
   if write(function(s,n)local q,i=find(s,a.id);if not q or q.stage~=2 then return false end
    local bonus=({[2]="ind_precision",[3]="ind_parts",[6]="ind_bp_rare",[8]="ind_alloy",[10]="ind_bp_epic"})[q.kind]
    if bonus then B.add(n,"supply",bonus,1) end
    table.remove(s.active,i);s.completed=s.completed+1;s.earned=math.min(1000000000000,s.earned+a.price)
   end) then
    self.banner={title="CONTRACT COMPLETE",a=a,at=self.clock};self:msg(a.name.."  /  +"..fmt(a.price).." "..label)
    if self.track==a.id then self:clearTracking() end
    return true
   end
   self:msg("Cash delivered; receipt save unconfirmed. Do not retry.");return false
  elseif after==before and check==before then
   write(function(s)local q=find(s,a.id);if not q or q.stage~=2 then return false end;q.stage=1 end)
   self:msg("Cash credit refused; payout remains pending");return false
  end
  self:msg("Cash credit uncertain; receipt locked to prevent duplicate payout");return false
 end
 function r:target(a,pp,mode)
  local t=self.targets[a.id]
  if t and live(t.h) and model(t.h)==t.model then
   local rec=self.outbreak.records[t.h];if rec and (mode~="leader" or (rec.role=="human" and self.outbreak.factions:hostile(rec))) then return t end
  end
  self.targets[a.id]=nil
  local best,d=nil,120
  for _,rec in ipairs(self.outbreak.ordered or {}) do
   local good=mode=="leader" and rec.role=="human" and rec.armed and self.outbreak.factions:hostile(rec) and self.outbreak:contractActor(rec.h)
   if mode=="bounty" then good=rec.role=="zombie" and (rec.special=="boss" or (a.rank<4 and rec.special=="elite")) end
   if good and dist(pp,rec.pos)<d and live(rec.h) then best=rec;d=dist(pp,rec.pos) end
  end
  if best then local m=model(best.h);if m then t={h=best.h,model=m};self.targets[a.id]=t;return t end end
 end
 function r:rescueTick(a,pp)
  local t=self.rescue
  if t and (not live(t.h) or model(t.h)~=t.model or self.outbreak:isInfected(t.h) or not self.outbreak:contractActor(t.h)) then self:releaseRescue();t=nil end
  if not t then
   local best,d=nil,100
   for _,rec in ipairs(self.outbreak.ordered or {}) do
    if rec.role=="human" and not rec.armed and self.outbreak:canRecruit(rec.h) and self.outbreak:contractActor(rec.h) and dist(pp,rec.pos)<d then best=rec;d=dist(pp,rec.pos) end
   end
   if best and model(best.h) then t={h=best.h,model=model(best.h),followed=false};self.rescue=t end
  end
  if not t then self.info="Find an eligible uninfected survivor nearby";return end
  local p=pos(t.h);if not p then return end
  if not t.followed and dist(pp,p)<=6 then
   if self.outbreak:canRecruit(t.h) and self.outbreak:detachAlly(t.h) then t.followed=true;self.outbreak.contractProtected=t.h end
  end
  if t.followed then
   if dist(pp,p)>85 then self:releaseRescue();return end
   if dist(pp,a.site)<=12 and dist(p,a.site)<=12 then
    if self:progress(a.id,1,true) then self:releaseRescue() end
    return
   end
   if self.clock>=(t.taskAt or 0) then
    t.taskAt=self.clock+3
    call("TASK::TASK_FOLLOW_TO_OFFSET_OF_ENTITY","h,h,v3,f32,i32,f32,b,b,b,b,b->",t.h,self.player,0.0,-2.0,0.0,2.0,5000,1.8,true,false,false,false,false)
   end
   self.info="Escort survivor to extraction together";return a.site
  end
  self.info="Approach the marked survivor within 6 m";return {entity=t.h,id=t.h..":"..a.id}
 end
 function r:convoyTick(a,pp)
  local response=self.outbreak.response;local t=self.convoy
  if t and not response:contractVehicle(t.v,t.h) then t=nil;self.convoy=nil end
  if not t then
   local best,d=nil,80
   for _,u in pairs(response.units) do
    if u.v and (u.kind=="ambulance" or u.kind=="military" or u.kind=="fire") and response:contractVehicle(u.v,u.h) then
     local p=pos(u.v);if dist(pp,p)<d then best=u;d=dist(pp,p) end
    end
   end
   if best then t={v=best.v,h=best.h,last=nil};self.convoy=t end
  end
  if not t then self.info="Find an active ambulance, military or fire supply vehicle";return end
  local p=pos(t.v)
  if p and dist(pp,p)<=45 then
   local step=dist(t.last,p)
   if step<=35 then self.travel[a.id]=(self.travel[a.id] or 0)+step end
   t.last=p
  else t.last=nil end
  local n=math.floor(self.travel[a.id] or 0)
  if n>=20 or a.progress+n>=a.goal then
   if self:progress(a.id,n,true) then self.travel[a.id]=(self.travel[a.id] or 0)-n end
  end
  self.info="Stay within 45 m while the supply vehicle moves"
  return {entity=t.v,id=t.v..":"..a.id}
 end
 function r:tick()
  if not self.enabled or not pack() or self.clock<(self.nextTick or 0) then return end
  self.nextTick=self.clock+.5
  self:flush()
  local s=pack().contracts;if not s or #s.active==0 then return end
  -- Pay only from safe gameplay (not a menu/cinematic), one receipt at a time.
  if self.gameplay and self.clock>=(self.payAt or 0) then
   for _,a in ipairs(s.active) do if a.stage==1 then self.payAt=self.clock+10;self:pay(a);break end end
  end
  local a=find(C.state(pack()),self.track);local pp=a and pos(self.player)
  if not a or a.stage~=0 or not pp then self.map:tick(self.clock,false,nil);return end
  local ok,why=self:available(a);if not ok then self:releaseRescue();self.targets[a.id]=nil;self.convoy=nil;self.info=why;self.map:tick(self.clock,false,nil);return end
  local site=a.site and {x=a.site.x,y=a.site.y,z=a.site.z,id=a.id}
  if not self.gameplay and self.convoy then self.convoy.last=nil end
  if self.gameplay then
   if a.kind==2 or a.kind==7 then
    local t=self:target(a,pp,a.kind==2 and "leader" or "bounty")
    if t then site={entity=t.h,id=t.h..":"..a.id};self.info="Hunt the marked target" else self.info="Explore until an eligible target is found" end
   elseif a.kind==4 then
    local v=self:rescueTick(a,pp)
    if v then site={x=v.x,y=v.y,z=v.z,entity=v.entity,id=v.id or a.id} else site=nil end
   elseif a.kind==9 then site=self:convoyTick(a,pp)
   elseif a.kind==5 or a.kind==8 then
    if a.progress>=a.goal and dist(pp,a.site)<=30 then
     local hostile=false
     for _,rec in ipairs(self.outbreak.ordered or {}) do
      if dist(rec.pos,a.site)<=22 and (rec.role=="zombie" or a.kind==8 and self.outbreak.factions:hostile(rec)) and live(rec.h) then hostile=true;break end
     end
     if not hostile then
      local h=(self.hold[a.id] or a.hold or 0)+.5;self.hold[a.id]=h
      local goal=15+a.rank*5
      if h>=goal then
       if a.kind~=8 or self.outbreak.factions:claimContract(F.cell(a.site),a.faction) then self:progress(a.id,0,true,goal) end
      elseif math.floor(h)%5==0 and math.floor(h)>(a.hold or 0) then self:progress(a.id,0,false,math.floor(h)) end
      self.info="Hold perimeter "..math.floor(h).."/"..goal.." seconds"
     else self.info="Clear nearby threats before holding the perimeter" end
    else self.info=C.objective(a) end
   elseif a.kind==3 then self.info="Reach the cache and confirm in Contracts"
   else self.info=C.objective(a) end
  end
  self.map:tick(self.clock,self.cfg.contractMap and self.gameplay,site)
  local markerPos=site and (site.entity and pos(site.entity) or not site.entity and site)
  self.distance=markerPos and dist(pp,markerPos) or nil
 end
 function r:input(X)
  local s=C.state(pack());local list=self.section==1 and C.offers(s) or s.active
  if X.bind("left") or X.bind("right") then self.section=3-self.section;self.index=1;self.confirm=nil;return end
  if X.bind("up") then self.index=math.max(1,self.index-1);self.confirm=nil
  elseif X.bind("down") then self.index=math.min(math.max(1,#list),self.index+1);self.confirm=nil end
  local a=list[self.index]
  if not self.enabled then if X.bind("confirm") then self:msg("Contracts are read-only outside safe free roam") end;return end
  if X.bind("context") then
   if self.section==1 then self:refresh()
   elseif a and a.stage==0 then self:clearTracking();self.track=a.id;self:msg("Tracking "..a.name) end
  elseif X.bind("remove") and self.section==2 and a then
   if self.confirm=="drop"..a.id then self:abandon(a.id);self.confirm=nil else self.confirm="drop"..a.id;self:msg("Press Delete/X again to abandon or dismiss receipt") end
  elseif X.bind("confirm") and a then
   if self.section==1 then self:accept(a)
   elseif a.stage==0 and (a.kind==3 or a.kind==6 or a.kind==10 and a.progress==a.goal) then self:turnIn(a)
   elseif a.stage==1 then self:pay(a)
   elseif a.stage==2 then self:msg("Uncertain receipt: no second payout; inspect balance")
   else self:clearTracking();self.track=a.id;self:msg("Tracking "..a.name) end
  end
 end
 function r:draw(rect,txt,p)
  local s=C.state(pack());local list=self.section==1 and C.offers(s) or s.active
  self.index=math.clamp(self.index,1,math.max(1,#list))
  rect(60,70,1480,780,p.background,7)
  txt(94,91,"FIELDKIT / CONTRACTS",29,p.accent,true)
  txt(1506,98,#s.active.." / 5 ACTIVE    |    "..s.completed.." COMPLETE    |    "..fmt(s.earned).." EARNED",16,p.accent,true,2)
  for i,label in ipairs({"AVAILABLE CONTRACTS","ACTIVE CONTRACTS"}) do local x=94+(i-1)*714;rect(x,143,702,44,self.section==i and p.selected or p.card,5);txt(x+351,156,label,17,self.section==i and p.accent or p.text,true,1) end
  local first=math.max(1,self.index-7)
  for i=first,math.min(#list,first+7) do
   local a=list[i];local y=205+(i-first)*70;local col=C.colors[a.rank]
   rect(94,y,700,64,self.index==i and p.selected or p.panel,5);rect(94,y,4,64,col,2)
   txt(109,y+7,a.name,18,p.text,true)
   txt(109,y+35,C.defs[a.kind][1]:upper().."  /  "..C.difficulties[a.rank],13,col,true)
   txt(775,y+9,fmt(a.price),19,p.accent,true,2)
   if a.id then txt(775,y+36,a.stage==2 and "RECEIPT LOCKED" or a.stage==1 and "PAYOUT READY" or (a.progress.."/"..a.goal..(self.track==a.id and "  TRACKED" or "")),13,p.muted,true,2) end
  end
  local a=list[self.index];rect(816,205,690,554,p.panel,7)
  if a then
   local col=C.colors[a.rank];rect(816,205,690,5,col,2)
   txt(842,230,C.defs[a.kind][1]:upper().."   /   "..C.difficulties[a.rank]:upper(),19,col,true)
   txt(842,265,a.name,29,p.text,true)
   txt(842,320,C.objective(a),16,p.text,true)
   txt(842,365,"CONTRACT PAYOUT",14,p.muted,true);txt(842,390,fmt(a.price),39,p.accent,true)
   if a.id then
    txt(842,460,"PROGRESS   "..a.progress.." / "..a.goal,18,p.text,true)
    rect(842,492,635,10,p.dark,3);rect(842,492,635*a.progress/a.goal,10,col,3)
    if a.site then txt(842,520,"SITE  /  "..math.floor(a.site.x)..", "..math.floor(a.site.y),15,p.muted,true) end
    if a.kind==8 and a.site and self.outbreak.factions.relation then
     local f=self.outbreak.factions;local owner=f:owner(F.cell(a.site))
     local _,status=f:relation(a.faction,3)
     if F.defs[owner] then txt(842,597,"SECTOR  /  "..F.defs[owner].short.."    |    SANCTUARY: "..status,14,F.defs[owner].color,true) end
    end
    txt(842,555,a.stage==2 and "Credit uncertain: never retry this receipt." or a.stage==1 and "Payout ready: automatic in free roam, or confirm." or (self.track==a.id and self.info or "Select and track to display world guidance."),15,p.text)
   else
    local ok,why=self:available(a);txt(842,460,ok and "Accept to begin. Terms are saved and cannot change." or why,16,ok and p.text or p.warning,true)
    txt(842,515,C.defs[a.kind][5] and "Outbreak-powered objective" or "Independent recovery objective",15,p.muted,true)
   end
  else txt(1161,405,"NO ACTIVE CONTRACTS",21,p.muted,true,1) end
  txt(94,785,"LEFT / RIGHT  BOARD     UP / DOWN  SELECT     ENTER / A  ACCEPT / ACT     Y / RMB  REFRESH / TRACK",15,p.accent,true)
  txt(94,813,"DEL / X  ABANDON (TWICE)     TAB / LB RB  MAIN TAB  |  "..self.info:sub(1,90),14,p.muted,true)
 end
 function r:hud(rect,txt,p)
  if not self.enabled or not self.cfg.contractHUD then return end
  local a=find(C.state(pack()),self.track)
  if a and a.stage==0 then
   rect(1130,115,405,100,{.035,.055,.055,.84},6)
   txt(1144,126,C.defs[a.kind][1]:upper().."  /  "..a.name,14,C.colors[a.rank],true)
   txt(1144,149,a.progress.." / "..a.goal..(self.distance and self.distance<100000 and "    "..math.floor(self.distance).." m" or "").."    "..fmt(a.price),15,p.text,true)
   rect(1144,183,377,5,p.dark,2);rect(1144,183,377*a.progress/a.goal,5,C.colors[a.rank],2)
   txt(1144,192,self.info:sub(1,52),12,p.muted)
  end
  local b=self.banner
  if b and self.clock-b.at<5 then
   rect(475,230,650,95,{.035,.055,.055,.90},8);rect(475,230,650,3,C.colors[b.a.rank],2)
   txt(800,244,b.title,23,C.colors[b.a.rank],true,1)
   txt(800,278,b.a.name.."  /  "..fmt(b.a.price),17,p.text,true,1)
  end
 end
 return r
end
function C.codex(rect,txt,p)
 txt(96,230,"CONTRACTS OF LEONIDA",27,p.accent,true)
 txt(96,264,"Ten repeatable operations. Accept up to five; confirm in free roam. Rewards use your configured cash account.",16,p.text)
 for i,d in ipairs(C.defs) do local y=303+(i-1)*43;rect(96,y,1408,39,p.panel,4);txt(110,y+8,d[1],16,p.accent,true);txt(370,y+8,d[4],15,p.text);txt(1490,y+8,fmt(d[2]).." - "..fmt(d[3]),15,p.accent,true,2) end
 txt(96,754,"Difficulty scales requirements and payouts; existing enemy stats and population limits remain intact.",15,p.muted)
 txt(96,781,"Track one objective at a time. Escort existing actors; research deliveries consume actual samples.",15,p.muted)
 txt(96,806,"An uncertain cash receipt stays locked rather than risking a second payout.",15,p.muted)
end
return C

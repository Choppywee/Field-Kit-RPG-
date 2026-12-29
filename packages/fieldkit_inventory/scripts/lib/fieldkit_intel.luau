-- LAZARUS intelligence: fictional district estimates, read-only warfare telemetry,
-- optional two-point map georeferencing. No world spawns, balance or native scans.
local M={}
local F=require("@/fieldkit_factions")
local KEY="fieldkit.intel.v1"
local CAP,STEP=64,5
M.districts={
 {"Northern coast",.51,.19,51000,2,{2,3}},
 {"Northern highlands",.45,.28,76000,3,{1,3,4,5}},
 {"Eastern coast",.69,.35,134000,5,{1,2,5,8}},
 {"Western harbor",.28,.32,92000,5,{2,5,6}},
 {"Central basin",.54,.39,176000,6,{2,3,4,6,7}},
 {"Western foothills",.33,.48,110000,4,{4,5,7,9}},
 {"Vice City region",.64,.55,580000,10,{5,6,8,9}},
 {"Barrier islands",.80,.51,215000,7,{3,7}},
 {"Southern wetlands",.49,.70,122000,3,{6,7,10}},
 {"Southern keys",.39,.83,58000,2,{9}},
}
local function whole(n,lo,hi)return type(n)=="number" and n==math.floor(n) and n>=lo and n<=hi end
local function finite(n)return type(n)=="number" and n==n and math.abs(n)<1000000 end
local function validAnchor(a)
 return a and finite(a.x) and finite(a.y) and finite(a.u) and finite(a.v) and a.u>=0 and a.u<=1 and a.v>=0 and a.v<=1
end
function M.calibration(a,b)
 if not validAnchor(a) or not validAnchor(b) then return nil end
 local dx,dy=b.x-a.x,b.y-a.y;local du,dv=b.u-a.u,b.v-a.v
 if math.abs(dx)<300 or math.abs(dy)<300 or math.abs(du)<.06 or math.abs(dv)<.06 then return nil end
 local sx,sy=du/dx,dv/dy
 if sx<=0 or sy>=0 or sx>0.001 or sy< -0.001 then return nil end
 return {sx=sx,sy=sy,ox=a.u-sx*a.x,oy=a.v-sy*a.y}
end
function M.project(cal,x,y)
 if not cal or not finite(x) or not finite(y) then return nil end
 local u,v=cal.ox+cal.sx*x,cal.oy+cal.sy*y
 if u<0 or u>1 or v<0 or v>1 then return nil end
 return u,v
end
local function sector(k)
 if type(k)~="string" then return end
 local x,y=k:match("^([%-]?%d+):([%-]?%d+)$");x,y=tonumber(x),tonumber(y)
 if not whole(x,-4167,4167) or not whole(y,-4167,4167) or k~=x..":"..y then return end
 return x,y
end
M.sector=sector
local function blank()
 local s={step=0,observed=0,deadInfected=0,sites={},rows={}}
 for i=1,#M.districts do s.rows[i]={infected=0,dead=0} end
 return s
end
local function clone(s)
 local n=table.clone(s);n.rows={};for i,v in ipairs(s.rows) do n.rows[i]=table.clone(v) end;n.sites=table.clone(s.sites);return n
end
local function encode(s)
 local l={"FKINTEL1",string.format("T %d %d %d",s.step,s.observed,s.deadInfected)}
 for i,v in ipairs(s.rows) do l[#l+1]=string.format("D %d %d %d",i,v.infected,v.dead) end
 for i,a in ipairs({s.a or false,s.b or false,s.pending or false}) do if a then l[#l+1]=string.format("A %d %.3f %.3f %.5f %.5f",i,a.x,a.y,a.u,a.v) end end
 local keys={};for k in pairs(s.sites) do keys[#keys+1]=k end;table.sort(keys)
 for _,k in ipairs(keys) do l[#l+1]="S "..k.." "..s.sites[k] end
 return table.concat(l,"\n").."\n"
end
local function decode(v)
 if v==nil then return blank() end
 if type(v)~="string" or #v>12000 or v:sub(1,9)~="FKINTEL1\n" then return nil end
 local s=blank();local seen,anchors={},{};local header=false;local count=0
 for l in v:sub(10):gmatch("[^\n]+") do
  local t,o,d=l:match("^T (%d+) (%d+) (%d+)$")
  if t then
   t,o,d=tonumber(t),tonumber(o),tonumber(d)
   if header or not whole(t,0,100000000) or not whole(o,0,1000000000) or not whole(d,0,o) then return nil end
   s.step=t;s.observed=o;s.deadInfected=d;header=true
  elseif l:sub(1,2)=="D " then
   local i,a,b=l:match("^D (%d+) (%d+) (%d+)$");i,a,b=tonumber(i),tonumber(a),tonumber(b)
   local def=M.districts[i]
   if not def or seen[i] or not whole(a,0,def[4]) or not whole(b,0,def[4]-a) then return nil end
   s.rows[i]={infected=a,dead=b};seen[i]=true
  elseif l:sub(1,2)=="A " then
   local i,x,y,u,w=l:match("^A ([123]) ([%-%.%d]+) ([%-%.%d]+) ([%-%.%d]+) ([%-%.%d]+)$")
   i=tonumber(i);local a={x=tonumber(x),y=tonumber(y),u=tonumber(u),v=tonumber(w)}
   if not i or anchors[i] or not validAnchor(a) then return nil end
   anchors[i]=a
  else
   local k,f=l:match("^S ([%-?%d:]+) ([1-6])$")
   if not sector(k) or s.sites[k] or count>=CAP then return nil end
   s.sites[k]=tonumber(f);count+=1
  end
 end
 if not header then return nil end
 for i=1,#M.districts do if not seen[i] then return nil end end
 if (anchors[1] or anchors[2]) and not M.calibration(anchors[1],anchors[2]) then return nil end
 s.a=anchors[1];s.b=anchors[2];s.pending=anchors[3]
 return s
end
M.decode=decode;M.encode=encode;M.blank=blank
-- Deliberately stylized, bounded game balancing: no real epidemiological model.
-- State categories are mutually exclusive (living uninfected, infected, dead).
function M.advance(s,share)
 local n=clone(s);n.step=math.min(100000000,n.step+1)
 share=math.clamp(tonumber(share) or 0,0,100)/100
 local delta={cases=0,deaths=0,rows={}}
 for i,def in ipairs(M.districts) do
  local r=s.rows[i];local healthy=def[4]-r.infected-r.dead
  local pressure=0;for _,j in ipairs(def[6]) do pressure+=s.rows[j].infected/M.districts[j][4] end
  pressure=pressure/#def[6]
  local cases=math.min(healthy,math.floor((def[5]*share+healthy*(.000008+pressure*.0012+r.infected/def[4]*.002)*share)+.5))
  if r.infected==0 and r.dead==0 and share>0 then cases=math.min(healthy,math.max(cases,math.floor(def[4]*share*(.03+def[5]*.012)))) end
  local deaths=math.min(r.infected,math.floor(r.infected*(.0005+share*.0007)+.5))
  if share==0 then cases=0 end
  n.rows[i]={infected=r.infected+cases-deaths,dead=r.dead+deaths}
  delta.cases+=cases;delta.deaths+=deaths;delta.rows[i]={cases=cases,deaths=deaths}
 end
 return n,delta
end
function M.totals(s)
 local all={population=0,infected=0,dead=0,healthy=0}
 for i,d in ipairs(M.districts) do local v=s.rows[i];all.population+=d[4];all.infected+=v.infected;all.dead+=v.dead end
 all.healthy=all.population-all.infected-all.dead
 return all
end
function M.summarize(f,s)
 local out={sites={},counts={0,0,0,0,0,0},losses={0,0,0,0,0,0},wars={},verified=f.ready==true,diplomacy=f.warReady==true}
 local claimed=f.ready and f.state.zones or {};local seen={}
 local function add(k,id,confirmed)
  local x,y=sector(k)
  if not x or not F.defs[id] then return end
  seen[k]=true;out.sites[#out.sites+1]={key=k,id=id,confirmed=confirmed,x=(x+.5)*240,y=(y+.5)*240}
  if confirmed then out.counts[id]+=1 end
 end
 for k,id in pairs(claimed) do add(k,id,true) end
 if f.ready then
  for k,id in pairs(s.sites) do if not seen[k] and f:owner(k)==id then add(k,id,false) end end
 end
 table.sort(out.sites,function(a,b)if a.confirmed~=b.confirmed then return a.confirmed end;return a.key<b.key end)
 if out.diplomacy then
  for a=1,4 do for b=a+1,5 do
   local v=f.diplomacy[a..":"..b]
   if v then out.losses[a]+=v.lossA;out.losses[b]+=v.lossB;if v.war then out.wars[#out.wars+1]={a=a,b=b,lossA=v.lossA,lossB=v.lossB,score=v.score} end end
  end end
 end
 return out
end
local function fmt(n)
 local s=tostring(math.floor(math.abs(n)));local a=s:reverse():gsub("(%d%d%d)","%1,"):reverse();return (n<0 and "-" or "")..(a:gsub("^,",""))
end
local function percent(n,total)return math.floor(1000*n/math.max(1,total)+.5)/10 end
local function heat(q)
 q=math.clamp(q,0,1)
 return {math.min(.98,.22+q*1.6),math.max(.18,.85-q*1.25),math.max(.22,.66-q*.9),1}
end
local sections={"DISTRICTS","TRANSMISSION","FACTION DATA","LOCATIONS"}
function M.new(host,factions,notify)
 local r={s=blank(),ready=false,elapsed=0,clock=0,nextLoad=0,dirty=false,history={},index=1,section=1,anim=0,last={cases=0,deaths=0,rows={}},f=factions}
 function r:load()
  if self.ready then return true end
  if self.clock<self.nextLoad or not host.storage then return false end
  self.nextLoad=self.clock+5
  local ok,v=pcall(host.storage.get,KEY);if not ok then return false end
  local s=decode(v);if not s then self.invalid=true;return false end
  self.s=s;self.ready=true;self.invalid=false;return true
 end
 function r:publish(n)
  if not self.ready then return false end
  local ok,v=pcall(host.storage.set,KEY,encode(n));if not ok or v~=true then self.saveFailed=true;return false end
  self.s=n;self.saveFailed=false;self.dirty=false;return true
 end
 function r:observeDeath(rec)
  if not self.ready or not rec or rec.intelDeath then return end
  rec.intelDeath=true;self.s.observed=math.min(1000000000,self.s.observed+1)
  if rec.role=="zombie" then self.s.deadInfected=math.min(self.s.observed,self.s.deadInfected+1) end
  self.dirty=true
 end
 function r:survey()
  local f=self.f;if not self.ready or not f.active or not f.sector then return end
  local k=f.sector;local owner=f:owner(k)
  if not sector(k) or not F.defs[owner] or f.state.zones[k] or self.s.sites[k]==owner then return end
  local total=0;for i=1,6 do total+=(f.localCounts[i] or 0) end
  local count=f.localCounts[owner] or 0
  if count<3 or count*2<=total then return end
  local n=0;for _ in pairs(self.s.sites) do n+=1 end
  if n>=CAP and not self.s.sites[k] then return end
  self.s.sites[k]=owner;self.dirty=true;self.cached=nil
 end
 function r:tick(dt,cfg,outbreak,allowed,visible,gameplay)
  self.anim=(self.anim+math.max(0,math.min(dt,.25)))%1024
  self.clock+=math.max(0,math.min(dt,1))
  if not cfg.enabled or not (cfg.outbreak or visible or self.dirty) then return end
  if not self:load() then return end
  if cfg.outbreak and allowed and outbreak.active and (gameplay or visible) then
   self.elapsed+=math.max(0,math.min(dt,1))
   if self.elapsed>=STEP then
    self.elapsed%=STEP;local n,delta=M.advance(self.s,cfg.outbreakShare)
    if self:publish(n) then
     self.last=delta;self.history[#self.history+1]={cases=delta.cases,deaths=delta.deaths}
     if #self.history>60 then table.remove(self.history,1) end
    end
   end
  elseif self.dirty and self.clock>=(self.flushAt or 0) then self.flushAt=self.clock+10;self:publish(clone(self.s)) end
 end
 function r:close() self.cursor=nil;self.clearConfirm=nil end
 function r:summary()
  local f,s=self.f,self.s;local c=self.cached
  if c and c.state==f.state and c.diplomacy==f.diplomacy and c.sites==s.sites and c.ready==f.ready and c.warReady==f.warReady then return c.value end
  local v=M.summarize(f,s);self.cached={state=f.state,diplomacy=f.diplomacy,sites=s.sites,ready=f.ready,warReady=f.warReady,value=v};return v
 end
 function r:sectionCount()
  if self.section==3 then return #F.defs end
  if self.section==4 then return math.max(1,#self:summary().sites) end
  return #M.districts
 end
 function r:input(X,position,protected)
  local b=X.bind
  if self.cursor then
   if b("context") then self.cursor=nil;return end
   if b("remove") then
    if not self.clearConfirm then self.clearConfirm=true;notify("Confirm map calibration reset");return end
    local n=clone(self.s);n.a=nil;n.b=nil;n.pending=nil
    if self:publish(n) then self.cursor=nil;self.clearConfirm=nil;notify("Map calibration cleared") end
    return
   end
   if b("left") then self.cursor.u=math.max(0,self.cursor.u-.01)
   elseif b("right") then self.cursor.u=math.min(1,self.cursor.u+.01)
   elseif b("up") then self.cursor.v=math.max(0,self.cursor.v-.01)
   elseif b("down") then self.cursor.v=math.min(1,self.cursor.v+.01)
   elseif b("confirm") then
    if protected or not self.ready or not position then return end
    local x,y=position();if not finite(x) or not finite(y) then notify("World position unavailable");return end
    local a={x=x,y=y,u=self.cursor.u,v=self.cursor.v};local n=clone(self.s)
    if not n.pending then n.pending=a
     if self:publish(n) then self.cursor=nil;notify("Anchor 1 saved. Travel diagonally to another known landmark.") end
    else
     if not M.calibration(n.pending,a) then notify("Anchor mismatch: choose a distant landmark diagonally from anchor 1");return end
     n.a=n.pending;n.b=a;n.pending=nil
     if self:publish(n) then self.cursor=nil;notify("Map calibrated. Check against known locations.") end
    end
   end
   return
  end
  if b("left") then self.section=(self.section-2)%#sections+1;self.index=1
  elseif b("right") then self.section=self.section%#sections+1;self.index=1
  elseif b("up") then self.index=(self.index-2)%self:sectionCount()+1
  elseif b("down") then self.index=self.index%self:sectionCount()+1
  elseif self.section==4 and b("pageup") then self.index=math.max(1,self.index-8)
  elseif self.section==4 and b("pagedown") then self.index=math.min(self:sectionCount(),self.index+8)
  elseif self.section==4 and b("context") and not protected and self.ready and self.mapAvailable then self.cursor={u=.5,v=.5};self.clearConfirm=nil
  end
 end
 function r:draw(rect,txt,p,lang,fit,image,line,outbreak,cfg,bindings)
  local s,f=self.s,self.f
  local accent={.39,.86,.85,1};local danger={.98,.34,.38,1};local orange={.99,.64,.32,1}
  local function label(x,y,v,size,c,w,align)txt(x,y,v,fit(v,lang,size,w),c,true,align or 0)end
  local function bar(x,y,w,h,q,c)rect(x,y,w,h,p.dark,2);rect(x,y,w*math.clamp(q,0,1),h,c,2)end
  local function section(x,y,w,h)rect(x,y,w,h,p.panel,5);rect(x+1,y+1,w-2,1,p.border,0)end
  rect(32,66,1536,796,p.background,7)
  txt(50,74,"FIELDKIT / OUTBREAK INTELLIGENCE",26,accent,true)
  txt(1550,80, cfg.outbreak and outbreak.active and "OUTBREAK ACTIVE" or "OUTBREAK PAUSED",14,cfg.outbreak and outbreak.active and accent or p.muted,true,2)
  if not self.ready then
   txt(800,330,self.invalid and "Intelligence save invalid; data preserved" or "Loading intelligence ledger",22,p.warning,true,1);return
  end
  local all=M.totals(s);local sm=self:summary();local cal=M.calibration(s.a,s.b)
  local cards={{"EST. POPULATION",fmt(all.population),p.text},{"UNINFECTED",fmt(all.healthy),accent},{"INFECTED",fmt(all.infected),orange},{"DECEASED",fmt(all.dead),danger},{"INFECTION RATE",percent(all.infected,all.population).."%",heat(all.infected/all.population)}}
  for i,c in ipairs(cards) do local x=50+(i-1)*302;section(x,112,290,64);rect(x,112,3,64,c[3],1);label(x+12,119,c[1],13,p.muted,266);txt(x+12,137,c[2],25,c[3],true) end
  section(50,187,581,637);section(643,187,907,637)
  label(65,195,"LEONIDA / REFERENCE MAP",16,p.text,400)
  txt(616,197,cal and "CALIBRATED" or "UNREFERENCED",13,cal and accent or p.warning,true,2)
  local mx,my,mw,mh=119,220,442,572
  if not self.mapFailed then self.mapAvailable=image(mx,my,mw,mh);if not self.mapAvailable then self.mapFailed=true end else self.mapAvailable=false end
  if self.mapAvailable then
   rect(mx,my,mw,mh,{.015,.055,.065,.22},0)
   local function xy(d)return mx+d[2]*mw,my+d[3]*mh end
   if self.section==2 then
    for i,d in ipairs(M.districts) do
     local x,y=xy(d)
     for _,j in ipairs(d[6]) do if j>i then
      local u,v=xy(M.districts[j]);local rate=s.rows[i].infected/d[4]+s.rows[j].infected/M.districts[j][4]
      if rate>0 then
       line(x,y,u,v,{.97,.47,.28,.25+math.min(.45,rate)},1)
       local t=(self.anim*.20+i*.132+j*.067)%1;rect(x+(u-x)*t-2,y+(v-y)*t-2,4,4,orange,2)
      end
     end end
    end
   end
   if self.section<=2 then
    for i,d in ipairs(M.districts) do
     local x,y=xy(d);local q=s.rows[i].infected/d[4];local c=heat(q);local pulse=math.sin(self.anim*2.5+i)*.5+.5
     local rad=13+q*24+pulse*8;rect(x-rad,y-rad,rad*2,rad*2,{c[1],c[2],c[3],.12+q*.22},rad)
     if i==self.index then rect(x-12,y-12,24,24,p.text,12) end
     rect(x-9,y-9,18,18,c,9);rect(x-4,y-4,8,8,p.dark,4)
     local val=percent(s.rows[i].infected,d[4]).."%";rect(x-23,y+14,46,18,{.024,.047,.05,.90},3);txt(x,y+15,val,13,c,true,1)
    end
   elseif cal then
    local selected=self.section==4 and sm.sites[self.index]
    for _,site in ipairs(sm.sites) do
     if self.section==4 or site.id==self.index then
      local u,v=M.project(cal,site.x,site.y)
      if u then local x,y=mx+u*mw,my+v*mh;local c=F.defs[site.id].color
       if selected==site then rect(x-9,y-9,18,18,p.text,3) end
       rect(x-6,y-6,12,12,c,2);if not site.confirmed then rect(x-3,y-3,6,6,p.dark,1) end
      end
     end
    end
   else
    rect(mx+12,my+mh-57,mw-24,45,p.dark,4);label(mx+mw/2,my+mh-51,"Calibrate map to overlay verified sectors",14,p.warning,mw-40,1)
    label(mx+mw/2,my+mh-32,"Tactical grid uses actual world coordinates",12,p.text,mw-40,1)
   end
   if self.cursor then
    local x,y=mx+self.cursor.u*mw,my+self.cursor.v*mh
    line(mx,y,mx+mw,y,{1,1,1,.6},1);line(x,my,x,my+mh,{1,1,1,.6},1)
    rect(x-5,y-5,10,10,p.warning,2)
   end
  else
   label(340,490,"Reference map unavailable",18,p.muted,520,1)
  end
  label(65,802,self.section<=2 and "SIMULATED DISTRICTS / NOT ENGINE CENSUS" or "SOLID: CLAIMED   OUTLINE: SURVEYED",12,p.muted,552)
  for i,name in ipairs(sections) do local x=655+(i-1)*220;rect(x,198,215,34,i==self.section and p.selected or p.card,4);if i==self.section then rect(x,229,215,3,accent,1) end;label(x+107.5,207,name,15,i==self.section and accent or p.muted,202,1) end
  local rows=self.last.rows
  if self.section==1 then
   label(665,245,"DISTRICT",13,p.muted,210);label(1060,245,"POPULATION",13,p.muted,118,2);label(1200,245,"INFECTED",13,orange,120,2);label(1320,245,"DECEASED",13,danger,115,2);label(1528,245,"INFECTION %",13,p.muted,175,2)
   for i,d in ipairs(M.districts) do
    local y=266+(i-1)*43;local v=s.rows[i];local q=v.infected/d[4];local c=heat(q)
    rect(655,y,883,39,i==self.index and p.selected or p.card,3);rect(655,y,3,39,c,1)
    label(665,y+9,d[1],16,p.text,280);txt(1060,y+9,fmt(d[4]),15,p.text,true,2);txt(1200,y+9,fmt(v.infected),15,orange,true,2);txt(1320,y+9,fmt(v.dead),15,danger,true,2)
    bar(1340,y+14,123,9,q,c);txt(1528,y+9,percent(v.infected,d[4]).."%",15,c,true,2)
   end
   local i=math.clamp(self.index,1,#M.districts);local d=M.districts[i];local v=s.rows[i];local rate=rows[i] or {cases=0,deaths=0}
   section(655,705,883,108);label(668,713,d[1],18,accent,420)
   txt(668,741,"Uninfected: "..fmt(d[4]-v.infected-v.dead),16,p.text,false)
   txt(668,768,"New cases / min: "..fmt(rate.cases*12),16,orange,true)
   txt(1120,741,"Mortality: "..percent(v.dead,d[4]).."%",16,danger,false)
   txt(1120,768,"Deaths / min: "..fmt(rate.deaths*12),16,danger,true)
  elseif self.section==2 then
   label(668,247,"TRANSMISSION / LAST 5 MINUTES",17,accent,720)
   txt(668,276,"New cases / min: "..fmt(self.last.cases*12),20,orange,true)
   txt(1120,276,"Deaths / min: "..fmt(self.last.deaths*12),20,danger,true)
   local gx,gy,gw,gh=675,315,842,177;local max=1
   for _,v in ipairs(self.history) do max=math.max(max,v.cases,v.deaths) end
   for i=0,4 do rect(gx,gy+gh*i/4,gw,1,p.border,0) end
   local bw=gw/60
   for i,v in ipairs(self.history) do local x=gx+(60-#self.history+i-1)*bw;local a=v.cases/max*gh;local b=v.deaths/max*gh
    if a>0 then rect(x,gy+gh-a,bw*.53,a,orange,1) end;if b>0 then rect(x+bw*.56,gy+gh-b,bw*.38,b,danger,1) end
   end
   if #self.history==0 then label(gx+gw/2,gy+70,"Awaiting first live sample",16,p.muted,600,1) end
   txt(gx,500,"-5 min",12,p.muted,false);txt(gx+gw,500,"NOW",12,p.muted,true,2)
   label(668,531,"CONFIRMED TRACKED DEATHS",16,p.text,550)
   txt(668,556,fmt(s.observed).."  /  "..fmt(s.deadInfected).." infected",24,accent,true)
   label(668,590,"Observed deaths are separate from modeled population estimates",14,p.muted,850)
   for i,d in ipairs(M.districts) do local x=655+((i-1)%2)*442;local y=623+math.floor((i-1)/2)*36;local v=rows[i] or {cases=0,deaths=0}
    rect(x,y,433,31,i==self.index and p.selected or p.card,3);label(x+9,y+7,d[1],13,p.text,230);txt(x+421,y+7,"+"..fmt(v.cases*12).."  /  -"..fmt(v.deaths*12),13,p.muted,true,2)
   end
  elseif self.section==3 then
   label(668,246,f.war and "WARFARE ACTIVE" or "WARFARE PAUSED",16,f.war and orange or p.muted,500)
   txt(1527,248,"Live survey / saved warfare ledger",13,p.muted,false,2)
   for i,d in ipairs(F.defs) do
    local y=275+(i-1)*54;rect(655,y,883,50,self.index==i and p.selected or p.card,4);rect(655,y,4,50,d.color,2)
    label(667,y+6,d.name,16,d.color,290)
    txt(667,y+29,(f.active and fmt(f.counts[i] or 0) or "—").." nearby",13,p.muted,false)
    txt(1120,y+8,(sm.verified and fmt(sm.counts[i]) or "—").." claims",16,p.text,true,2)
    txt(1527,y+8,(sm.diplomacy and i~=6 and fmt(sm.losses[i]) or "—").." war losses",16,p.warning,true,2)
   end
   local id=math.clamp(self.index,1,#F.defs);local def=F.defs[id]
   label(668,611,def.name.." / RELATIONS",17,def.color,585)
   txt(1527,611,"Reputation: "..(f.ready and f:rep(id) or "—"),15,p.text,true,2)
   local j=0
   for i,other in ipairs(F.defs) do if i~=id then
    j+=1;local y=637+(j-1)*31;local score,state,war=f:relation(id,i)
    if not sm.diplomacy and id~=6 and i~=6 then state="NOT LOADED";score="—";war=false end
    rect(655,y,883,28,p.card,3);label(668,y+6,other.name,14,other.color,350);label(1180,y+6,state,14,war and danger or accent,320,2);txt(1526,y+6,tostring(score),14,p.text,true,2)
   end end
  else
   local site=sm.sites[math.clamp(self.index,1,math.max(1,#sm.sites))]
   label(668,245,"FACTION SECTORS / OUTPOSTS",16,accent,570)
   txt(1528,247,fmt(#sm.sites).." verified records",13,p.muted,true,2)
   local first=math.max(1,math.min(self.index-3,math.max(1,#sm.sites-7)))
   for i=first,math.min(#sm.sites,first+7) do local v=sm.sites[i];local y=272+(i-first)*35;local d=F.defs[v.id]
    rect(655,y,495,32,site==v and p.selected or p.card,3);rect(655,y,3,32,d.color,1);label(665,y+7,d.short or d.name,13,d.color,230);txt(960,y+7,v.key,14,p.text,true,2);label(1141,y+7,v.confirmed and "CLAIMED" or "SURVEYED",12,p.muted,160,2)
   end
   if not site then label(665,289,"No confirmed or surveyed faction sites yet",15,p.muted,470) end
   local cx,cy=sector(site and site.key or f.sector)
   label(1170,272,"TACTICAL GRID / N",14,p.muted,360)
   rect(1170,294,352,246,p.dark,4)
   if cx then
    local known={};for _,v in ipairs(sm.sites) do known[v.key]=v end
    for yy=-3,3 do for xx=-3,3 do local x=1235+(xx+3)*32;local y=304+(3-yy)*32;local v=known[(cx+xx)..":"..(cy+yy)]
     rect(x,y,30,30,p.border,1);rect(x+1,y+1,28,28,v and F.defs[v.id].color or p.dark,1)
     if v and not v.confirmed then rect(x+5,y+5,20,20,p.dark,1) end
     if xx==0 and yy==0 then rect(x+11,y+11,8,8,p.text,2) end
    end end
   else label(1346,396,"No surveyed position",13,p.muted,325,1) end
   label(668,564,site and ("SECTOR "..site.key) or "SECTOR DETAILS",18,accent,500)
   if site then
    txt(668,597,"X "..fmt(site.x).."   Y "..fmt(site.y),18,p.text,true)
    label(668,624,site.confirmed and "Saved warfare capture" or "Observed local faction majority",15,p.muted,820)
   end
   label(668,655,"Sectors are 240 m holdings, not spawned headquarters.",14,p.muted,850)
   label(668,684,cal and "Map placement uses your two-point calibration." or "Map calibration is optional; world sector coordinates are exact.",14,p.muted,850)
   if bindings then
    label(668,714,bindings("context").."  Map calibration",15,p.warning,850)
    if self.cursor then
     label(668,742,self.s.pending and "Anchor 2: align cursor with current landmark" or "Anchor 1: align cursor with current landmark",15,p.text,850)
     label(668,768,bindings("confirm").." Confirm  /  "..bindings("context").." Cancel  /  "..bindings("remove").." Reset twice",14,p.warning,850)
    elseif self.s.pending then label(668,742,"First anchor saved. Travel to a distant diagonal landmark.",15,p.warning,850) end
   end
  end
  local status=self.saveFailed and "Storage refused update; previous ledger retained" or "SIMULATION: 5s refresh   |   FACTIONS: existing survey and warfare ledger"
  label(50,838,status,13,self.saveFailed and p.warning or p.muted,1030)
  if bindings then label(1548,838,bindings("left").." / "..bindings("right").." Sections   "..bindings("up").." / "..bindings("down").." Select",13,p.muted,470,2) end
 end
 return r
end
return M

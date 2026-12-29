local Colony=require("@/fieldkit_colony")
local Polish=require("@/fieldkit_polish")
-- Persistent off-screen companion assignments. Uses the existing backpack
-- journal, Party actor release, and verified cash/unique trade weapon pipeline.
local E={limit=12}
E.defs={
 {"Scavenging",300,3500,1,1},{"Resource collection",360,5000,1,1},
 {"Reconnaissance",420,6500,1,2},{"Medical support",480,8500,1,2},
 {"Settlement defense",600,12000,2,3},{"Vehicle recovery",720,15000,2,3},
 {"Research missions",900,21000,2,4},{"Bounty hunting",1200,32000,3,5},
 {"Supply transportation",540,10000,2,2},{"Territory patrols",780,18000,2,4},
}
local function int(v,a,b)return type(v)=="number" and v==math.floor(v) and v>=a and v<=b end
function E.copy(p,n)
 if not p.expeditions then return end
 n.expeditions={};for id,a in pairs(p.expeditions) do n.expeditions[id]=table.clone(a) end
end
function E.encode(p,lines)
 local ids={};for id in pairs(p.expeditions or {}) do ids[#ids+1]=id end;table.sort(ids)
 for _,id in ipairs(ids) do local a=p.expeditions[id]
  lines[#lines+1]=string.format("EX,%d,%d,%d,%d,%d,%d,%d",id,a.kind,a.level,a.tier,a.seed,a.left,a.stage)
 end
end
function E.decode(p,line)
 local id,k,l,t,s,left,st=line:match("^EX,(%d+),(%d+),(%d+),(%d+),(%d+),(%d+),(%d+)$")
 id,k,l,t,s,left,st=tonumber(id),tonumber(k),tonumber(l),tonumber(t),tonumber(s),tonumber(left),tonumber(st)
 if not int(id,1,1000000000) or not E.defs[k] or not int(l,1,100) or not int(t,1,3) or not int(s,1,2147483646) or not int(left,0,E.defs[k][2]) or not int(st,0,2) or (st>0 and left~=0) then return false end
 p.expeditions=p.expeditions or {};local n=0;for _ in pairs(p.expeditions) do n=n+1 end
 if n>=E.limit or p.expeditions[id] then return false end
 p.expeditions[id]={kind=k,level=l,tier=t,seed=s,left=left,stage=st};return true
end
function E.away(p,id)
 local a=p and p.expeditions and p.expeditions[id];return a~=nil and a.left>0
end
function E.quote(kind,level,tier)
 local d=E.defs[kind];if not d then return end
 return math.floor(d[3]*(1+(level-1)*.015+(tier-1)*.2)/100)*100,d[4]
end
function E.roll(a,i)
 -- Stable reward quality: skill/assignment increase the chance of rare guns.
 local r=(a.seed*48271+i*16807)%2147483647
 local n=r%100+math.floor((a.level-1)/5)+(a.tier-1)*4+(E.defs[a.kind][5]-1)*5
 local tier=n>=112 and 6 or n>=91 and 5 or n>=72 and 4 or n>=52 and 3 or n>=28 and 2 or 1
 return tier,r
end
function E.new(B,party,cb)
 local r={page=false,member=1,kind=1,focus=1,elapsed=0}
 local function get()return cb.get()end
 local function assign(p,id,a)
  local n=B.copy(p);n.expeditions=n.expeditions or {};n.expeditions[id]=a;return cb.commit(n)
 end
 local function usable()
  return party.active and party.store.ready and party.store:verify() and get()~=nil and (not cb.ready or cb.ready())
 end
 function r:available(id)
  local p=get();return p and p.expeditions and p.expeditions[id]
 end
 function r:away(id)return E.away(get(),id) end
 function r:dispatch(id,kind)
  if not usable() or not E.defs[kind] then cb.notice("Expedition unavailable");return false end
  local p=get();if p.pending or self:available(id) then return false end
  local m=party.store.members[id];if not m or m.state~="A" or not party:canExpedition(id) then cb.notice("Select an available survivor");return false end
  local count=0;for _ in pairs(p.expeditions or {}) do count=count+1 end
  if count>=E.limit then cb.notice("Collect expedition rewards to free deployment space");return false end
  local profile=Colony.profile(p,id)
  local a={kind=kind,level=m.level,tier=party:tier(m.model),seed=math.random(1,2147483646),left=math.ceil(E.defs[kind][2]/(1+require("@/fieldkit_hideout").expeditionBoost(p)+profile.skill/200)),stage=0}
  if not assign(p,id,a) then cb.notice("Expedition save refused");return false end
  party:sendAway(id);cb.notice("Survivor #"..id.." dispatched: "..E.defs[kind][1]);return true
 end
 function r:tick(dt,key,allowed)
  if key~=self.key then self.key=key;self.elapsed=0 end
  local p=get();if not allowed or not p or p.pending or not p.expeditions then return end
  local soon
  for _,a in pairs(p.expeditions) do if a.left>0 then soon=math.min(soon or a.left,a.left) end end
  if not soon then self.elapsed=0;return end
  self.elapsed=math.min(30,self.elapsed+math.max(0,math.min(dt,1)))
  local n=math.floor(self.elapsed)
  if n<math.min(15,soon) then return end
  local next=B.copy(p);local returned={}
  for id,a in pairs(next.expeditions) do if a.left>0 then a.left=math.max(0,a.left-n);if a.left==0 then returned[#returned+1]=id end end end
  if cb.commit(next) then self.elapsed=self.elapsed-n;for _,id in ipairs(returned) do cb.notice("Survivor #"..id.." returned / rewards ready") end end
 end
 function r:claim(id)
  if not usable() then return false end
  local p=get();local a=self:available(id)
  if not a or a.left>0 or p.pending then return false end
  if a.stage==2 then cb.notice("Cash receipt uncertain; no repeat credit");return false end
  local cash,count=E.quote(a.kind,a.level,a.tier)
  local before,bucket,label=cb.balance()
  if not int(before,0,1000000000000) then cb.notice("Payment account unavailable");return false end
  if a.stage==0 then
   local n,why=cb.weapons(p,a,count)
   if not n then cb.notice(why or "Weapon reward unavailable");return false end
   n.expeditions[id].stage=1
   if not cb.commit(n) then cb.notice("Reward save refused; expedition retained");return false end
   cb.notice(count.." expedition weapons added to trade inventory")
   p=get();a=p.expeditions[id]
  end
  local reservation=table.clone(a);reservation.stage=2
  if not assign(p,id,reservation) then cb.notice("Cash reservation refused; weapons retained");return false end
  local after=cb.credit(bucket,cash);local check=cb.read(bucket)
  if after==before+cash and check==after then
   local done=B.copy(get());done.expeditions[id]=nil;if Colony.canProfile(done,id) then done.companionProfiles=done.companionProfiles or {};local profile=table.clone(Colony.profile(done,id));profile.missions=math.min(1000000,profile.missions+1);profile.loyalty=math.min(100,profile.loyalty+2);profile.morale=math.min(100,profile.morale+3);done.companionProfiles[id]=profile end
   if cb.commit(done) then cb.notice("Expedition complete / +$"..cash.." "..label);return true end
   cb.notice("Cash delivered; receipt save uncertain");return false
  elseif after==before and check==before then
   reservation.stage=1;assign(get(),id,reservation);cb.notice("Cash credit refused; retry pending reward")
  else cb.notice("Cash credit uncertain; receipt locked against duplication") end
  return false
 end
 function r:input(X)
  local rows=party.store:roster()
  self.member=math.clamp(self.member,1,math.max(1,#rows))
  if X.bind("left") or X.bind("right") then self.focus=3-self.focus;self.archive=nil
  elseif X.bind("up") or X.bind("pageup") then self.archive=nil;if self.focus==1 then self.member=math.max(1,self.member-1) else self.kind=math.max(1,self.kind-1) end
  elseif X.bind("down") or X.bind("pagedown") then self.archive=nil;if self.focus==1 then self.member=math.min(math.max(1,#rows),self.member+1) else self.kind=math.min(#E.defs,self.kind+1) end
  elseif X.bind("remove") then
   local m=rows[self.member];local a=m and self:available(m.id)
   if a and a.stage==2 and usable() then
    if self.archive==m.id then self.archive=nil;cb.notice(assign(get(),m.id,nil) and "Uncertain receipt archived; no additional payment" or "Save refused; receipt retained")
    else self.archive=m.id;cb.notice("Press Remove again to archive uncertain cash receipt") end
   end
  elseif X.bind("confirm") then
   local m=rows[self.member];if not m then return end
   local a=self:available(m.id)
   if a then if a.left==0 then self:claim(m.id) else cb.notice("Survivor on expedition") end
   elseif self.focus==2 then self:dispatch(m.id,self.kind)
   else self.focus=2 end
  end
 end
 function r:status(id)
  local a=self:available(id);if not a then return nil end
  if a.left>0 then return "ON EXPEDITION / "..math.ceil(a.left/60).."m" end
  return a.stage==2 and "RECEIPT LOCKED" or "REWARDS READY"
 end
 function r:draw(X,rect,txt,pal)
  local rows=party.store:roster();self.member=math.clamp(self.member,1,math.max(1,#rows))
  local m=rows[self.member];local a=m and self:available(m.id)
  rect(90,66,1420,766,pal.background,7);rect(90,66,1420,4,{.34,.77,.85,1})
  txt(122,93,"FIELDKIT / PARTY / EXPEDITION",28,pal.accent,true,0,810)
  txt(1478,104,"Q / E   LT / RT   PARTY / EXPEDITION / COMPANIONS",14,pal.muted,true,2,510)
  txt(122,143,"Assign survivors to timed off-screen missions. Claim recovered weapons and cash after return.",15,pal.muted)
  Polish.panel(rect,pal,112,181,480,542,false,nil);Polish.panel(rect,pal,604,181,884,542,false,nil)
  txt(134,195,"SURVIVORS",18,self.focus==1 and pal.accent or pal.text,true,0,410)
  txt(628,195,"AVAILABLE ASSIGNMENTS",18,self.focus==2 and pal.accent or pal.text,true,0,770)
  local first=math.floor((self.member-1)/8)*8+1
  for i=first,math.min(#rows,first+7) do
   local v=rows[i];local y=233+(i-first)*59;local sel=i==self.member
   local profile=Colony.profile(get(),v.id);Polish.panel(rect,pal,132,y,440,53,sel,Polish.role(profile.role))
   Polish.portrait(X.polishImage,v.id,52,140,y+4,44)
   txt(196,y+5,X.colony:companionName(v.id,X.RecruitCatalog[party:tier(v.model)].label.." #"..v.id),16,pal.text,true,0,260)
   txt(555,y+5,"Lv "..v.level,14,pal.accent,true,2,94)
   txt(196,y+29,self:status(v.id) or (v.state=="F" and "FALLEN" or "AVAILABLE"),12,pal.muted,true,0,355)
  end
  if #rows==0 then txt(352,347,"Recruit a survivor first",18,pal.muted,true,1,390) end
  for i,d in ipairs(E.defs) do
   local y=228+(i-1)*48;local sel=i==self.kind
   Polish.panel(rect,pal,622,y,848,44,sel,sel and pal.accent or nil)
   Polish.icon(X.polishImage,({"pack","stash","recon","medical","shield","transport","radiation","attack","transport","flag"})[i],634,y+7,28)
   local cash,count=E.quote(i,m and m.level or 1,m and party:tier(m.model) or 1)
   txt(674,y+6,d[1],16,pal.text,true,0,380)
   txt(1447,y+6,math.floor(d[2]/60).."m  /  $"..cash.."  /  "..count.." weapons",15,pal.accent,true,2,410)
   rect(674,y+30,90*d[5],3,{.34,.77,.85,1},2)
  end
  rect(112,735,1376,82,pal.dark,5)
  if a then
   local cash,count=E.quote(a.kind,a.level,a.tier)
   txt(134,746,E.defs[a.kind][1].."  /  "..self:status(m.id).."  /  $"..cash.." + "..count.." weapons",17,pal.accent,true,0,1280)
   txt(134,778,a.left>0 and "Returns automatically to the party when the timer ends." or a.stage==2 and "Unconfirmed cash receipt; DELETE / X twice archives without payment." or "ENTER / A  CLAIM REWARDS  |  Weapons go to trade storage.",14,pal.text,true,0,1280)
  else
   txt(134,746,"Select a survivor, then choose an assignment. Higher levels yield better rewards.",17,pal.accent,true,0,1280)
   txt(134,778,"LEFT / RIGHT panel  |  UP / DOWN selection  |  ENTER / A assign",14,pal.text,true,0,1280)
  end
 end
 return r
end
return E

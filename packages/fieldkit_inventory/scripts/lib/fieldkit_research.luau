-- Project LAZARUS: fictional RPG mutations. All permanent ranks and materials
-- share the player's authoritative backpack transaction and save generation.
local I=require("@/fieldkit_implants")
local R={}
R.samples={
 {id="lazarus_tissue",label="LAZARUS tissue sample",tier="COMMON",color={.62,.78,.68,1}},
 {id="lazarus_mutation",label="LAZARUS mutant strain",tier="RARE",color={.45,.67,1,1}},
 {id="lazarus_core",label="LAZARUS alpha core",tier="LEGENDARY",color={1,.78,.33,1}},
}
R.branches={
 {"Cellular Regeneration","regen",.002,"Maximum HP restored per second",{"Cell Repair","Rapid Recovery","Renewal","Regenerative Matrix","Immortal Tissue"}},
 {"Muscular Adaptation","melee",.08,"Unarmed melee damage",{"Fiber Density","Myofibril Boost","Motor Recruitment","Adaptive Muscle","Titan Fibers"}},
 {"Neural Evolution","xp",.08,"Ordinary progression XP",{"Memory Encoding","Synaptic Growth","Accelerated Learning","Neural Network","Cognitive Ascendant"}},
 {"Skeletal Reinforcement","fracture",.10,"Higher severe-hit fracture threshold",{"Bone Density","Trabecular Matrix","Skeletal Remodeling","Impact Lattice","Unbreakable Frame"}},
 {"Hematological Mutation","bleed",.10,"Reduced native bleeding damage",{"Clot Response","Vascular Repair","Coagulation Matrix","Hemostasis","Crimson Resilience"}},
 {"Viral Adaptation","infection",.06,"Reduced new infection exposure",{"Immune Recognition","Viral Suppression","Antibody Matrix","LAZARUS Symbiosis","Viral Sovereignty"}},
 {"Adrenal Evolution","run",.04,"Running speed (combined cap applies)",{"Adrenal Response","Fast Twitch","Kinetic Adaptation","Reflex Cascade","Velocity"}},
 {"Vital Amplification","maxHealth",.10,"Maximum health (native cap applies)",{"Cardiac Reserve","Vital Tissue","Organ Reinforcement","Durable Host","Eternal Heart"}},
 {"Metabolic Efficiency","staminaUse",.06,"Reduced native stamina depletion",{"Energy Reserve","Oxygen Efficiency","ATP Adaptation","Endurance Matrix","Limitless Metabolism"}},
 {"Combat Adaptation","damage",.08,"Firearm damage with FieldKit combat enabled",{"Fine Motor Control","Combat Reflex","Target Acquisition","Predatory Focus","Apex Hunter"}},
}
R.costs={{3,0,0},{6,1,0},{10,2,0},{15,3,1},{22,5,2}}
R.dropRules={normal={45,1,0,0},fast={60,1,0,0},elite={100,2,1,0},boss={100,5,3,1},hunt={100,8,5,2}}
function R.register(B)
 for _,s in ipairs(R.samples) do
  table.insert(B.supplies,{id=s.id,label=s.label,kind="misc",weight=5,max=500,price=0,sell=0,heal=0,lootOnly=true,research=true,researchColor=s.color,researchTier=s.tier})
 end
end
function R.rank(p,i) return p and p.research and p.research[i] or 0 end
function R.modifiers(p)
 local m={}
 for i,b in ipairs(R.branches) do local n=R.rank(p,i);if n>0 then m[b[2]]=n*b[3] end end
 return m
end
function R.advance(p,B,i)
 local b=R.branches[i];if not p or not b or p.pending then return nil,"Backpack unavailable" end
 local rank=R.rank(p,i);local cost=R.costs[rank+1];if not cost then return nil,"Research complete" end
 for k,s in ipairs(R.samples) do if (p.supplies[s.id] or 0)<cost[k] then return nil,"Insufficient biological samples" end end
 local n=B.copy(p)
 for k,s in ipairs(R.samples) do if cost[k]>0 and not B.take(n,"supply",s.id,cost[k]) then return nil,"Sample debit refused" end end
 n.research[i]=rank+1
 return n,b[5][rank+1]
end
function R.roll(kind,rng)
 local d=R.dropRules[kind] or R.dropRules.normal
 if (rng or math.random)(1,100)>d[1] then return nil end
 return {d[2],d[3],d[4]}
end
function R.ground(p,B,pos,amounts,tag,body)
 if not p or p.pending or not pos or not B.validPosition(pos.x,pos.y,pos.z) or (pos.x==0 and pos.y==0 and pos.z==0) then return end
 local n=p
 for i,s in ipairs(R.samples) do
  -- Never evict existing player or enemy items to make room for research.
  if amounts[i]>0 and #n.ground<B.dropMax then
   local v=B.groundLoot(n,s.id,amounts[i],pos.x,pos.y,pos.z)
   if v then if tag then tag(n,v,body) end;n=v end
  end
 end
 return n~=p and n or nil
end
function R.new(X,B,cfg,get,write,notice)
 local self={index=1,bookIndex=1}
 local function store(pos,amounts,kind,body)
  local p=get()
  if not cfg.backpack or not p then return false end
  if p.pending then X.weaponLoot:deferSupply(store,pos,amounts,kind,body);return false end
  local n=R.ground(p,B,pos,amounts,X.weaponLoot.tag,body)
  if cfg.trauma and cfg.traumaExpanded then n=require("@/fieldkit_trauma").loot(n or p,B,pos,kind,X.weaponLoot.tag,body) or n end
  return n and write(n) or false
 end
 -- The existing death path is deduplicated before invoking this callback;
 -- keep artifact behavior unchanged and evaluate samples separately.
 X.outbreak.onArtifactDeath=function(pos,kind,body)
  if cfg.artifactDrops then X.artifacts:drop(pos,kind,cfg) end
  if cfg.backpack and get() then local a=R.roll(kind);if a then store(pos,a,kind,body) end end
 end
 function self:bind(char,allowed)
  local base=X.artifacts:bind(char,allowed)
  local p=allowed and cfg.backpack and char and get()
  if not p then return base end
  local ranks=p.research or {};local sig=""
  for i=1,#R.branches do sig=sig..(ranks[i] or 0) end
  local implantSig=I.signature(p,cfg.implants)
  if sig=="0000000000" and implantSig=="" then return base end
  sig=sig.."/"..implantSig
  local key=next(base) and base or false
  if self.sig~=sig or self.base~=key or self.char~=char then
   self.sig=sig;self.base=key;self.char=char
   local m=table.clone(base)
   for k,v in pairs(R.modifiers(p)) do
    if k=="staminaUse" then m[k]=math.min(1,(m[k] or 0)+v) else m[k]=(m[k] or 0)+v end
   end
   if implantSig~="" then I.merge(m,I.mods(p)) end
   self.combined=m
  end
  X.artifacts.mods=self.combined
  return self.combined
 end
 function self:input(x,book)
  local key=book and "bookIndex" or "index";local b=x.bind
  local d=b("up") and -1 or b("down") and 1 or b("pageup") and -5 or b("pagedown") and 5 or 0
  if d~=0 then self[key]=(self[key]-1+d)%#R.branches+1;return end
  if book or not b("confirm") then return end
  local p=get();if not cfg.backpack or not p then notice("Backpack unavailable");return end
  local n,msg=R.advance(p,B,self.index)
  if not n then notice(msg);return end
  if x.builder.api.commit(n) then notice("LAZARUS research unlocked: "..msg) else notice("Research save refused; samples retained") end
 end
 function self:draw(rect,txt,p,thumb,book)
  local data=get();local i=book and self.bookIndex or self.index
  local b=R.branches[i];local rank=R.rank(data,i);local total=0
  for k=1,#R.branches do total=total+R.rank(data,k) end
  local a,m,t=p.accent,p.muted,p.text
  local y=book and 218 or 154
  if not book then
   rect(60,70,1480,790,p.background,8);txt(95,93,"FIELDKIT / LAZARUS RESEARCH",28,a,true)
   txt(1500,102,total.." / 50 PROJECTS COMPLETE",18,a,true,2)
  end
  txt(95,y,"BIOLOGICAL MATERIALS",14,m,true)
  for k,s in ipairs(R.samples) do
   local x=95+(k-1)*470
   rect(x,y+23,450,66,p.card,5)
   if thumb then thumb({id=s.id,kind="misc",type="supply"},x+8,y+29,50,s.color) end
   txt(x+68,y+34,s.label,17,t,true);txt(x+68,y+57,s.tier,12,s.color,true)
   txt(x+430,y+42,tostring(data and data.supplies[s.id] or 0),23,s.color,true,2)
  end
  local top=y+103
  for k,v in ipairs(R.branches) do
   local yy=top+(k-1)*39;local n=R.rank(data,k)
   rect(95,yy,510,35,k==i and p.selected or p.card,3)
   txt(108,yy+9,v[1],16,k==i and a or t,true)
   for j=1,5 do rect(460+(j-1)*26,yy+12,20,10,j<=n and a or p.dark,2) end
  end
  rect(624,top,880,390,p.card,5)
  txt(648,top+17,b[1],24,a,true)
  txt(1480,top+24,"RANK "..rank.." / 5",18,t,true,2)
  txt(648,top+54,b[4],16,m,false)
  for j,name in ipairs(b[5]) do
   local yy=top+86+(j-1)*47;local c=R.costs[j]
   rect(648,yy,832,41,j==rank+1 and p.selected or p.dark,3)
   txt(661,yy+10,string.format("%02d  %s",j,name),16,j<=rank and a or t,true)
   txt(1465,yy+10,j<=rank and "COMPLETE" or string.format("%d / %d / %d  SAMPLES",c[1],c[2],c[3]),14,j<=rank and a or m,true,2)
  end
  local function effect(n) local v=n*b[3]*100;return string.format("+%.1f%%",v) end
  txt(648,top+335,"CURRENT  "..effect(rank)..(rank<5 and "     NEXT  "..effect(rank+1) or "     MASTERED"),18,a,true)
  txt(648,top+365,book and "Permanent ranks stack with existing progression." or rank==5 and "ALL RANKS UNLOCKED" or not data and "WAITING FOR BACKPACK" or "ENTER / A  RESEARCH NEXT RANK",15,t,true)
  txt(95,top+405,"Collect samples from infected in Nearby. Elite strains and boss cores unlock higher ranks.",15,m,false)
  txt(95,top+429,"Normal 45% | Fast 60% | Elite / Boss / Fracture guaranteed material rolls (space permitting).",14,m,false)
  if not book then txt(95,top+455,"UP DOWN / D-PAD  SELECT    ENTER / A  RESEARCH    TAB / LB RB  MAIN TAB",15,a,true) else txt(95,top+455,"Q E / LT RT  CODEX SECTION     UP DOWN / D-PAD  SELECT BRANCH",14,a,true) end
 end
 return self
end
return R

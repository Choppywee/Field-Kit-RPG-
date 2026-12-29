-- Optional expanded fictional medical ledger; no native bone, organ or model edits.
local T={}
T.items={
 {"blood_pack","Blood transfusion pack",180,450,8,"Restores blood reserve"},
 {"surgical_kit","Surgical kit",350,500,6,"Treats selected internal trauma or fracture"},
 {"prosthetic_kit","Prosthetic limb kit",2400,800,4,"Restores partial function to a disabled limb"},
 {"lazarus_serum","LAZARUS regeneration serum",0,100,10,"Regenerates selected damaged region"},
 {"lazarus_matrix","LAZARUS reinforcement matrix",0,80,35,"Permanent +5% regional protection (max 5 ranks)"}
}
T.special={}
for _,d in ipairs(T.items) do T.special[d[1]]=true end
function T.register(B)
 for _,d in ipairs(T.items) do
  table.insert(B.supplies,{id=d[1],label=d[2],price=d[3],weight=d[4],max=d[5],kind="medical",heal=0,sell=0,lootOnly=d[3]==0,research=d[3]==0,researchColor={.68,.38,.9,1},researchTier="Rare",traumaDetail=d[6]})
 end
end
function T.stats(p) return p.medical or {blood=1000,skill=0,concussion=0,organ=0} end
function T.region(p,i) return (p.medRegions or {})[i] or {burn=0,infection=0,prosthetic=false,rank=0} end
local function stats(p) p.medical=p.medical or T.stats(p);return p.medical end
local function region(p,i) p.medRegions=p.medRegions or {};p.medRegions[i]=p.medRegions[i] or T.region(p,i);return p.medRegions[i] end
function T.copy(p,n)
 n.medical=p.medical and table.clone(p.medical) or nil;n.medRegions={}
 for i,v in pairs(p.medRegions or {}) do n.medRegions[i]=table.clone(v) end
end
function T.encode(p,lines)
 local m=p.medical;if m then lines[#lines+1]=string.format("MX,%d,%d,%d,%d",m.blood,m.skill,m.concussion,m.organ) end
 for i=1,7 do local r=T.region(p,i);if r.burn>0 or r.infection>0 or r.prosthetic or r.rank>0 then lines[#lines+1]=string.format("MY,%d,%d,%d,%d,%d",i,r.burn,r.infection,r.prosthetic and 1 or 0,r.rank) end end
end
function T.decode(p,line)
 local function valid(v,max) return v and v>=0 and v<=max and v==math.floor(v) end
 if line:sub(1,3)=="MX," then
  local b,s,c,o=line:match("^MX,(%d+),(%d+),(%d+),(%d+)$");b,s,c,o=tonumber(b),tonumber(s),tonumber(c),tonumber(o)
  if p.medical or not valid(b,1000) or not valid(s,100) or not valid(c,100) or not valid(o,100) then return false end
  p.medical={blood=b,skill=s,concussion=c,organ=o};return true
 end
 local i,b,f,k,r=line:match("^MY,(%d+),(%d+),(%d+),([01]),(%d+)$");i,b,f,r=tonumber(i),tonumber(b),tonumber(f),tonumber(r)
 p.medRegions=p.medRegions or {}
 if not valid(i,7) or i<1 or p.medRegions[i] or not valid(b,100) or not valid(f,100) or not valid(r,5) or (k=="1" and i<4) then return false end
 p.medRegions[i]={burn=b,infection=f,prosthetic=k=="1",rank=r};return true
end
function T.hit(p,f,i,fire)
 local m=stats(p)
 if i==1 and f>=.10 then m.concussion=math.min(100,m.concussion+math.floor(f*200+.5)) end
 if (i==2 or i==3) and f>=.14 then m.organ=math.min(100,m.organ+math.floor(f*150+.5)) end
 if fire then local r=region(p,i);r.burn=math.min(100,r.burn+math.max(5,math.floor(f*160))) end
end
function T.pulse(p,B,bleeding)
 local n=B.copy(p);local m=stats(n);local changed=false;local total=0;local infection=0
 for i=1,7 do
  local r=T.region(n,i);local wound=n.injuries[i]
  local b=bleeding and wound and wound.bleed or 0;total=total+b
  if b>0 or r.burn>=25 then
   local wanted=math.min(100,r.infection+(b>=2 and 2 or 1))
   if wanted~=r.infection then region(n,i).infection=wanted;changed=true end
  end
  infection=infection+T.region(n,i).infection
 end
 local reserve=math.clamp(m.blood+(total>0 and -total*5 or 2),0,1000)
 if reserve~=m.blood then m.blood=reserve;changed=true end
 if m.concussion>0 then m.concussion=math.max(0,m.concussion-1);changed=true end
 local strain=(m.blood<400 and (400-m.blood)/400*.025 or 0)+(m.organ>=60 and .012 or 0)+(infection>=100 and .01 or 0)
 return changed and n or p,math.min(.05,strain),changed
end
function T.treat(p,B,M,i,id)
 local n=B.copy(p);local m=stats(n);local r=region(n,i);local w=(n.injuries or {})[i] or {hp=M.regions[i][2],bleed=0,fracture=false};n.injuries[i]=w
 if id=="blood_pack" then
  if m.blood==1000 then return end;m.blood=math.min(1000,m.blood+300+math.floor(m.skill*1.5))
 elseif id=="surgical_kit" then
  local v=i==1 and "concussion" or (i==2 or i==3) and "organ"
  if v and m[v]>0 then m[v]=math.max(0,m[v]-40-math.floor(m.skill/2))
  elseif w.fracture and w.hp>0 then w.fracture=false else return end
 elseif id=="prosthetic_kit" then
  if i<4 or w.hp>0 or r.prosthetic then return end
  r.prosthetic=true;w.fracture=false;w.bleed=0
 elseif id=="lazarus_serum" then
  if w.hp==M.regions[i][2] and not w.fracture and w.bleed==0 and r.burn==0 and r.infection==0 and not r.prosthetic and not (i==1 and m.concussion>0) and not ((i==2 or i==3) and m.organ>0) then return end
  w.hp=M.regions[i][2];w.fracture=false;w.bleed=0;r.burn=0;r.infection=0;r.prosthetic=false
  if i==1 then m.concussion=0 elseif i==2 or i==3 then m.organ=0 end
 elseif id=="lazarus_matrix" then
  if r.rank>=5 then return end;r.rank=r.rank+1
 else return end
 if not B.take(n,"supply",id,1) then return end
 m.skill=math.min(100,m.skill+1);return n
end
function T.full(p,B,M)
 local n=B.copy(p);local m=stats(n);local changed=m.blood<1000 or m.concussion>0 or m.organ>0
 m.blood=1000;m.concussion=0;m.organ=0
 for i,v in ipairs(M.regions) do
  local w=(n.injuries or {})[i];local r=T.region(n,i)
  if w and (w.hp<v[2] or w.bleed>0 or w.fracture) then changed=true end
  if r.burn>0 or r.infection>0 or r.prosthetic then changed=true end
  n.injuries[i]={hp=v[2],bleed=0,fracture=false}
  local q=region(n,i);q.burn=0;q.infection=0;q.prosthetic=false
 end
 return n,changed
end
local classes={}
local function list(k,s) for id in s:gmatch("%S+") do classes[id]=k end end
list("pain","acetaminophen ibuprofen naproxen aspirin prednisone lidocaine morphine codeine ketamine opium kratom heroin hashish weed thc_gummies thc_wax")
list("infection","amoxicillin doxycycline azithromycin antiseptic_wipes")
list("burn","burn_dressing cooling_patch ice_pack wound_gel")
list("bleed","gauze_roll trauma_seal field_sutures compression_wrap trauma_kit")
list("concussion","eye_wash adrenaline")
list("blood","saline_pouch")
list("rest","melatonin zolpidem emergency_blanket")
list("focus","caffeine_tablets adderall modafinil methylphenidate nicotine_gum guarana theobromine cocaine meth mda mdma khat mephedrone rescue_inhaler")
function T.classify(d)
 if not d then return end
 return classes[d.id] or (d.category=="Supplements" and "recovery") or ((d.kind=="drug" or d.category=="Recreational Drugs" or d.category=="Pharmaceuticals") and "impair") or (d.kind=="medical" and d.channel and "recovery")
end
T.details={pain="Temporary injury pain suppression",infection="Reduces simulated wound infection",burn="Reduces regional burn severity",bleed="Reduces light wound bleeding",concussion="Reduces concussion severity",blood="Restores a small blood reserve",rest="Reduces mild internal trauma",focus="Temporarily offsets fatigue penalties",recovery="Supports regional recovery",impair="Temporary impairment during active effect (optional penalties)"}
function T.consume(n,d,M,target)
 local k=T.classify(d);if not k then return false end
 local m=stats(n);local best,score=nil,0
 for i,v in ipairs(M.regions) do
  local r=T.region(n,i);local w=(n.injuries or {})[i]
  local value=k=="infection" and r.infection or k=="burn" and r.burn or k=="bleed" and (w and w.bleed==1 and 1 or 0) or k=="recovery" and (w and w.hp>0 and v[2]-w.hp or 0) or 0
  if (not target or target==i) and value>score then best=i;score=value end
 end
 if best then
  if k=="infection" then local r=region(n,best);r.infection=math.max(0,r.infection-25)
  elseif k=="burn" then local r=region(n,best);r.burn=math.max(0,r.burn-30)
  elseif k=="bleed" then n.injuries[best].bleed=0
  else n.injuries[best].hp=math.min(M.regions[best][2],n.injuries[best].hp+5) end
  return true
 end
 if k=="concussion" and m.concussion>0 then m.concussion=math.max(0,m.concussion-10);return true end
 if k=="blood" and m.blood<1000 then m.blood=math.min(1000,m.blood+75);return true end
 if k=="rest" and m.organ>0 then m.organ=math.max(0,m.organ-5);return true end
 return false
end
function T.penalty(p,active,side)
 local m=T.stats(p);local inj=0;local relief=0;local focus=0;local impair=0
 for i=1,7 do local r=T.region(p,i);inj=inj+(r.burn+r.infection)/700 end
 for _,v in pairs(active or {}) do
  local k=T.classify(v.d)
  if k=="pain" then relief=math.max(relief,.5) elseif k=="focus" then focus=.3 elseif k=="impair" and side then impair=.08 end
 end
 local fatigue=(1-m.blood/1000)*.25+m.concussion*.0015+m.organ*.0015
 local pain=math.min(.22,inj*.2)
 local total=math.min(.45,fatigue*(1-focus)+pain*(1-relief)+impair)
 return total,total*.8,relief
end
function T.loot(p,B,pos,kind,tag,body,rng)
 if not p or p.pending or not pos or not B.validPosition(pos.x,pos.y,pos.z) then return end
 local odds=kind=="hunt" and {100,100} or kind=="boss" and {45,35} or kind=="elite" and {5,3}
 if not odds then return end
 local n=p
 for i,id in ipairs({"lazarus_serum","lazarus_matrix"}) do
  if (rng or math.random)(1,100)<=odds[i] then
   local v=B.groundLoot(n,id,1,pos.x,pos.y,pos.z)
   if v then if tag then tag(n,v,body) end;n=v end
  end
 end
 return n~=p and n or nil
end
return T

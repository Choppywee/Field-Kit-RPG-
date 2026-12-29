-- Optional, persistent local trauma simulation. Native HP remains authoritative.
-- Damage-profile and last-damage-bone names appear in the SDK, but their ABI
-- and player-model safety are not established. Never invoke them by guess.
local T=require("@/fieldkit_trauma")
local M={paidPrice=500}
M.regions={{"Head",35},{"Chest",80},{"Abdomen",70},{"Right arm",60},{"Left arm",60},{"Right leg",65},{"Left leg",65}}
M.items={"bandage","tourniquet","splint","medkit"}
-- All medical actions are visible. Aliases reuse existing supplies and the shared
-- inventory consumption/effect system; no second drug or currency ledger.
local actions={
 {"bandage","Bandage","Light / torso bleeding","bandage"},
 {"tourniquet","Tourniquet","Limb bleeding","tourniquet"},
 {"splint","Splint","Fracture","splint"},
 {"medkit","Heal All / First Aid","Regional + native HP; injuries remain separate","medkit"},
 {"blood_pack","Blood transfusion","Low blood reserve","blood_pack"},
 {"burn_care","Burn care","Selected region: reduces simulated burn","burn_dressing","cooling_patch","wound_gel","ice_pack"},
 {"infection_care","Wound infection","Selected region: reduces local infection","antiseptic_wipes","amoxicillin","doxycycline","azithromycin"},
 {"pain_care","Pain relief","Temporary pain suppression via active effect","acetaminophen","ibuprofen","naproxen","aspirin","lidocaine","morphine"},
 {"concussion_care","Concussion care","Head trauma; uses surgical kit","surgical_kit"},
 {"organ_care","Organ surgery","Internal chest / abdominal trauma; uses surgical kit","surgical_kit"},
 {"prosthetic_kit","Prosthetic","Partially restores disabled limb function","prosthetic_kit"},
 {"lazarus_serum","LAZARUS regeneration","Restores selected region and removes its injuries","lazarus_serum"},
 {"lazarus_matrix","LAZARUS reinforcement","Permanent +5% selected-region protection","lazarus_matrix"},
 {"antidote","Outbreak infection","Clears active Outbreak exposure","antidote"},
 {"saline_care","Blood reserve / saline","Small simulated blood reserve recovery","saline_pouch"},
 {"paid_heal","HEAL ALL / PAID","Full HP, all injuries, infection and blood; keeps permanent upgrades"}
}
local byAction={}
for _,a in ipairs(actions) do byAction[a[1]]=a end
local function get(p,i) return (p and p.injuries and p.injuries[i]) or {hp=M.regions[i][2],bleed=0,fracture=false} end
local function copyRegion(p,i)
 p.injuries=p.injuries or {};local r=table.clone(get(p,i));p.injuries[i]=r;return r
end
function M.damage(p,B,fraction,region,bleeding,fractures,resistance)
 if not region or not M.regions[region] or type(fraction)~="number" or fraction~=fraction or fraction<=0 then return end
 local n=B.copy(p);local r=copyRegion(n,region)
 local loss=math.max(1,math.floor(fraction*240+.5))
 r.hp=math.max(0,r.hp-loss)
 if bleeding and fraction>=.025 then r.bleed=math.max(r.bleed,(fraction>=.12 or r.hp==0) and 2 or 1) end
 if fractures and region>=4 and (fraction>=.12*(1+(resistance or 0)) or r.hp<=M.regions[region][2]*.3*(1-(resistance or 0))) then r.fracture=true end
 return n
end
function M.deteriorate(p,B)
 local n=B.copy(p);local total=0
 for i=1,#M.regions do
  local r=get(p,i)
  if r.bleed>0 then local w=copyRegion(n,i);w.hp=math.max(0,w.hp-w.bleed);total=total+w.bleed end
 end
 return n,total
end
function M.treatment(p,B,i,item,nativeNeedsHeal)
 if not M.regions[i] or not table.find(M.items,item) then return end
 local r=get(p,i);local cap=M.regions[i][2]
 if item=="bandage" and (r.bleed==0 or (r.bleed==2 and i>=4)) or item=="tourniquet" and (i<4 or r.bleed==0) or item=="splint" and (not r.fracture or r.hp==0) then return end
 local n=B.copy(p)
 if item=="medkit" then
  local changed=nativeNeedsHeal==true
  for k,v in ipairs(M.regions) do
   local w=get(p,k)
   if w.hp<v[2] then copyRegion(n,k).hp=v[2];changed=true end
  end
  if not changed then return end
 else
  local w=copyRegion(n,i)
  if item=="bandage" or item=="tourniquet" then w.bleed=0 elseif item=="splint" then w.fracture=false end
 end
 if not B.take(n,"supply",item,1) then return end
 return n
end
function M.penalties(p,expanded,relief)
 local legs,arms=0,0
 for i=4,7 do
  local r=get(p,i);local v=r.hp==0 and ((expanded and T.region(p,i).prosthetic) and .12 or .35) or ((1-r.hp/M.regions[i][2])*.12*(1-(relief or 0)))+(r.fracture and .18 or 0)
  if i>=6 then legs=legs+v else arms=arms+v end
 end
 return math.min(.55,legs),math.min(.55,arms)
end
-- Both rendering and navigation use the same sparse four-column grid.
function M.cell(items,k) return items[k]=="paid_heal" and 16 or k end
function M.treatmentMove(items,k,dx,dy)
 local cell=M.cell(items,k);local row,col=math.floor((cell-1)/4),(cell-1)%4
 local best,score
 for j in ipairs(items) do
  local c=M.cell(items,j);local r,x=math.floor((c-1)/4),(c-1)%4
  local dist
  if dx~=0 and r==row and (x-col)*dx>0 then dist=math.abs(x-col)
  elseif dy~=0 and (r-row)*dy>0 then dist=math.abs(r-row)*4+math.abs(x-col) end
  if dist and (not score or dist<score) then best,score=j,dist end
 end
 return best
end
function M.new(call,notify,api,cfg,X)
 local s={index=1,action=1,focus="treatment",clock=0,sequence=0,bleedClock=0,slow=0,melee=0}
 function s:expanded() return cfg.trauma and cfg.traumaExpanded end
 function s:detail(id) local d=api.B.byId[id];return d and (T.special[id] or (cfg.trauma and (self:expanded() or table.find(M.items,id))) or id=="tourniquet") and d.traumaDetail end
 function s:intercept(id) return table.find(M.items,id)~=nil or T.special[id] end
 function s:consume(n,d,i) return self:expanded() and T.consume(n,d,M,i) end
 function s:canConsume(p,d,i) return self:expanded() and T.consume(api.B.copy(p),d,M,i) end
 function s:options()
  local items=table.clone(M.items)
  if self:expanded() then for i=5,#actions-1 do items[#items+1]=actions[i][1] end end
  items[#items+1]="paid_heal";return items
 end
 -- Choose an owned, ready supply from the action's alternatives. The
 -- name and count shown in the card are the exact item the action will use.
 function s:supply(id,p)
  local a=byAction[id];if not a or not a[4] then return end
  local fallback
  for j=4,#a do
   local k=a[j]
   if p and (p.supplies[k] or 0)>0 then
    fallback=fallback or k
    if not (X and X.effects and X.effects.wait and X.effects.wait[k]) then return k end
   end
  end
  return fallback or a[4]
 end
 function s:availability(id,p,i)
  if not p then return false,"SAVE UNAVAILABLE" end
  if id=="paid_heal" then return true,"$"..M.paidPrice.." / "..(X and X.paymentLabel and X.paymentLabel() or "Wallet") end
  local item=self:supply(id,p);local count=p.supplies[item] or 0
  if not cfg.trauma and id~="antidote" then return false,"ENABLE ADVANCED MEDICAL" end
  local w=get(p,i);local q=T.region(p,i);local m=T.stats(p)
  local exposure=X and X.outbreak and X.outbreak.exposure or 0
  local need= id=="bandage" and w.bleed>0 and not (w.bleed==2 and i>=4)
   or id=="tourniquet" and i>=4 and w.bleed>0
   or id=="splint" and w.fracture and w.hp>0
   or id=="medkit" and ((self.hp or 0)<(self.max or 0) or exposure>0)
   or (id=="blood_pack" or id=="saline_care") and m.blood<1000
   or id=="burn_care" and q.burn>0
   or id=="infection_care" and q.infection>0
   or id=="pain_care"
   or id=="concussion_care" and m.concussion>0
   or id=="organ_care" and m.organ>0
   or id=="prosthetic_kit" and i>=4 and w.hp==0 and not q.prosthetic
   or id=="lazarus_serum" and (w.hp<M.regions[i][2] or w.fracture or w.bleed>0 or q.burn>0 or q.infection>0 or q.prosthetic or i==1 and m.concussion>0 or (i==2 or i==3) and m.organ>0)
   or id=="lazarus_matrix" and q.rank<5
   or id=="antidote" and X and X.outbreak and cfg.outbreakInfection and X.outbreak.active and exposure>0
  if id=="medkit" and not need then for j,v in ipairs(M.regions) do if get(p,j).hp<v[2] then need=true;break end end end
  local status=count==0 and "NO SUPPLY" or X and X.effects and X.effects.wait and X.effects.wait[item] and "COOLDOWN" or not need and "NOT NEEDED" or "READY"
  return status=="READY",status,count,item
 end
 function s:strain(ped,before,after)
  if self.ped==ped and self.last and before>=after then self.last=math.max(after,self.last-(before-after)) end
 end
 function s:paid()
  if not X or not X.debit or not self.actor then notify("Full recovery unavailable");return end
  local p=api.get();if not p then notify("Medical storage unavailable");return end
  local a,hp=call("ENTITY::GET_ENTITY_HEALTH","h->i32",self.actor)
  local b,max=call("ENTITY::GET_ENTITY_MAX_HEALTH","h,b->i32",self.actor,false)
  if not a or not b or type(hp)~="number" or type(max)~="number" or hp<=0 or max<=0 then notify("Health unavailable");return end
  local n,changed=T.full(p,api.B,M)
  local exposure=X.outbreak and X.outbreak.exposure or 0
  if not changed and hp>=max and exposure<=0 then self.confirm=nil;notify("Already fully recovered");return end
  local account=X.paymentLabel and X.paymentLabel() or "Wallet"
  if not self.confirm or self.confirm.ped~=self.actor or self.confirm.account~=account then
   self.confirm={ped=self.actor,account=account};notify("Confirm full recovery for $"..M.paidPrice.." via "..account);return
  end
  self.confirm=nil
  local receipt=X.debit(M.paidPrice);if not receipt then return end
  local function set(v)
   call("ENTITY::SET_ENTITY_HEALTH","h,i32,u64,u64,b,b->",self.actor,v,"0x0000000000000000","0x0000000000000000",false,false)
   local yes,actual=call("ENTITY::GET_ENTITY_HEALTH","h->i32",self.actor);return yes and actual==v
  end
  if (hp<max and not set(max)) or not api.commit(n) then
   local restored=hp>=max or set(hp);local refunded=X.refund(receipt)
   notify(restored and refunded and "Recovery refused; payment refunded" or "Recovery rollback uncertain; check health and balance");return
  end
  if exposure>0 and X.outbreak then X.outbreak:treat(100) end
  self.hp=max;self.last=max;self.lastMax=max;self.slow=0;self.melee=0;self.bleedClock=0
  notify("Full recovery complete / $"..M.paidPrice.." via "..receipt.label)
 end
 function s:paceBonus(base) if self.slow<=0 then return base end;return (1+math.clamp(base,0,.7))*(1-self.slow)-1 end
 function s:suspend() self.last=nil;self.lastMax=nil;self.slow=0;self.melee=0;self.actor=nil;self.ped=nil;self.damageSource=nil;self.confirm=nil;self.active=false end
 function s:tick(dt,ped,allowed)
  local p=api.get()
  self.actor=ped;self.active=allowed==true
  if allowed then self.confirm=nil end
  if not cfg.trauma or not p or not ped then self.last=nil;self.lastMax=nil;self.slow=0;self.melee=0;return end
  if self.ped~=ped then self.last=nil;self.lastMax=nil;self.bleedClock=0;self.damageSource=nil;self.ped=ped end
  local a,hp=call("ENTITY::GET_ENTITY_HEALTH","h->i32",ped)
  local b,max=call("ENTITY::GET_ENTITY_MAX_HEALTH","h,b->i32",ped,false)
  if not a or not b or type(hp)~="number" or type(max)~="number" or hp<=0 or max<=0 then self.last=nil;self.lastMax=nil;self.slow=0;self.melee=0;self.active=false;return end
  self.hp=hp;self.max=max
  if not allowed then self.last=nil;self.lastMax=nil;self.slow=0;self.melee=0;return end
  -- Observe native net HP loss; no second direct hit damage is applied.
  if self.last and self.lastMax==max and hp<self.last then
   local f=math.min(1,(self.last-hp)/max)
   -- User-requested random location, no fabricated native hit location.
   local region=math.random(1,#M.regions)
   -- Small loss while running without fresh evidence of trauma is not a wound.
   -- Native stamina/exhaustion HP and survival strain are not refunded or amplified.
   local fire=false;local exertion=false
   if X then
    local a,b=call("FIRE::IS_ENTITY_ON_FIRE","h->b",ped);fire=a and b==true
    local okSource,src=call("ENTITY::GET_LAST_ENTITY_TO_DAMAGE_ENTITY","h->h",ped)
    local fresh=okSource and type(src)=="string" and #src==16 and src~=ped and src:find("[^%z]") and src~=self.damageSource
    self.damageSource=src
    if f<.05 and not fire and not fresh then
     local ok,x,y,z=call("ENTITY::GET_ENTITY_VELOCITY","h,i32->v3",ped,-1)
     local st,stamina=call("PED::_GET_PED_STAMINA","h->f32",ped)
     exertion=ok and type(x)=="number" and type(y)=="number" and type(z)=="number" and x*x+y*y>8 and math.abs(z)<1.3
       and (f<=.025 or (st and type(stamina)=="number" and stamina<=15))
    end
   end
   if not exertion then
    local rank=self:expanded() and T.region(p,region).rank or 0
    local n=M.damage(p,api.B,f*(1-rank*.05),region,cfg.traumaBleeding,cfg.traumaFractures,X and X.am and X.am.fracture)
    if n and self:expanded() then T.hit(n,f,region,fire) end
    if n and (self.write or api.commit)(n) then p=n;notify(M.regions[region][1].." injured (simulated trauma)") end
   end
  end
  self.last=hp;self.lastMax=max
  self.bleedClock=self.bleedClock+math.min(dt,.25)
  if self.bleedClock>=5 then
   self.bleedClock=0
   local n,total=p,0
   if cfg.traumaBleeding then n,total=M.deteriorate(p,api.B) end
   local extra,changed=0,false
   if self:expanded() then n,extra,changed=T.pulse(n,api.B,cfg.traumaBleeding) end
   local needed=total>0 or changed
   if not needed or (self.write or api.commit)(n) then
    if needed then p=n end
    local drain=math.min(.08,total*.006)*(1-(X and X.am and X.am.bleed or 0))+extra
    if drain>0 then
     local target=math.max(0,hp-math.max(1,math.floor(max*drain+.5)))
     if call("ENTITY::SET_ENTITY_HEALTH","h,i32,u64,u64,b,b->",ped,target,"0x0000000000000000","0x0000000000000000",false,false) then
      local ok,v=call("ENTITY::GET_ENTITY_HEALTH","h->i32",ped)
      if ok and type(v)=="number" then self.last=v;self.hp=v else self.last=nil end
     end
    end
   end
  end
  self.slow,self.melee=0,0
  if cfg.traumaPenalties then
   local extra,arm,relief=0,0,0
   if self:expanded() then extra,arm,relief=T.penalty(p,X and X.effects and X.effects.active,cfg.sideEffects) end
   self.slow,self.melee=M.penalties(p,self:expanded(),relief)
   self.slow=math.min(.65,1-(1-self.slow)*(1-extra));self.melee=math.min(.65,1-(1-self.melee)*(1-arm))
  end
 end
 function s:apply(item,i,auto)
  if item=="paid_heal" then self:paid();return true end
  self.confirm=nil
  -- Actions with an anatomical target use the exact selected region. Head
  -- and organ treatment explicitly address their global trauma ledgers.
  if item=="concussion_care" or item=="organ_care" then
   if not self:expanded() then notify("Enable Expanded medical in Settings");return true end
   local ready,status=self:availability(item,api.get(),i or 1)
   if not ready then notify(status);return true end
   return self:apply("surgical_kit",item=="concussion_care" and 1 or i==3 and 3 or 2,false)
  end
  if item=="burn_care" or item=="infection_care" or item=="pain_care" or item=="saline_care" or item=="antidote" then
   if item~="antidote" and not self:expanded() then notify("Enable Expanded medical in Settings");return true end
   local p=api.get()
   local ready,status,_,supply=self:availability(item,p,i or 1)
   if not ready or not api.use then notify(status or "Treatment unavailable");return true end
   local target=(item=="burn_care" or item=="infection_care") and i or nil
   api.use(supply,false,target)
   return true
  end
  if T.special[item] then
   if not self:expanded() then notify("Enable Expanded medical in Settings");return true end
   local p=api.get();if not p then notify("Medical storage unavailable");return true end
   if auto then
    -- Choose most affected eligible region, or lowest reinforcement rank.
    local best,score=nil,-1
    for k=1,7 do local w=get(p,k);local r=T.region(p,k);local m=T.stats(p)
     if T.treat(p,api.B,M,k,item) then
      local value=item=="lazarus_matrix" and 5-r.rank or (M.regions[k][2]-w.hp)+(w.hp==0 and 150 or 0)+r.burn+r.infection+(w.fracture and 20 or 0)+(k==1 and m.concussion or (k==2 or k==3) and m.organ or 0)
      if value>score then best=k;score=value end
     end
    end
    i=best
   end
   local n=i and T.treat(p,api.B,M,i,item)
   if n and api.commit(n) then notify(api.B.byId[item].label.." applied / "..M.regions[i][1]) else notify("No eligible injury, missing supply, or save refused") end
   return true
  end
  if not cfg.trauma then if not auto or item=="tourniquet" then notify("Enable Advanced injuries in Settings");return true end;return false end
  local p=api.get();if not p then notify("Medical storage unavailable");return true end
  if auto and item~="medkit" then
   local best=-1;i=nil
   for k=1,#M.regions do local r=get(p,k);local v=item=="bandage" and ((r.bleed==2 and k>=4) and 0 or r.bleed) or item=="tourniquet" and (k>=4 and r.bleed or 0) or item=="splint" and (r.fracture and r.hp>0 and 1 or 0) or 0
    if v>best and v>0 then best=v;i=k end
   end
   if not i then if item=="splint" or item=="tourniquet" then notify("No eligible injury");return true end;return false end
  end
  local max,hp
  if item=="medkit" and self.actor then
   local a,v=call("ENTITY::GET_ENTITY_HEALTH","h->i32",self.actor);local b,m=call("ENTITY::GET_ENTITY_MAX_HEALTH","h,b->i32",self.actor,false)
   if a and b and type(v)=="number" and type(m)=="number" and v>0 and m>0 then hp=v;max=m end
  end
  local infection=X and cfg.outbreak and cfg.outbreakInfection and X.outbreak.active and X.outbreak.exposure>0
  local n=M.treatment(p,api.B,i or 1,item,(hp and max and hp<max) or (item=="medkit" and infection))
  if not n then notify("Treatment not needed, missing supply, or use tourniquet for heavy limb bleeding");return true end
  if self:expanded() then
   n.medical=n.medical or T.stats(n);n.medical.skill=math.min(100,n.medical.skill+1)
   if item=="medkit" then for _,r in pairs(n.medRegions or {}) do r.prosthetic=false end end
  end
  if not api.commit(n) then notify("Treatment save refused; supply retained");return true end
  if infection and (item=="bandage" or item=="medkit") then X.outbreak:treat((item=="medkit" and 50 or 20)*(1+((X.talentMods or {}).treatment or 0))) end
  if item=="medkit" then
   local message="All regional condition restored; bleeding/fractures need separate treatment"
   if hp and max and hp<max then
    local yes=call("ENTITY::SET_ENTITY_HEALTH","h,i32,u64,u64,b,b->",self.actor,max,"0x0000000000000000","0x0000000000000000",false,false)
    local ok,v=call("ENTITY::GET_ENTITY_HEALTH","h->i32",self.actor)
    if yes and ok and v==max then self.hp=v;self.last=v else message=message.." (native heal unconfirmed)" end
   end
   notify(message)
  else notify(M.regions[i][1].." — "..(item=="splint" and "fracture stabilized" or "bleeding stopped")) end
  return true
 end
 function s:input(X,story)
  local items=self:options();self.action=math.clamp(self.action,1,#items)
  local dx,dy=0,0
  if X.bind("up") or X.bind("pageup") then dy=-1
  elseif X.bind("down") or X.bind("pagedown") then dy=1
  elseif X.bind("left") then dx=-1 elseif X.bind("right") then dx=1 end
  if dx~=0 or dy~=0 then
   self.confirm=nil
   if self.focus=="region" then
    if dx==1 or (dy==1 and self.index==#M.regions) then self.focus="treatment"
    elseif dy~=0 then self.index=math.clamp(self.index+dy,1,#M.regions) end
   else
    local nextAction=M.treatmentMove(items,self.action,dx,dy)
    if nextAction then self.action=nextAction
    elseif dy==-1 then self.focus="region" end
   end
  elseif not story and X.bind("context") then self.action=#items;self.focus="treatment";self.confirm=nil
  elseif X.bind("confirm") then
   if self.focus=="region" then self.focus="treatment";self.confirm=nil
   else self:apply(items[self.action],self.index,false) end
  end
 end
 local function picture(UI,scale,ox,oy,x,y,w,h)
  if not UI.draw_image then return false end
  local ok,v=pcall(UI.draw_image,"fieldkit_assets/medical/body.png",ox+x*scale,oy+y*scale,w*scale,h*scale,1,1,1,1);return ok and v==true
 end
 local function conditionColor(w,cap,q)
  if w.hp==0 then return {.8,.04,.07,1} end
  if w.bleed>0 or q and q.burn>0 then return {.96,.27,.18,1} end
  if q and q.infection>0 then return {.82,.42,.82,1} end
  if w.fracture or w.hp/cap<.7 then return {.95,.69,.22,1} end
  if w.hp<cap then return {.72,.83,.36,1} end
  return {.35,.78,.57,1}
 end
 function s:hud(rect,txt,pal,UI,scale,ox,oy)
  if not cfg.trauma or not cfg.traumaHUD or not self.active then return end
  local p=api.get();if not p then return end
  -- Small med scan, to the right of native minimap and left of XP/karma.
  local x,y,w,h=405,755,102,116
  picture(UI,scale,ox,oy,x,y,w,h)
  local marks={{.5,.10},{.5,.27},{.5,.43},{.31,.40},{.69,.40},{.45,.73},{.55,.73}}
  local bleeds,fractures,lost=0,0,0
  for i,v in ipairs(M.regions) do
   local a=marks[i];local r=get(p,i);local color=conditionColor(r,v[2],self:expanded() and T.region(p,i))
   if r.hp<v[2] or r.bleed>0 or r.fracture or self:expanded() and (T.region(p,i).burn>0 or T.region(p,i).infection>0) then rect(x+w*a[1]-8,y+h*a[2]-9,16,18,{color[1],color[2],color[3],.38},8) end
   rect(x+w*a[1]-3,y+h*a[2]-3,6,6,color,3)
   if r.bleed>0 then bleeds=bleeds+1 end
   if r.fracture then fractures=fractures+1 end
   if i>=4 and r.hp==0 then lost=lost+1 end
  end
  if self.hp and self.max then txt(x+w+5,y+4,self.hp.."/"..self.max,12,pal.text or {1,1,1,1},true) end
  if bleeds>0 then txt(x+w+5,y+22,"BLEED "..bleeds,12,{.96,.27,.18,1},true) end
  if fractures>0 then txt(x+w+5,y+39,"FRACTURE "..fractures,12,pal.warning,true) end
  if lost>0 then txt(x+w+5,y+56,"LOST "..lost,12,{.96,.27,.18,1},true) end
  if self:expanded() then
   local m=T.stats(p);txt(x+w+5,y+75,"BLOOD "..math.floor(m.blood/10).."%",12,pal.text or {1,1,1,1},true)
   if m.concussion>0 or m.organ>0 then txt(x+w+5,y+91,"TRAUMA",12,pal.warning,true) end
  end
 end
 function s:draw(rect,txt,pal,UI,scale,ox,oy)
  local p=api.get();local total,maximum=0,0
  rect(90,66,1420,766,pal.background,7);rect(90,66,1420,4,pal.accent)
  txt(120,90,"FIELDKIT / MEDICAL",30,pal.accent,true)
  txt(1480,99,cfg.trauma and "TRAUMA MONITOR / ACTIVE" or "TRAUMA MONITOR / DISABLED",18,pal.text,true,2)
  txt(120,142,"NATIVE HEALTH  "..(self.hp or "—").." / "..(self.max or "—").."   •   Randomized regional trauma",15,pal.muted,false)
  if X and X.radiation and cfg.radiation then txt(1480,142,X.radiation:summary(),15,pal.warning,true,2) end
  if p and self:expanded() then
   local m=T.stats(p);local _,_,relief=T.penalty(p,X and X.effects and X.effects.active,cfg.sideEffects)
   txt(120,163,("BLOOD %d%%   |   CONCUSSION %d%%   |   ORGAN TRAUMA %d%%   |   MEDICAL PROFICIENCY %d/100   |   PAIN RELIEF %d%%"):format(math.floor(m.blood/10),m.concussion,m.organ,m.skill,math.floor(relief*100)),14,pal.accent,true)
  end
  rect(112,181,536,410,pal.panel,6);rect(660,181,828,410,pal.panel,6)
  if self.focus=="region" then rect(660,181,828,3,pal.accent);rect(660,181,3,410,pal.accent) end
  local art=picture(UI,scale,ox,oy,212,189,336,364)
  local positions={{379,221},{379,290},{379,350},{319,329},{439,329},{360,447},{398,447}}
  for i,v in ipairs(M.regions) do
   local w=get(p,i);local fraction=w.hp/v[2];total=total+w.hp;maximum=maximum+v[2]
   local col=conditionColor(w,v[2],p and self:expanded() and T.region(p,i))
   local a=positions[i]
   local tint={col[1],col[2],col[3],.35}
   rect(a[1]-19,a[2]-19,38,38,i==self.index and col or tint,19)
   rect(a[1]-13,a[2]-13,26,26,pal.dark,13)
   txt(a[1],a[2]-7,tostring(i),12,col,true,1)
   if not art then txt(a[1],a[2]+23,v[1],12,pal.muted,true,1) end
   local y=189+(i-1)*56
   rect(677,y,794,51,i==self.index and pal.selected or pal.card,4)
   txt(690,y+7,v[1]:upper(),15,pal.text,true)
   txt(1456,y+7,w.hp.." / "..v[2],16,col,true,2)
   rect(690,y+27,340,6,pal.dark,2);rect(690,y+27,340*fraction,6,col,2)
   local state=w.hp==0 and (i>=4 and "LIMB LOST / DISABLED" or "CRITICAL") or w.hp<v[2] and "INJURED" or "STABLE"
   if w.bleed>0 then state=state.."  |  "..(w.bleed==2 and "HEAVY BLEED" or "BLEEDING") end
   if w.fracture then state=state.."  |  FRACTURE" end
   if p and self:expanded() then local q=T.region(p,i)
    if q.burn>0 then state=state.." | BURN "..q.burn.."%" end
    if q.infection>0 then state=state.." | INFECTION "..q.infection.."%" end
    if q.prosthetic then state=state.." | PROSTHETIC" end
    if q.rank>0 then txt(1040,y+24,"+"..tostring(q.rank*5).."% protection",12,pal.accent,true) end
   end
   txt(1456,y+34,state,13,col,true,2)
  end
  txt(380,570,p and ("CONDITION  "..total.." / "..maximum) or "WAITING FOR SAVE",18,pal.accent,true,1)
  rect(112,602,1376,226,pal.dark,5)
  local items=self:options();self.action=math.clamp(self.action,1,#items)
  for k,id in ipairs(items) do
   local a=byAction[id];local cell=M.cell(items,k);local x=124+((cell-1)%4)*340;local y=609+math.floor((cell-1)/4)*44
   local ready,status,count,item=self:availability(id,p,self.index)
   local selected=k==self.action and self.focus~="region"
   local paid=id=="paid_heal"
   local col=paid and {1,.93,.98,1} or selected and pal.accent or ready and pal.text or pal.muted
   local bg=paid and (selected and {.72,.22,.47,1} or {.46,.13,.30,1}) or selected and pal.selected or pal.card
   rect(x,y,330,39,bg,4)
   if paid then rect(x,y,5,39,{1,.48,.77,1},2) end
   txt(x+10,y+3,a[2],16,col,true)
   local sub=paid and status or ((api.B.byId[item] and api.B.byId[item].label or item or "").." x"..(count or 0).."  /  "..status)
   txt(x+10,y+21,sub,12,paid and {1,.83,.93,1} or ready and pal.accent or pal.muted,false)
  end
  local id=items[self.action]
  local title=id=="paid_heal" and (self.confirm and "CONFIRM AGAIN — full recovery / $"..M.paidPrice or "PAID FULL RECOVERY — press Enter/A twice. No kit required.") or byAction[id][3]
  txt(128,793,self.focus=="region" and "BODY REGION SELECTED" or title,15,pal.accent,true)
  txt(128,812,self.focus=="region" and ("Selected: "..M.regions[self.index][1]) or id=="paid_heal" and "Restores all conditions and infection; preserves research, implants, and permanent reinforcement." or ("Selected: "..M.regions[self.index][1].."   |   "..self.action.."/"..#items.." treatments   |   Enter/A apply"),13,pal.muted,false)
  txt(800,854,self.focus=="region" and "UP/DOWN REGION  •  RIGHT / ENTER / A TREATMENTS" or "ARROWS / D-PAD MOVE  •  UP FROM TOP: REGIONS  •  ENTER / A APPLY",14,pal.muted,true,1)
 end
 return s
end
return M

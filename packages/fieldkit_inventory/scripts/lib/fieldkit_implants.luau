-- Original LAZARUS biomechanical progression. Stable local IDs never reach game natives.
local I={cap=1000}
I.tiers={"Basic","Uncommon","Rare","Epic","Legendary"}
I.colors={{.59,.65,.65,1},{.35,.83,.48,1},{.28,.65,.97,1},{.72,.42,.95,1},{.99,.76,.26,1}}
I.slots={
 {"Neural","Cognitive core",{"Synapse Link","Reflex Node","Cortex Weave","Oracle Kernel","Eternal Mind"},{{"xp","Experience",2.0}}},
 {"Optics","Targeting",{"Sight Chip","Spectral Lens","Hawkeye Array","Phantom Optic","Event Horizon"},{{"damage","Firearm damage",1.5}}},
 {"Cardiac","Vital organs",{"Pulse Assist","Heart Mesh","Vital Core","Phoenix Heart","Undying Engine"},{{"maxHealth","Maximum health",2},{"regen","HP / second",.025}}},
 {"Vascular","Circulation",{"Flow Valve","Oxygen Relay","Artery Nexus","Titan Circulation","Perpetual Flow"},{{"maxStamina","Maximum stamina",1.5},{"staminaUse","Stamina conservation",.75}}},
 {"Dermal","Skin and armor",{"Flex Mesh","Kevlar Lattice","Carapace","Aegis Membrane","Immortal Shell"},{{"resist","Damage resistance",.45}}},
 {"Arms","Muscular system",{"Grip Servo","Myomer Fiber","Force Coil","Titan Tendons","Worldbreaker"},{{"melee","Melee damage",2}}},
 {"Legs","Locomotion",{"Step Assist","Stride Link","Vector Tendons","Velocity Frame","Mercury Drive"},{{"run","Run speed",.65}}},
 {"Immune","Biological defense",{"Cell Filter","Immune Relay","Marrow Engine","Lazarus Guard","Genesis Matrix"},{{"infection","Infection resistance",.55},{"bleed","Bleeding resistance",.55},{"fracture","Fracture resistance",.5}}},
}
local prices={5000,18000,50000,125000,250000}
local factor={.14,.25,.42,.68,1}
local function valid(s,t) return I.slots[s] and I.tiers[t] end
local function key(s,t) return s*10+t end
function I.level(p,s,t) return p and p.implants and p.implants[key(s,t)] or 0 end
function I.active(p,s) return p and p.implantActive and p.implantActive[s] or 0 end
function I.price(s,t) return valid(s,t) and prices[t]+(s-1)*500 end
function I.stats(s,t,l)
 local out={};if not valid(s,t) or l<1 then return out end
 local f=factor[t]*(.2+.8*(math.min(l,I.cap)/I.cap)^.65)
 for _,v in ipairs(I.slots[s][4]) do out[v[1]]=v[3]*f end
 return out
end
function I.quote(p,s,t,qty)
 if not valid(s,t) then return end
 local l=I.level(p,s,t);if l<1 or l>=I.cap then return end
 local n=math.min(I.cap-l,math.max(1,math.floor(qty or 1)))
 local price=n*(250+t*150)+t*30*(n*l+n*(n-1)/2)
 return math.floor(price),l+n
end
function I.copy(p,n) n.implants=table.clone(p.implants or {});n.implantActive=table.clone(p.implantActive or {}) end
function I.encode(p,lines)
 for s=1,#I.slots do
  for t=1,#I.tiers do local l=I.level(p,s,t);if l>0 then lines[#lines+1]=string.format("IM,%d,%d,%d",s,t,l) end end
  local t=I.active(p,s);if t>0 then lines[#lines+1]=string.format("IA,%d,%d",s,t) end
 end
end
function I.decode(p,line)
 p.implants=p.implants or {};p.implantActive=p.implantActive or {}
 if line:sub(1,3)=="IM," then
  local s,t,l=line:match("^IM,(%d+),(%d+),(%d+)$");s,t,l=tonumber(s),tonumber(t),tonumber(l)
  if not valid(s,t) or not l or l<1 or l>I.cap or p.implants[key(s,t)] then return false end
  p.implants[key(s,t)]=l;return true
 end
 local s,t=line:match("^IA,(%d+),(%d+)$");s,t=tonumber(s),tonumber(t)
 if not valid(s,t) or p.implantActive[s] then return false end
 p.implantActive[s]=t;return true
end
function I.validate(p)
 for s,t in pairs(p.implantActive or {}) do if I.level(p,s,t)<1 then return false end end
 return true
end
function I.purchase(p,B,s,t)
 if not p or p.pending or not valid(s,t) or I.level(p,s,t)>0 then return end
 local n=B.copy(p);n.implants[key(s,t)]=1
 if I.active(n,s)==0 then n.implantActive[s]=t end
 return n,I.price(s,t)
end
function I.upgrade(p,B,s,t,n)
 if not p or p.pending then return end
 local cost,l=I.quote(p,s,t,n);if not cost then return end
 local next=B.copy(p);next.implants[key(s,t)]=l;return next,cost
end
function I.equip(p,B,s,t)
 if not p or p.pending or not I.slots[s] or t~=0 and I.level(p,s,t)<1 then return end
 local n=B.copy(p);n.implantActive[s]=t~=0 and t or nil;return n
end
function I.signature(p,enabled)
 if not enabled then return "" end
 local a={}
 for s=1,#I.slots do local t=I.active(p,s);if t>0 then a[#a+1]=s..":"..t..":"..I.level(p,s,t) end end
 return table.concat(a,";")
end
function I.mods(p)
 local m={}
 for s=1,#I.slots do local t=I.active(p,s);if t>0 then for k,v in pairs(I.stats(s,t,I.level(p,s,t))) do m[k]=(m[k] or 0)+v end end end
 return m
end
function I.merge(m,bonuses)
 local caps={resist=.75,infection=.65,bleed=.85,fracture=.85,staminaUse=1,run=.7}
 for k,v in pairs(bonuses) do
  local base=m[k] or 0;m[k]=math.max(base,math.min(caps[k] or 100,base+v))
 end
end
function I.offer(s,t)
 return {type="implant",kind="misc",slot=s,tier=t,hash=0x7F020000+key(s,t),id="implant_"..s.."_"..t,label=I.slots[s][3][t],art="implant_"..s.."_"..t,price=I.price(s,t),rarity=I.tiers[t]}
end
function I.goods(rows,p)
 if not p then return end
 for s=1,#I.slots do for t=1,#I.tiers do if I.level(p,s,t)==0 then rows[#rows+1]=I.offer(s,t) end end end
end
function I.description(s,t,l)
 local a={};local m=I.stats(s,t,l)
 for _,v in ipairs(I.slots[s][4]) do a[#a+1]=v[2].." +"..string.format("%.1f%%",100*m[v[1]]) end
 return table.concat(a,"  /  ")
end
function I.new(B,X,cfg,api,pay,notice)
 local self={slot=1,tier=1,amount=1}
 function self:goods(rows) if cfg.implants and cfg.shop and cfg.backpack then I.goods(rows,api.get()) end end
 function self:buy(row)
  if not cfg.implants or not cfg.shop or not cfg.backpack then return false end
  local p=api.get();if not p or not valid(row.slot,row.tier) then return false end
  local n,cost=I.purchase(p,B,row.slot,row.tier)
  if not n or cost~=row.price then notice("Implant already owned or offer changed");return false end
  return pay(n,cost,row.label)
 end
 function self:input(X)
  local b=X.bind;local p=api.get();local s,t=self.slot,self.tier
  if b("up") or b("down") then self.slot=(s-1+(b("up") and -1 or 1))%#I.slots+1;self.tier=math.max(1,I.active(p,self.slot));self.confirm=nil
  elseif b("left") or b("right") then self.tier=(t-1+(b("left") and -1 or 1))%#I.tiers+1;self.confirm=nil
  elseif b("pageup") or b("pagedown") then self.amount=self.amount==1 and 10 or self.amount==10 and 100 or 1;self.confirm=nil
  elseif b("remove") and p then
   local n=I.equip(p,B,s,0);if n and api.commit(n) then notice("Implant slot disabled") end;self.confirm=nil
  elseif b("context") and p then
   if not cfg.implants or not cfg.shop then notice("Enable implants and shop to upgrade");return end
   local n,cost=I.upgrade(p,B,s,t,self.amount);if not n then notice("Purchase implant first, or maximum level reached");return end
   local sign="upgrade:"..s..":"..t..":"..I.level(p,s,t)..":"..self.amount..":"..X.paymentLabel()
   if self.confirm~=sign then self.confirm=sign;notice("Confirm upgrade: $"..cost);return end
   self.confirm=nil;pay(n,cost,I.slots[s][3][t].." level "..I.level(n,s,t))
  elseif b("confirm") and p then
   if not cfg.implants then notice("Implants disabled in Settings");return end
   if I.level(p,s,t)>0 then
    local n=I.equip(p,B,s,t);if n and api.commit(n) then notice("Implant enabled") end;self.confirm=nil
   elseif cfg.shop then
    local row=I.offer(s,t);local sign="buy:"..s..":"..t..":"..X.paymentLabel()
    if self.confirm~=sign then self.confirm=sign;notice("Confirm purchase: $"..row.price);return end
    self.confirm=nil;self:buy(row)
   end
  end
 end
 function self:draw(rect,txt,pal,thumb,UI,scale,ox,oy)
  local p=api.get();local a,m,fg=pal.accent,pal.muted,pal.text
  rect(62,67,1476,765,pal.background,7);rect(62,67,1476,4,a)
  txt(91,91,"FIELDKIT / LAZARUS IMPLANTS",28,a,true)
  txt(1507,100,cfg.implants and "BIOMECHANICAL NETWORK / ONLINE" or "IMPLANTS DISABLED",15,m,true,2)
  rect(84,148,873,638,pal.panel,7);rect(973,148,542,638,pal.panel,7)
  if UI.draw_image then pcall(UI.draw_image,"fieldkit_assets/medical/body.png",ox+300*scale,oy+196*scale,390*scale,535*scale,.56,.85,.79,.74) end
  -- Two distinct banks of slots, linked to the original FieldKit anatomical scan.
  local pos={{104,191,484,235},{713,191,504,240},{104,345,490,345},{713,345,510,383},{104,499,440,430},{713,499,616,425},{104,653,470,615},{713,653,516,560}}
  for s,slot in ipairs(I.slots) do
   local v=pos[s];local x,y=v[1],v[2];local t=I.active(p,s);local l=t>0 and I.level(p,s,t) or 0
   local col=t>0 and I.colors[t] or m;local selected=s==self.slot
   rect(x,y,222,105,selected and pal.selected or pal.card,5);rect(x,y,4,105,selected and a or col,2)
   txt(x+11,y+8,slot[1]:upper(),15,selected and a or fg,true)
   if t>0 then
    thumb(I.offer(s,t),x+10,y+32,62,col)
    txt(x+78,y+33,I.tiers[t],13,col,true);txt(x+78,y+54,"LV "..l,16,fg,true);rect(x+78,y+84,130,4,pal.dark,2);rect(x+78,y+84,130*l/I.cap,4,col,2)
   else txt(x+14,y+44,"EMPTY / OFFLINE",15,m,true) end
   rect(v[3]-5,v[4]-5,10,10,selected and a or col,5)
   local edge=x<300 and x+222 or x
   rect(math.min(edge,v[3]),v[4],math.abs(edge-v[3]),2,{col[1],col[2],col[3],.36})
  end
  local s,t=self.slot,self.tier;local slot=I.slots[s];local l=I.level(p,s,t);local current=I.active(p,s)
  local col=I.colors[t];txt(995,170,slot[1]:upper().." / "..slot[2],19,a,true)
  for j=1,5 do
   local y=213+(j-1)*65;local row=I.offer(s,j);local lvl=I.level(p,s,j)
   rect(989,y,510,58,j==t and pal.selected or pal.card,5);rect(989,y,4,58,I.colors[j],2)
   thumb(row,1000,y+4,50,I.colors[j]);txt(1058,y+6,row.label,16,fg,true)
   txt(1058,y+29,I.tiers[j]..(current==j and " / ENABLED" or ""),13,I.colors[j],true)
   txt(1483,y+20,lvl>0 and "LV "..lvl or "$"..row.price,15,fg,true,2)
  end
  local cost,project=I.quote(p,s,t,self.amount)
  txt(996,553,l>0 and "CURRENT  /  LEVEL "..l.." / 1000" or "PURCHASE  /  LEVEL 1",17,col,true)
  local base,target=I.stats(s,t,math.max(l,1)),I.stats(s,t,project or math.max(l,1))
  for j,v in ipairs(slot[4]) do
   local y=582+(j-1)*41;local k=v[1]
   txt(996,y,v[2],14,m,true)
   local val=project and string.format("%.1f%% → %.1f%%  (+%.2f)",100*base[k],100*target[k],100*(target[k]-base[k])) or string.format("+%.1f%%",100*base[k])
   txt(1484,y,val,15,col,true,2);rect(996,y+20,485,4,pal.dark,2);rect(996,y+20,485*(project or math.max(1,l))/I.cap,4,col,2)
  end
  if project then txt(996,721,"Upgrade +"..(project-l).."  /  $"..cost,18,a,true)
  else txt(996,721,l>0 and "Maximum upgrade level" or "Purchase in this tab or Shop > Implants",16,a,true) end
  txt(996,753,self.confirm and "CONFIRM AGAIN / "..X.paymentLabel() or "Y / RMB upgrade   •   X / DEL disable",14,self.confirm and col or m,true)
  txt(800,810,"UP/DOWN SLOT   |   LEFT/RIGHT TIER   |   ENTER/A BUY OR ENABLE   |   PGUP/PGDN STEP   |   TAB/LB RB PAGE",14,m,true,1)
 end
 return self
end
return I

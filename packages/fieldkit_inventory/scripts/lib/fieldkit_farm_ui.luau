-- Agriculture UI: two independently addressable 6x6 grids; remappable inputs.
local A=require("@/fieldkit_farm")
local C=require("@/fieldkit_colony")
local P=require("@/fieldkit_polish")
local Toggle=require("@/fieldkit_toggle_ui")
local M={}
local actions={"TEND / COLLECT","ASSIGN WORKER","UPGRADE","REMOVE PLOT"}
local function name(s,i)return i==0 and "MANUAL CARE" or s.people[i] and (s.people[i].name or C.personName(i,s.seed)) or "MANUAL CARE" end
local function same(a,b)return a and b and a==b end
function M.new(B,cb)
 local r={slot=1,mode="grid",kind=1,action=1,worker=0,supplyRow=1,quantity=2}
 function r:reset()self.mode="grid";self.quote=nil;self.supplyRow=1;self.quantity=2 end
 function r:input(X)
  local p=cb.get();if not p or not p.colony then self:reset();return end
  local s=p.colony;local i=self.slot;local t=A.tile(s,i);local b=X.bind
  local dx=b("left") and -1 or b("right") and 1 or 0
  local dy=b("up") and -1 or b("down") and 1 or 0
  if self.quote and not cb.ready() then self.quote=nil end
  if b("context") then
   self.quote=nil
   self.mode=self.mode=="grid" and "supplies" or self.mode=="worker" and "actions" or "grid"
   return
  end
  if self.mode=="supplies" then
   local row=self.supplyRow;local a=A.stock(s)
   if dy~=0 then self.supplyRow=(row-1+dy)%10+1;self.quote=nil;return end
   if dx~=0 then
    self.quote=nil
    if row<=4 then self.quantity=math.clamp(self.quantity+dx,1,#A.quantities)
    elseif row<=8 and cb.ready() then
     local n=B.copy(p);local v=A.ensure(n.colony);local i=row-4
     local idx=1;for k,q in ipairs(A.thresholds) do if q<=a.min[i] then idx=k end end
     v.min[i]=A.thresholds[math.clamp(idx+dx,1,#A.thresholds)]
     cb.commit(n,"Farm preferences saved")
    end
    return
   end
   if not b("confirm") or not cb.ready() then return end
   local n=B.copy(p)
   if row==10 then
    local v=A.ensure(n.colony);v.account=(v.account+1)%3;self.quote=nil;cb.commit(n,"Farm preferences saved");return
   end
   if row==9 then
    local v=A.ensure(n.colony);v.auto=not v.auto;self.quote=nil
    cb.commit(n,"Farm preferences saved");return
   end
   if row>4 then return end
   local qty=A.quantities[self.quantity];local account=a.account==1 and "Wallet" or a.account==2 and "BUCK ME" or X.paymentLabel and X.paymentLabel() or "Wallet"
   local price=A.buy(n.colony,row,qty)
   if not price then self.quote=nil;cb.notice("Farm stock full");return end
   local q="supply:"..s.seed..":"..row..":"..qty..":"..account..":"..a.items[row]
   if not same(q,self.quote) then self.quote=q;cb.notice("Confirm farm purchase");return end
   self.quote=nil
   if C.valid(n) and #B.encode(n)<=B.maxBytes then cb.purchase(n,price,"Farm supplies",A.payment(s))
   else cb.notice("Save refused; original data retained") end
   return
  end
  if self.mode=="grid" then
   if dx~=0 or dy~=0 then self.slot=A.move(i,dx,dy);self.quote=nil;return end
   if b("confirm") then self.mode=t and "actions" or "catalog";self.kind=1;self.action=1;self.quote=nil end
   return
  end
  if self.mode=="catalog" then
   if t then self:reset();return end
   if dx~=0 or dy~=0 then self.kind=(self.kind-1+(dy~=0 and dy or dx))%6+1;self.quote=nil;return end
   if not b("confirm") or not cb.ready() then return end
   local d=A.catalog(i)[self.kind];local account=X.paymentLabel and X.paymentLabel() or "Wallet"
   local q="plant:"..s.seed..":"..i..":"..self.kind..":"..d[2]..":"..account
   if not same(q,self.quote) then self.quote=q;cb.notice("Confirm farm purchase");return end
   self.quote=nil;local n=B.copy(p)
   if A.plant(n.colony,i,self.kind) and C.valid(n) and #B.encode(n)<=B.maxBytes then
    if cb.purchase(n,d[2],"Farm plot") then self:reset() end
   else cb.notice("Save refused; original data retained") end
   return
  end
  if not t then self:reset();return end
  if self.mode=="worker" then
   if dx~=0 or dy~=0 then self.worker=(self.worker+(dy~=0 and dy or dx))%(#s.people+1);return end
   if b("confirm") and cb.ready() then
    local n=B.copy(p)
    if A.assign(n.colony,i,self.worker) then if cb.commit(n,"Farm assignment saved") then self.mode="actions" end
    else cb.notice("Worker unavailable or at assignment limit") end
   end
   return
  end
  if dx~=0 or dy~=0 then self.action=(self.action-1+(dx~=0 and dx or dy))%4+1;self.quote=nil;return end
  if not b("confirm") or not cb.ready() then return end
  local n=B.copy(p);local nt=A.tile(n.colony,i)
  if self.action==1 then
   self.quote=nil
   if A.ready(i,t) then
    if A.harvest(n,i,B,C.stashLimit,C.stashTypes) then cb.commit(n,"Farm harvest stored")
    else cb.notice("Farm storage full") end
   elseif A.tend(n.colony,i) then cb.commit(n,"Care queued for next cycle")
   else cb.notice("Care already queued") end
  elseif self.action==2 then self.mode="worker";self.worker=t.worker;self.quote=nil
  elseif self.action==3 then
   if t.level>=A.maxLevel then cb.notice("Farm maximum level");return end
   if i<=36 then
    local price=A.upgradeCost(i,t);local account=X.paymentLabel and X.paymentLabel() or "Wallet"
    local q="upgrade:"..s.seed..":"..i..":"..t.kind..":"..t.level..":"..price..":"..account
    if not same(q,self.quote) then self.quote=q;cb.notice("Confirm farm purchase");return end
    self.quote=nil
    if A.upgrade(n.colony,i) and C.valid(n) and #B.encode(n)<=B.maxBytes then cb.purchase(n,price,"Farm irrigation") end
   else
    if not A.ready(i,t) then cb.notice("Breeding requires a ready herd");return end
    local q="breed:"..s.seed..":"..i..":"..t.kind..":"..t.level
    if not same(q,self.quote) then self.quote=q;cb.notice("Confirm herd breeding");return end
    self.quote=nil
    if A.breed(n.colony,i) then cb.commit(n,"Herd expanded") else cb.notice("NEEDS SUPPLIES") end
   end
  else
   local q="remove:"..s.seed..":"..i..":"..t.kind..":"..t.level
   if not same(q,self.quote) then self.quote=q;cb.notice("Confirm plot removal");return end
   self.quote=nil;n.colony.farm[i]=nil
   if cb.commit(n,"Farm plot cleared") then self:reset() end
  end
 end
 local function art(i,t)
  if not t then return i<=36 and "farm_soil" or "farm_pen" end
  local d=A.def(i,t)
  if i>36 then return "farm_"..d[5] end
  local stage=A.ready(i,t) and 3 or t.progress>0 and 2 or 1
  return "farm_"..d[5].."_"..stage
 end
 local function label(rect,txt,p,x,y,w,label,value,col)
  txt(x,y,label,12,p.muted,true,0,w)
  txt(x,y+17,value,16,col or p.text,true,0,w)
 end
 function r:supplyDraw(rect,txt,p,X,s)
  local a=A.stock(s);local demand=A.demand(s)
  local green={.53,.83,.49,1};local amber={.9,.72,.35,1}
  P.panel(rect,p,90,268,1420,515,false,p.accent)
  txt(108,280,"FARM SUPPLIES",25,p.accent,true,0,700)
  local account=a.account==1 and "Wallet" or a.account==2 and "BUCK ME" or X.paymentLabel and X.paymentLabel() or "Wallet"
  txt(1490,282,"PAYMENT ACCOUNT",14,p.muted,true,2,280)
  P.panel(rect,p,1155,302,337,36,self.supplyRow==10,self.supplyRow==10 and p.accent or nil)
  txt(1170,311,a.account==0 and "GLOBAL ACCOUNT" or "FARM ACCOUNT",13,p.muted,true,0,180)
  txt(1476,310,account,16,p.text,true,2,130)
  txt(108,313,"Water and feed use settlement reserves after farm stock.",14,p.muted,false,0,1000)
  if A.available(s,3)<demand[3] or A.available(s,4)<demand[4] then txt(108,331,"LOW STOCK",12,amber,true,0,300) end
  local names={"SUPPLY","STOCK","NEXT CYCLE","STOCK LASTS","BUY QUANTITY","COST"}
  local cols={124,380,570,760,970,1355}
  for k,v in ipairs(names) do txt(cols[k],347,v,13,p.muted,true,0,k==1 and 245 or 175) end
  for i,d in ipairs(A.supplies) do
   local y=371+(i-1)*51;local selected=self.supplyRow==i;local qty=A.quantities[self.quantity]
   P.panel(rect,p,108,y,1384,46,selected,selected and p.accent or nil)
   txt(124,y+12,d[1],18,p.text,true,0,245)
   txt(380,y+12,tostring(a.items[i]),18,a.items[i]<demand[i] and amber or green,true,0,160)
   txt(570,y+12,tostring(demand[i]),18,p.text,true,0,155)
   txt(760,y+12,demand[i]>0 and tostring(math.floor(a.items[i]/demand[i])*30).."s" or "—",16,p.muted,true,0,190)
   txt(970,y+12,(selected and "< "..qty.." >" or tostring(qty)),18,selected and p.accent or p.text,true,0,255)
   txt(1476,y+12,"$"..qty*d[2],18,p.text,true,2,190)
  end
  txt(108,584,"AUTO RESTOCK THRESHOLDS",16,p.accent,true,0,800)
  txt(1490,584,"0 = OFF",13,p.muted,true,2,240)
  for i,d in ipairs(A.supplies) do
   local x=108+(i-1)*348;local selected=self.supplyRow==i+4
   P.panel(rect,p,x,606,338,50,selected,selected and p.accent or nil)
   txt(x+12,614,d[1],13,p.muted,true,0,310)
   txt(x+12,632,selected and "< "..a.min[i].." >" or tostring(a.min[i]),16,p.text,true,0,310)
  end
  P.panel(rect,p,108,668,1384,44,self.supplyRow==9,self.supplyRow==9 and p.accent or nil)
  txt(124,681,"AUTO RESTOCK",18,p.text,true,0,390)
  txt(525,681,"Up to 100 units per 30s cycle",14,p.muted,false,0,710)
  Toggle.draw(rect,txt,1320,674,150,32,a.auto)
  txt(108,726,self.quote and "CONFIRM PURCHASE AGAIN" or "Seeds and fertilizer accelerate crop growth.",15,self.quote and amber or p.muted,true,0,1380)
  txt(108,752,"UP / DOWN SELECT  |  LEFT / RIGHT CHANGE",13,p.muted,true,0,850)
  txt(1490,752,(X.bindName and X.bindName("confirm") or "ENTER / A").." / "..(X.bindName and X.bindName("context") or "RMB / Y"),13,p.accent,true,2,350)
  txt(108,799,"CONFIRM: BUY / TOGGLE / ACCOUNT",13,p.muted,true,0,700)
  txt(1490,799,"BACK TO FARM",13,p.accent,true,2,300)
 end
 function r:draw(rect,txt,p,image,X,s)
  if self.mode=="supplies" then self:supplyDraw(rect,txt,p,X,s);return end
  local i=self.slot;local t=A.tile(s,i)
  local green={.53,.83,.49,1};local amber={.9,.72,.35,1};local blue={.44,.76,.85,1}
  for side=1,2 do
   local x=side==1 and 90 or 805
   local occupied,automated,ready=0,0,0
   for j=1,36 do
    local a=A.tile(s,(side-1)*36+j)
    if a then occupied+=1;if A.active(s,a) then automated+=1 end;if A.ready((side-1)*36+j,a) then ready+=1 end end
   end
   P.panel(rect,p,x,268,705,390,false,side==1 and green or amber)
   txt(x+13,278,side==1 and "CROP FIELDS" or "LIVESTOCK PENS",19,side==1 and green or amber,true,0,390)
   txt(x+692,281,occupied.."/36",16,p.text,true,2,170)
   for j=1,36 do
    local k=(side-1)*36+j;local a=A.tile(s,k)
    local xx=x+12+(j-1)%6*58;local yy=306+math.floor((j-1)/6)*58
    local active=i==k;local color=a and (A.ready(k,a) and amber or A.active(s,a) and green or blue) or p.border
    P.panel(rect,p,xx,yy,55,55,active,active and p.accent or nil)
    if image then image(art(k,a),xx+3,yy+3,49) end
    if a then
     rect(xx+4,yy+47,47,5,p.dark,1)
     rect(xx+4,yy+47,47*a.progress/A.def(k,a)[3],5,color,1)
     if a.worker>0 then rect(xx+39,yy+4,11,11,A.active(s,a) and green or amber,2) end
    end
    if active then rect(xx,yy,55,2,p.accent);rect(xx,yy+53,55,2,p.accent);rect(xx,yy,2,55,p.accent);rect(xx+53,yy,2,55,p.accent) end
   end
   local cx=x+390
   txt(cx,306,"RESOURCE CATALOG",14,p.muted,true,0,303)
   for k,d in ipairs(side==1 and A.crops or A.animals) do
    local yy=332+(k-1)*43;local selected=self.mode=="catalog" and (i<=36)==(side==1) and self.kind==k
    P.panel(rect,p,cx,yy,302,39,selected,selected and p.accent or nil)
    if image then image("farm_"..d[5]..(side==1 and "_3" or ""),cx+5,yy+3,33) end
    txt(cx+45,yy+5,d[1],15,selected and p.accent or p.text,true,0,166)
    txt(cx+290,yy+5,"$"..d[2],14,p.text,true,2,80)
    txt(cx+45,yy+23,d[6] and "Bandage" or "FOOD",11,p.muted,false,0,145)
    txt(cx+290,yy+23,(d[3]*30).."s",11,p.muted,true,2,80)
   end
   label(rect,txt,p,cx,602,145,"AUTOMATED",tostring(automated),green)
   label(rect,txt,p,cx+155,602,145,"READY TO COLLECT",tostring(ready),amber)
   txt(cx,640,"30s care cycle in free roam",12,p.muted,false,0,303)
  end
  P.panel(rect,p,90,691,1420,103,false,p.accent)
  local a,b=A.coords(i);local title=(i<=36 and "CROP PLOT" or "ANIMAL PEN").." "..(b+1).."-"..(a%6+1)
  txt(104,700,title,17,p.accent,true,0,220)
  txt(104,724,t and A.def(i,t)[1] or "EMPTY PLOT",18,p.text,true,0,220)
  txt(104,750,A.status(s,i,t),13,t and A.ready(i,t) and amber or p.muted,true,0,220)
  local confirm=X.bindName and X.bindName("confirm") or "ENTER / A"
  local context=X.bindName and X.bindName("context") or "RMB / Y"
  if self.mode=="catalog" then
   local d=A.catalog(i)[self.kind];local account=X.paymentLabel and X.paymentLabel() or "Wallet"
   if image then image(art(i,{kind=self.kind,progress=d[3],level=1}),340,700,72) end
   label(rect,txt,p,425,700,245,"SELECT RESOURCE",d[1],green)
   label(rect,txt,p,680,700,230,"COST","$"..d[2])
   label(rect,txt,p,915,700,250,"PAYMENT ACCOUNT",account)
   txt(425,755,self.quote and "CONFIRM PURCHASE AGAIN" or "Choose resource, then confirm",15,self.quote and amber or p.text,true,0,1060)
  elseif t then
   local d=A.def(i,t);local food,goods=A.yield(i,t);local water,feed=A.cost(i,t)
   label(rect,txt,p,340,700,190,"PROGRESS / LEVEL",t.progress.."/"..d[3].."  |  "..t.level.."/3")
   label(rect,txt,p,540,700,180,"HARVEST YIELD",goods>0 and tostring(goods).." / ".."Bandage" or tostring(food).." / ".."FOOD",green)
   label(rect,txt,p,730,700,180,"WATER / FEED",water.." / "..feed)
   label(rect,txt,p,920,700,300,"WORKER",name(s,self.mode=="worker" and self.worker or t.worker),blue)
   if self.mode=="worker" then
    local id=self.worker
    txt(1225,702,id==0 and "MANUAL CARE" or A.load(s,id).."/"..A.workerCap,15,green,true,0,270)
    txt(340,755,id>0 and C.injured(s,id) and "RECOVERING" or id>0 and s.people[id] and s.people[id].left>0 and "WORKER AWAY" or id>0 and id~=t.worker and A.load(s,id)>=A.workerCap and "WORKER AT LIMIT" or "Choose settler; confirm assignment",15,p.text,true,0,1120)
   elseif self.mode=="actions" then
    for k,labelText in ipairs(actions) do
     local xx=340+(k-1)*286;local selected=k==self.action
     P.panel(rect,p,xx,749,279,34,selected,selected and p.accent or nil)
     if k==1 then labelText=A.ready(i,t) and "COLLECT" or "TEND"
     elseif k==3 then labelText=i>36 and "BREED HERD" or "IRRIGATION UPGRADE" end
     txt(xx+139,756,labelText,14,selected and p.accent or p.text,true,1,265)
    end
    local msg=self.quote and "CONFIRM AGAIN" or self.action==3 and (t.level>=3 and "MAX LEVEL" or i>36 and ("Breed: "..(4*t.level).." food / 2 water") or "$"..A.upgradeCost(i,t)) or ""
    txt(1490,729,msg,15,self.quote and amber or p.text,true,2,270)
   else txt(340,755,"Select plot to manage production",15,p.text,true,0,1120) end
  else txt(340,724,"Select empty plot to plant or purchase livestock",16,p.text,true,0,1120) end
  txt(90,798,self.mode=="grid" and "ARROWS / D-PAD SELECT PLOT" or self.mode=="catalog" and "ARROWS / D-PAD SELECT RESOURCE" or self.mode=="worker" and "ARROWS / D-PAD SELECT SETTLER" or "ARROWS / D-PAD SELECT ACTION",13,p.muted,true,0,600)
  txt(820,798,confirm,13,p.accent,true,2,220);txt(835,798,"CONFIRM",13,p.muted,true,0,220)
  txt(1340,798,context,13,p.accent,true,2,310);txt(1355,798,self.mode=="grid" and "FARM SUPPLIES" or "BACK",13,p.muted,true,0,145)
  local a=A.stock(s)
  P.panel(rect,p,90,661,1420,25,false,p.accent)
  txt(104,666,"FARM SUPPLIES",15,p.accent,true,0,230)
  for k,d in ipairs(A.supplies) do
   local x=340+(k-1)*278
   txt(x,666,d[1],14,p.text,true,0,180);txt(x+265,666,tostring(a.items[k]),14,p.text,true,2,75)
  end
 end
 return r
end
return M

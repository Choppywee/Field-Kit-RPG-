-- Shared 1.8 UI/controller for Bank, colony, campaign grid and stash.
local C=require("@/fieldkit_colony")
local FarmUI=require("@/fieldkit_farm_ui")
local Polish=require("@/fieldkit_polish")
local F=require("@/fieldkit_factions")
local Map=require("@/fieldkit_intel")
local H=require("@/fieldkit_hideout")
local Industry=require("@/fieldkit_industry")
local Toggle=require("@/fieldkit_toggle_ui")
local M={}
local actions={"Deposit wallet to BUCK ME","Withdraw BUCK ME to wallet","Buy foreign currency","Sell foreign currency"}
local amounts={10,50,100,500,1000,5000,10000,50000,100000,500000,1000000,10000000}
local counts={1,5,10,25,50,100,500}
local BASE=2147483647
local function int(n,lo,hi)return type(n)=="number" and n==math.floor(n) and n>=lo and n<=hi end
local function money(n)return n and string.format("$%.0f",n) or "--" end
local function fx(p,today)
 local src=C.bank(p);local f=table.clone(src);f.currency=table.clone(src.currency);f.history=table.clone(src.history)
 if not p.fx then f.date=today or 0 end
 if today and today>0 and today>(f.date or 0) and not f.pending then
  local d=f.date and f.date>0 and today-f.date or 0
  f.day=math.min(5000000,f.day+math.min(d,365));f.date=today
 end
 return f
end
function M.quote(p,today,w,b,action,i,n,all)
 if not p or not int(w,0,BASE) or not int(b,0,BASE) or not int(action,1,4) or not int(i,1,3) or not int(n,1,BASE) then return nil,"Bank unavailable" end
 local f=fx(p,today);if f.pending then return nil,"Pending bank receipt" end
 local rate=C.rate(i,f.day);local units=0
 if all then
  if action==1 then n=w elseif action==2 or action==3 then n=b else n=math.floor(f.currency[i]/100/rate) end
 end
 if n<1 then return nil,"Insufficient funds" end
 if action==3 then units=math.floor(n*rate*100)
 elseif action==4 then units=math.ceil(n*rate*100);if all then units=f.currency[i];n=math.floor(units/(100*rate)) end end
 if not int(n,1,BASE) then return nil,"Invalid amount" end
 local dw=action==1 and -n or action==2 and n or 0
 local db=action==1 and n or (action==2 or action==3) and -n or n
 if w+dw<0 or b+db<0 or w+dw>BASE or b+db>BASE or action==4 and units>f.currency[i] or action==3 and f.currency[i]+units>1e14 then return nil,"Insufficient funds or account capacity" end
 return {kind=action,amount=n,currency=action>=3 and i or 0,units=units,wallet=w,bank=b,dw=dw,db=db},f
end
local function same(a,b)
 if not a or not b then return false end
 for k,v in pairs(a) do if b[k]~=v then return false end end
 return true
end
function M.finish(B,p,q)
 local n=B.copy(p);local f=n.fx;f.pending=nil
 if q.kind>=3 then f.currency[q.currency]=f.currency[q.currency]+(q.kind==3 and q.units or -q.units) end
 table.insert(f.history,1,{kind=q.kind,amount=q.amount,currency=q.currency,day=f.day})
 while #f.history>C.logLimit do table.remove(f.history) end
 return n
end
-- Reservation is committed before any native cash edit. Exact readback for
-- both balances, compensating rollback only if observed leg is attributable.
function M.transact(B,cb,p,q,f)
 local n=B.copy(p);n.fx=f;n.fx.pending=q
 if not cb.commit(n) then return false,"Bank reservation refused" end
 local function move(which,delta,expected)
  if delta==0 then return true end
  cb.money(which,delta)
  local w,b=cb.balance();return (which==1 and w or b)==expected
 end
 local first=q.dw<0 and 1 or 2;local second=3-first
 local ds={q.dw,q.db};local start={q.wallet,q.bank}
 local ok=move(first,ds[first],start[first]+ds[first])
 if ok then ok=move(second,ds[second],start[second]+ds[second]) end
 local w,b=cb.balance()
 if w==q.wallet+q.dw and b==q.bank+q.db then
  if cb.commit(M.finish(B,cb.get(),q)) then return true,"Transaction complete" end
  return false,"Bank receipt pending; verify balances"
 end
 -- Never guess about unrelated or partial changes. Lock receipt for review.
 if not int(w,0,BASE) or not int(b,0,BASE) or (w~=q.wallet and w~=q.wallet+q.dw) or (b~=q.bank and b~=q.bank+q.db) then return false,"Bank receipt uncertain; do not repeat" end
 if w~=q.wallet then move(1,q.wallet-w,q.wallet) end
 if b~=q.bank then move(2,q.bank-b,q.bank) end
 w,b=cb.balance()
 if w==q.wallet and b==q.bank then
  local old=B.copy(cb.get());old.fx.pending=nil
  if cb.commit(old) then return false,"Payment refused; restored" end
 end
 return false,"Bank receipt pending; verify balances"
end
local function tabs(rect,txt,P,labels,active,x,y,w)
 local cw=w/#labels
 for i,t in ipairs(labels) do
  rect(x+(i-1)*cw,y,cw-5,38,i==active and P.selected or P.card,5)
  if i==active then rect(x+(i-1)*cw,y+34,cw-5,3,P.accent,1) end
  txt(x+(i-.5)*cw-2,y+10,t,15,i==active and P.accent or P.muted,true,1,cw-18)
 end
end
local function shell(rect,txt,P,title)
 rect(60,70,1480,790,P.background,10);rect(60,70,1480,4,P.accent)
 txt(90,90,title,25,P.accent,true,0,1420)
end
local function row(rect,txt,P,x,y,w,label,sub,active)
 rect(x,y,w,42,active and P.selected or P.panel,4)
 if active then rect(x,y,4,42,P.accent,2) end
 txt(x+14,y+6,label,16,P.text,true,0,w*.58-24);txt(x+w-12,y+12,sub,14,active and P.accent or P.muted,true,2,w*.42-12)
end
local function metric(rect,txt,P,x,y,w,title,value,percent)
 rect(x,y,w,82,P.panel,7);txt(x+16,y+12,title,14,P.muted,true,0,w-32);txt(x+16,y+35,value,24,P.text,true,0,w-32)
 if percent then rect(x+16,y+69,w-32,5,P.dark,2);rect(x+16,y+69,(w-32)*math.clamp(percent,0,1),5,percent>.35 and P.accent or P.warning,2) end
end
function M.new(B,cb)
 local r={polish=Polish,financePage=1,basePage=1,partyPage=1,bankAction=1,bankCurrency=1,bankAmount=5,bankAll=false,member=1,settler=1,settlerAction=1,facility=1,site=1,stashIndex=1,stashAmount=1,stashMode=1,elapsed=0}
 function r:commit(n,notice)
  if not n or not C.valid(n) or #B.encode(n)>B.maxBytes or not cb.commit(n) then cb.notice("Save refused; original data retained");return false end
  if notice then cb.notice(notice) end;return true
 end
 function r:purchase(n,price,label,account)
  -- Preflight capacity and colony validity before touching a currency native.
  if not n or not C.valid(n) or #B.encode(n)>B.maxBytes then cb.notice("Save refused; original data retained");return false end
  return cb.purchase(n,price,label,account)
 end
 r.farm=FarmUI.new(B,{get=cb.get,ready=cb.ready,notice=cb.notice,purchase=function(n,price,label,account)return r:purchase(n,price,label,account) end,commit=function(n,msg)return r:commit(n,msg) end})
 function r:bankInput(X,dt)
  self.bankAge=(self.bankAge or 1)+dt
  if self.bankAge>=.5 or X.bind("confirm") then self.wallet,self.bank=cb.balance();self.today=cb.day();self.bankAge=0 end
  local p=cb.get();local w,b=self.wallet,self.bank;if not p then return end
  if X.bind("up") then self.bankAction=(self.bankAction-2)%4+1;self.preview=nil
  elseif X.bind("down") then self.bankAction=self.bankAction%4+1;self.preview=nil
  elseif X.bind("left") then self.bankAmount=math.max(1,self.bankAmount-1);self.bankAll=false;self.preview=nil
  elseif X.bind("right") then self.bankAmount=math.min(#amounts,self.bankAmount+1);self.bankAll=false;self.preview=nil
  elseif X.bind("context") then self.bankCurrency=self.bankCurrency%3+1;self.preview=nil
  elseif X.bind("remove") then self.bankAll=not self.bankAll;self.preview=nil
  elseif X.bind("confirm") and cb.ready() then
   if p.fx and p.fx.pending then
    local q=p.fx.pending
    if w==q.wallet and b==q.bank then local n=B.copy(p);n.fx.pending=nil;self:commit(n,"Unsettled reservation cleared")
    elseif w==q.wallet+q.dw and b==q.bank+q.db then self:commit(M.finish(B,p,q),"Confirmed bank receipt")
    else cb.notice("Receipt uncertain; restore verified save before trading") end
    return
   end
   local q,f=M.quote(p,cb.day(),w,b,self.bankAction,self.bankCurrency,amounts[self.bankAmount],self.bankAll)
   if not q then self.preview=nil;cb.notice(f);return end
   if not same(q,self.preview) then self.preview=q;cb.notice("Confirm again to settle");return end
   self.preview=nil;local ok,msg=M.transact(B,cb,p,q,f);cb.notice(msg)
  end
 end
 function r:bankDraw(rect,txt,P,market)
  shell(rect,txt,P,"FIELDKIT / BUCK ME BANK")
  tabs(rect,txt,P,{"STOCKS","CRYPTO","BANK / ATM"},3,90,130,1420)
  local p=cb.get();local f=fx(p or {},self.today);local w,b=self.wallet,self.bank
  metric(rect,txt,P,90,188,340,"CASH WALLET",money(w));metric(rect,txt,P,445,188,340,"BUCK ME / USD",money(b))
  local total=w and b and w+b or nil
  if total then for i,v in ipairs(f.currency) do total+=v/(100*C.rate(i,f.day)) end end
  metric(rect,txt,P,800,188,340,"LIQUID TOTAL / USD",money(total));metric(rect,txt,P,1155,188,355,"TOTAL NET WORTH / USD",money(total and market and market.p and total+(market.total or 0)+(market.crypto or 0)))
  rect(90,288,590,420,P.panel,8);txt(110,306,"CASH SERVICES",18,P.accent,true,0,550)
  for i,t in ipairs(actions) do row(rect,txt,P,106,340+(i-1)*49,558,t,i==self.bankAction and "SELECTED" or "",i==self.bankAction) end
  txt(110,550,"AMOUNT",14,P.muted,true,0,550);txt(110,571,self.bankAll and "MAX" or money(amounts[self.bankAmount]),29,P.text,true,0,550)
  local q,why=M.quote(p,self.today,w,b,self.bankAction,self.bankCurrency,amounts[self.bankAmount],self.bankAll)
  local msg=q and (q.currency>0 and (C.fx[q.currency][1].." "..string.format("%.2f",q.units/100)) or money(q.amount)) or why
  txt(110,620,f.pending and "PENDING RECEIPT / CONFIRM TO RECONCILE" or self.preview and "CONFIRM TRANSACTION" or "TRANSACTION PREVIEW",15,P.warning,true,0,550)
  txt(110,644,msg or "",20,P.accent,true,0,550)
  rect(700,288,810,205,P.panel,8);txt(720,306,"FOREIGN CURRENCY ACCOUNTS",18,P.accent,true,0,475)
  for i,a in ipairs(C.fx) do
   row(rect,txt,P,716,340+(i-1)*46,778,a[1].."  "..string.format("%.2f",f.currency[i]/100),"1 USD = "..string.format("%.4f",C.rate(i,f.day)),i==self.bankCurrency)
  end
  rect(700,505,810,245,P.panel,8);txt(720,520,"RECENT BANK TRANSACTIONS",18,P.accent,true,0,475)
  for i=1,math.min(5,#f.history) do local a=f.history[i];txt(720,552+(i-1)*34,actions[a.kind]..(a.currency>0 and " / "..C.fx[a.currency][1] or ""),14,P.text,true,0,475);txt(1490,552+(i-1)*34,money(a.amount).."  |  DAY "..a.day,14,P.muted,true,2,270) end
  if #f.history==0 then txt(720,563,"No transactions yet",16,P.muted,false,0,475) end
  txt(90,777,"UP/DOWN SERVICE  |  LEFT/RIGHT AMOUNT  |  CONTEXT CURRENCY  |  REMOVE MAX  |  CONFIRM",14,P.muted,true,0,1420)
  txt(90,805,"FX DAY "..f.day.." | Reference: 28 Dec 2026 | Fictional market fluctuations",12,P.muted,false,0,1420)
 end
 function r:tick(dt,key,allowed,cfg,factions)
  if key~=self.key then self.key=key;self.elapsed=0;self.preview=nil;self.confirm=nil;self.claimQuote=nil;self.settlerQuote=nil;self.settler=1;self.settlerAction=1;self.farm:reset();self.farm.slot=1;self.farmRetry=0;self.observed={};self.wallet=nil;self.bank=nil;self.bankAge=1;self.marketAge=2 end
  local p=cb.get();factions.colony=p and p.colony or nil;factions.colonyHoldings=C.holdings;if not allowed or not p then return end
  if not p.colony then
   self.elapsed+=dt;if self.elapsed<2 then return end
   self.elapsed=0;local n=B.copy(p);n.colony=C.newColony(math.random(1,2147483646));if not self:commit(n) then self.elapsed=-28 end;return
  end
  self.elapsed=math.min(60,self.elapsed+dt);if self.elapsed<30 then return end
  local n=B.copy(p);local powered=Industry.grid.availableEnergy(n)>0
  if powered and C.nextStep(n.colony)%6==0 then powered=Industry.grid.reserve(n,1) end
  C.advance(n.colony,factions.war and cfg.outbreakFactionWar,function(a,b)if b==7 then return factions:rep(a)<=-40 end;return factions:atWar(a,b) end,cfg.radiation,powered,math.min(H.level(p,3),H.level(p,4)),Map.districts,function(id)return factions:rep(id) end)
  C.farm.tick(n,B,C.stashLimit,C.stashTypes)
  -- Only actual decreases in a managed actor’s health fraction create injury.
  -- Remember sampled ratios separately from saves so treatment does not reapply the same hit.
  self.observed=self.observed or {}
  for id,a in pairs(cb.party.actors) do
   if a.health and a.maxHealth and a.maxHealth>0 and a.health>0 and C.canProfile(n,id) then
    local hp=math.clamp(a.health/a.maxHealth,0,1);local prev=self.observed[id]
    if prev and prev.h==a.h and hp<prev.hp-.01 then
     n.companionProfiles=n.companionProfiles or {};local profile=table.clone(C.profile(n,id));profile.injury=math.clamp(profile.injury+math.ceil((prev.hp-hp)*100),0,100);profile.morale=math.max(0,profile.morale-3);n.companionProfiles[id]=profile
    end
    self.observed[id]={h=a.h,hp=hp}
   end
  end
  for id in pairs(self.observed) do if not cb.party.actors[id] then self.observed[id]=nil end end
  if self:commit(n) then
   self.elapsed-=30
   -- Regular production is already saved. A failed auto-buy cannot undo it.
   self.farmRetry=math.max(0,(self.farmRetry or 0)-1)
   if C.farm.stock(n.colony).auto and self.farmRetry==0 and cfg.shop and not (n.fx and n.fx.pending) and cb.ready() then
    local order=B.copy(n);local price=C.farm.restock(order.colony)
    if price>0 then
     if not self:purchase(order,price,"Farm supplies",C.farm.payment(n.colony)) then self.farmRetry=4 end
    end
   end
  else self.elapsed=0 end
 end
 function r:rename(X,p,kind,id,current)
  X.gear.edit={text=current or "",i=1,letter="A",done=function(v)
   local original=cb.get();if not original or not cb.ready() then return false end
   local n=B.copy(original)
   if kind=="base" and n.colony then n.colony.name=v~="" and v or "Last Light"
   elseif kind=="settler" and n.colony and n.colony.people[id] then n.colony.people[id].name=v~="" and v or nil
   elseif kind=="companion" and cb.party.store.members[id] and C.canProfile(original,id) then n.companionProfiles=n.companionProfiles or {};local a=table.clone(C.profile(n,id));a.name=v~="" and v or nil;n.companionProfiles[id]=a
   else return false end
   if v~="" and not v:match("^[%w %-]+$") then return false end
   return self:commit(n,"Name saved")
  end}
 end
 function r:baseInput(X)
  local p=cb.get();if not p then self.confirm=nil;self.claimQuote=nil;self.settlerQuote=nil;return end
  if self.basePage==6 then self:stashInput(X);return end
  if self.basePage==7 then self.farm:input(X);return end
  local s=p.colony;if not s then return end
  local b=X.bind
  local idx=self.basePage==3 and "settler" or self.basePage==4 and "facility" or "site"
  local max=self.basePage==3 and (#s.people+1) or self.basePage==4 and #C.facilities or 40
  if b("up") or b("down") or b("pageup") or b("pagedown") then
   local d=b("up") and -1 or b("down") and 1 or b("pageup") and -8 or 8
   self[idx]=math.clamp(self[idx]+d,1,max);self.confirm=nil;self.claimQuote=nil;self.settlerAction=1;self.settlerQuote=nil;return
  end
  if not cb.ready() then self.confirm=nil;self.claimQuote=nil;self.settlerQuote=nil;return end
  -- UI draws every frame; do not deep-copy the character save on idle frames.
  if not (b("left") or b("right") or b("context") or b("remove") or b("confirm")) then return end
  local n=B.copy(p);local t=n.colony;local i=self[idx]
  if self.basePage==3 then
   if i==#t.people+1 then
    if not b("confirm") then self.settlerQuote=nil;return end
    if #t.people>=C.capacity(t) then self.settlerQuote=nil;cb.notice("Housing full");return end
    local q={kind="hire",index=i,seed=s.seed,price=C.hirePrice(t),account=X.paymentLabel and X.paymentLabel() or ""}
    if not same(q,self.settlerQuote) then self.settlerQuote=q;cb.notice("Confirm settler hire");return end
    self.settlerQuote=nil
    if C.hire(t) and self:purchase(n,q.price,"Hire settler") then self.settlerAction=1 end
    return
   end
   local a=t.people[i];if not a then return end
   local injured=C.injured(t,i)
   local actions=C.settlerActions(a,injured)
   self.settlerAction=math.clamp(self.settlerAction or 1,1,math.max(1,#actions))
   local action=actions[self.settlerAction]
   if b("left") or b("right") then
    self.settlerQuote=nil
    if #actions>0 then self.settlerAction=(self.settlerAction-1+(b("left") and -1 or 1))%#actions+1 end
   elseif b("context") then self.settlerQuote=nil;self:rename(X,p,"settler",i,a.name or C.personName(i,s.seed))
   elseif b("remove") then
    self.settlerQuote=nil
    if injured then cb.notice("Settler recovering")
    elseif a.left>0 then cb.notice("Settler already deployed")
    else a.left=6;self:commit(n,"Settler dispatched") end
   elseif b("confirm") then
    if injured then self.settlerQuote=nil;cb.notice("Settler recovering");return end
    if a.left>0 then self.settlerQuote=nil;cb.notice("Settler is deployed");return end
    if action=="buy" then
     local account=X.paymentLabel and X.paymentLabel() or ""
     local quote={kind="buy",index=i,seed=s.seed,account=account,price=C.settlerArmCost}
     if not same(quote,self.settlerQuote) then self.settlerQuote=quote;cb.notice("Confirm weapon purchase");return end
     self.settlerQuote=nil;a.armed=true
     if self:purchase(n,quote.price,"Settler weapon kit") then self.settlerAction=1 end
    elseif action=="cache" then
     self.settlerQuote=nil
     if not B.take(n,"supply","ammo_cache",1) then cb.notice("Requires mixed ammo cache");return end
     a.armed=true;if self:commit(n,"Settler armed") then self.settlerAction=1 end
    elseif action=="role" then
     self.settlerQuote=nil;a.role=a.role%#C.roles+1;self:commit(n,"Assignment saved")
    elseif action=="train" then
     local step,cost=C.settlerTraining(a);if step<=0 then return end
     local account=X.paymentLabel and X.paymentLabel() or ""
     local quote={kind="train",index=i,seed=s.seed,account=account,price=cost,level=a.level}
     if not same(quote,self.settlerQuote) then self.settlerQuote=quote;cb.notice("Confirm again to settle");return end
     self.settlerQuote=nil;a.level+=step;if self:purchase(n,cost,"Settler training") then self.settlerAction=1 end
    end
   end
  elseif self.basePage==4 then
   if b("context") then self.confirm=nil;self:rename(X,p,"base",nil,s.name)
   elseif b("left") or b("right") then
    self.confirm=nil
    local id=b("left") and "ration" or "water";local qty=math.min(10,p.supplies[id] or 0)
    if qty>0 and B.take(n,"supply",id,qty) then local field=id=="ration" and "food" or "water";if t[field]+qty<=100000 then t[field]+=qty;self:commit(n,"Settlement supplies delivered") end end
   elseif b("confirm") then
    local l=t.levels[i];if l>=10 then return end
    local cost=C.facilities[i][2]*(l+1)^2
    local q={index=i,seed=s.seed,level=l,price=cost,account=X.paymentLabel and X.paymentLabel() or ""}
    if not same(q,self.confirm) then self.confirm=q;cb.notice("Confirm upgrade "..money(cost));return end
    self.confirm=nil;t.levels[i]=l+1;self:purchase(n,cost,C.facilities[i][1].." Lv "..(l+1))
   end
  elseif self.basePage==5 then
   if b("left") or b("right") then self.site=math.clamp(self.site+(b("left") and -1 or 1),1,40);self.claimQuote=nil
   elseif b("confirm") then
    local a=t.sites[self.site];if a.owner==7 then self.claimQuote=nil;cb.notice("Already controlled");return end
    local rep=X.outbreak and X.outbreak.factions:rep(a.owner) or 0
    local q=C.claimQuote(t,self.site,rep)
    if not q or q.attack<=0 then self.claimQuote=nil;cb.notice("No available attack force");return end
    if not same(q,self.claimQuote) then self.claimQuote=q;cb.notice("Confirm settlement conquest");return end
    self.claimQuote=nil;local ok=C.claim(t,self.site,rep)
    if ok~=nil then self:commit(n,ok and "Settlement captured" or "Conquest failed") end
   else self.claimQuote=nil end
  end
 end
 function r:stashRows(p)
  local rows={};if not p then return rows end
  if self.stashPack==p then return self.stashCache end
  for _,d in ipairs(B.supplies) do local a=p.supplies[d.id] or 0;local b=p.stash and p.stash[d.id] or 0;if a+b>0 then rows[#rows+1]={kind="supply",id=d.id,label=d.label,pack=a,store=b} end end
  local hashes={}
  for h in pairs(p.ammo) do hashes[h]=true end
  for k in pairs(p.stash or {}) do if k:match("^a%x%x%x%x%x%x%x%x$") then hashes[tonumber(k:sub(2),16)]=true end end
  for h in pairs(hashes) do rows[#rows+1]={kind="ammo",id=h,label=string.format("Ammo %08X",h),pack=p.ammo[h] or 0,store=p.stash and p.stash[string.format("a%08X",h)] or 0} end
  for h,g in pairs(p.weaponLoot) do if g.state=="s" then local e=cb.lookup(g.base);if e then local st=p.stashGuns and p.stashGuns[h];rows[#rows+1]={kind="gun",id=h,label=e.label.." "..string.format("%04X",h%65536),pack=st and 0 or 1,store=st and 1 or 0} end end end
  table.sort(rows,function(a,b)if a.label==b.label then return tostring(a.id)<tostring(b.id) end;return a.label<b.label end)
  self.stashPack=p;self.stashCache=rows;return rows
 end
 function r:stashInput(X)
  local p=cb.get();local rows=self:stashRows(p);local b=X.bind
  self.stashIndex=math.clamp(self.stashIndex,1,math.max(1,#rows))
  if b("up") then self.stashIndex=math.max(1,self.stashIndex-1)
  elseif b("down") then self.stashIndex=math.min(math.max(1,#rows), self.stashIndex+1)
  elseif b("pageup") then self.stashIndex=math.max(1,self.stashIndex-10)
  elseif b("pagedown") then self.stashIndex=math.min(math.max(1,#rows),self.stashIndex+10)
  elseif b("left") then self.stashAmount=math.max(1,self.stashAmount-1)
  elseif b("right") then self.stashAmount=math.min(#counts,self.stashAmount+1)
  elseif b("context") then self.stashMode=3-self.stashMode
  elseif (b("confirm") or b("remove")) and cb.ready() then
   local a=rows[self.stashIndex];if not a then return end
   local dep=self.stashMode==1;local qty=dep and a.pack or a.store
   if a.kind=="gun" and cb.protected(a.id) then cb.notice("Equipped or protected weapon");return end
   local amount=math.min(qty,b("remove") and 500 or counts[self.stashAmount])
   local n=C.stashMove(B,p,a.kind,a.id,amount,dep)
   if n then self:commit(n,"Stash transfer complete") else cb.notice("Capacity or quantity unavailable; nothing moved") end
  end
 end
 function r:baseDraw(rect,txt,P,drawMap,image,X)
  shell(rect,txt,P,"FIELDKIT / BASE OF OPERATIONS")
  local p=cb.get();local s=p and p.colony
  Polish.baseTabs(rect,txt,P,image,self.basePage)
  if self.basePage==6 then self:stashDraw(rect,txt,P);return end
  if not s then txt(800,440,"Settlement initializes in free roam",20,P.muted,true,1,1360);return end
  txt(90,130,s.name,22,P.text,true,0,1150)
  Polish.summary(rect,txt,P,image,s)
  if self.basePage==7 then self.farm:draw(rect,txt,P,image,X,s);return end
  if self.basePage==3 then
   Polish.settlers(rect,txt,P,image,s,self.settler,self.settlerAction,self.settlerQuote,p.supplies.ammo_cache or 0,X)
  elseif self.basePage==4 then
   Polish.facilities(rect,txt,P,image,s,self.facility)
  else
   Polish.panel(rect,P,90,272,722,496,false,nil)
   if drawMap then drawMap(100,294,702,400) end
   -- Reference map district coordinates, never treated as real world spawn positions.
   for i,a in ipairs(s.sites) do
    local d=Map.districts[math.floor((i-1)/4)+1];local z=(i-1)%4
    local x=100+(d[2]+(z%2-.5)*.055)*702;local y=294+(d[3]+(math.floor(z/2)-.5)*.045)*400
    local col=a.owner==7 and P.accent or F.defs[a.owner].color
    rect(x-7,y-7,14,14,col,3);if i==self.site then rect(x-10,y-10,20,2,P.text);rect(x-10,y+8,20,2,P.text) end
   end
   -- Click-free grid with clear D-pad traversal.
   for i,a in ipairs(s.sites) do
    local x=832+(i-1)%8*84;local y=290+math.floor((i-1)/8)*62
    local col=a.owner==7 and P.accent or F.defs[a.owner].color
    Polish.panel(rect,P,x,y,78,56,i==self.site,col)
    Polish.icon(image,({"shield","attack","medical","star","recon","radiation","flag"})[a.owner],x+9,y+7,23)
    txt(x+56,y+10,string.format("%02d",i),15,P.text,true,1);txt(x+39,y+35,tostring(a.pop),13,col,true,1)
   end
   local a=s.sites[self.site];local col=a.owner==7 and P.accent or F.defs[a.owner].color
   Polish.panel(rect,P,824,607,686,151,false,col)
   Polish.icon(image,"flag",838,616,25)
   txt(872,617,C.siteName(self.site,s.seed),23,P.text,true,0,610)
   txt(872,652,a.owner==7 and "YOUR SETTLEMENT" or F.defs[a.owner].name,18,col,true,0,610)
   Polish.icon(image,"shield",838,681,25)
   txt(872,686,"Population "..a.pop.."  |  Defense "..C.siteDefense(s,self.site),16,P.text,true,0,610)
   local standing=function(id)return X and X.outbreak and X.outbreak.factions:rep(id) or 0 end
   local q=C.claimQuote(s,self.site,standing(a.owner==7 and 1 or a.owner))
   if q then
    txt(846,718,"CAPTURE CHANCE",13,P.muted,true,0,170);txt(1018,718,q.odds.."%",16,P.accent,true,0,90)
    txt(1120,718,"REWARD FOOD / WATER",13,P.muted,true,0,240);txt(1490,718,"+"..q.food.." / +"..q.water,16,P.accent,true,2,130)
    txt(846,742,q.attack<=0 and "No available attack force" or self.claimQuote and same(q,self.claimQuote) and "CONFIRM AGAIN" or "RISK: SUPPLIES AND INJURY",12,P.muted,true,0,355)
    txt(1490,742,"Standing "..string.format("%+d",q.rep),12,P.muted,true,2,235)
   else
    txt(846,718,"SUPPLY INCOME / 3 MIN",13,P.muted,true,0,250)
    local f=C.campaign(s).claimed[self.site];local amount=f and f>0 and standing(f)>=40 and 4 or 2
    txt(1490,718,"+"..amount.." / +"..amount,16,P.accent,true,2,220)
   end
   local q2=C.campaign(s);local f,w=C.income(s,standing)
   Polish.panel(rect,P,100,700,702,54,false,P.accent)
   txt(112,708,"HOLDINGS",12,P.muted,true,0,155);txt(112,727,C.holdings(s).." / 40",17,P.text,true)
   txt(252,708,"WINS / FAILURES",12,P.muted,true,0,190);txt(252,727,q2.wins.." / "..q2.failures,17,P.text,true)
   txt(450,708,"TERRITORIES LOST",12,P.muted,true,0,180);txt(450,727,tostring(q2.lost),17,P.text,true)
   txt(638,708,"SUPPLY INCOME",12,P.muted,true,0,154);txt(638,727,"+"..f.." / +"..w,17,P.accent,true)
  end
  if self.basePage~=3 then txt(90,789,"Q/E or LT/RT SUBTAB  |  ARROWS / D-PAD SELECT  |  CONFIRM ACTION",14,P.muted,true,0,1420) end
 end
 function r:stashDraw(rect,txt,P)
  local rows=self:stashRows(cb.get());self.stashIndex=math.clamp(self.stashIndex,1,math.max(1,#rows))
  metric(rect,txt,P,90,185,450,"MASS STORAGE","2,000 / TYPE")
  metric(rect,txt,P,555,185,450,"TRANSFER DIRECTION",self.stashMode==1 and "DEPOSIT" or "WITHDRAW")
  metric(rect,txt,P,1020,185,490,"QUANTITY",tostring(counts[self.stashAmount]))
  local start=math.clamp(self.stashIndex-4,1,math.max(1,#rows-10))
  txt(108,279,"ITEM",14,P.muted,true,0,900);txt(1170,279,"BACKPACK",14,P.muted,true,2,190);txt(1460,279,"STASH",14,P.muted,true,2,220)
  for i=start,math.min(start+10,#rows) do local a=rows[i];local y=305+(i-start)*43
   row(rect,txt,P,90,y,1420,a.label,tostring(a.store),i==self.stashIndex);txt(1170,y+11,tostring(a.pack),15,P.text,true,2,190)
  end
  txt(90,789,"CONTEXT DIRECTION  |  LEFT/RIGHT AMOUNT  |  CONFIRM TRANSFER  |  REMOVE MAX 500",14,P.muted,true,0,1420)
 end
 function r:partyInput(X)
  local p=cb.get();local rows=cb.party.store:roster();local b=X.bind;self.member=math.clamp(self.member,1,math.max(1,#rows))
  if b("up") then self.member=math.max(1,self.member-1);return elseif b("down") then self.member=math.min(math.max(1,#rows),self.member+1);return end
  if b("remove") then cb.invincible();return end
  local m=rows[self.member];if not p or not m or not cb.ready() then return end
  if not C.canProfile(p,m.id) then cb.notice("Companion profile storage full");return end
  local n=B.copy(p);n.companionProfiles=n.companionProfiles or {};local a=table.clone(C.profile(n,m.id));n.companionProfiles[m.id]=a
  if b("context") then self:rename(X,p,"companion",m.id,a.name or C.personName(m.id,52))
  elseif b("left") or b("right") then a.role=(a.role-1+(b("left") and -1 or 1))%#C.roles+1;self:commit(n,"Squad assigned")
  elseif b("pagedown") then cb.expedition:dispatch(m.id,({1,5,4,3,9})[a.role]);return
  elseif b("pageup") then cb.expedition:claim(m.id);return
  elseif b("confirm") then
   if cb.expedition:available(m.id) then cb.notice("Use Expedition page to claim rewards");return end
   if a.injury>0 then
    if not B.take(n,"supply","medkit",1) then cb.notice("Requires first aid kit");return end
    a.injury=0;a.morale=math.min(100,a.morale+10);self:commit(n,"Companion treated")
   elseif a.arms==0 then
    if B.take(n,"supply","ammo_cache",1) then a.arms=1;self:commit(n,"Equipment supplied") else cb.notice("Requires mixed ammo cache") end
   else
    if a.skill>=100 then cb.notice("Specialization mastered");return end
    a.skill+=1;a.loyalty=math.min(100,a.loyalty+1);a.morale=math.min(100,a.morale+1);self:purchase(n,1500+a.skill*250,"Companion specialization")
   end
  end
 end
 function r:partyDraw(rect,txt,P,inv,image)
  shell(rect,txt,P,"FIELDKIT / COMPANION COMMAND")
  local rows=cb.party.store:roster();local p=cb.get()
  metric(rect,txt,P,90,145,435,"COMPANIONS",tostring(#rows))
  metric(rect,txt,P,540,145,435,"INVINCIBILITY",inv and "ON" or "OFF")
  Polish.panel(rect,P,1010,145,500,82,false,P.accent);Polish.icon(image,"shield",1025,159,30);txt(1065,161,"PROTECTION",15,P.muted,true,0,215);Toggle.draw(rect,txt,1305,160,180,44,inv);txt(1065,198,"Remove / X to toggle",13,P.muted,false,0,215)
  self.member=math.clamp(self.member,1,math.max(1,#rows))
  Polish.panel(rect,P,90,240,780,529,false,nil)
  Polish.panel(rect,P,880,240,630,529,false,nil)
  txt(108,255,"ROSTER",18,P.accent,true,0,740)
  local start,last=Polish.rowWindow(#rows,self.member,9)
  for i=start,last do local m=rows[i];local a=C.profile(p,m.id)
   Polish.personRow(rect,txt,P,image,104,284+(i-start)*51,752,m.id,52,a.name or C.personName(m.id,52),a.role,m.level,cb.expedition:status(m.id) or (m.state=="F" and "FALLEN" or "AVAILABLE"),i==self.member)
  end
  txt(108,748,self.member.." / "..#rows,13,P.muted,true)
  local m=rows[self.member]
  if m then
   local a=C.profile(p,m.id);local injury=a.injury;local col=Polish.role(a.role)
   Polish.portrait(image,m.id,52,896,254,100)
   txt(1010,260,a.name or C.personName(m.id,52),25,P.text,true,0,480)
   txt(1010,300,({"Steadfast","Independent","Cautious","Resourceful","Bold"})[(m.id-1)%5+1].." / "..C.roles[a.role],17,col,true,0,480)
   txt(1010,328,"Relationship: "..(a.loyalty>=80 and "Trusted" or "New ally"),15,P.muted,true,0,480)
   metric(rect,txt,P,896,366,292,"LOYALTY",a.loyalty.."%",a.loyalty/100);metric(rect,txt,P,1198,366,298,"MORALE",a.morale.."%",a.morale/100)
   metric(rect,txt,P,896,457,292,"SPECIALIZATION","LV "..a.skill,a.skill/100);metric(rect,txt,P,1198,457,298,"INJURY",math.max(0,injury).."%")
   Polish.panel(rect,P,896,550,600,94,false,col)
   Polish.icon(image,"attack",910,561,26);txt(946,563,a.arms==1 and "SUPPLIED / FIELD KIT" or "EQUIPMENT / NEEDS AMMO CACHE",16,P.text,true,0,533)
   Polish.icon(image,"medical",910,604,26);txt(946,606,"Confirm: "..(a.injury>0 and "Treat" or a.arms==0 and "Supply equipment" or "Train specialization"),15,P.accent,true,0,533)
   Polish.panel(rect,P,896,654,600,75,false,nil)
   Polish.icon(image,"recon",910,670,25);txt(946,670,"Assignments completed: "..a.missions.."  |  PgDn deploy / PgUp claim",15,P.muted,true,0,533)
  else txt(1195,450,"Recruit a survivor first",18,P.muted,true,1,590) end
  txt(90,789,"UP/DOWN MEMBER  |  LEFT/RIGHT SQUAD  |  CONTEXT RENAME  |  REMOVE INVINCIBILITY",14,P.muted,true,0,1420)
 end
 function r:companionProfile(id)return C.profile(cb.get(),id) end
 function r:companionName(id,fallback)
  local p=cb.get();local a=p and p.companionProfiles and p.companionProfiles[id];return a and a.name or fallback
 end
 function r:section(X,which,limit)
  local d=X.localTabBind("prev") and -1 or X.localTabBind("next") and 1 or 0
  if d==0 then return false end
  self[which]=(self[which]-1+d)%limit+1;self.preview=nil;self.confirm=nil;self.claimQuote=nil;self.settlerQuote=nil;self.settlerAction=1;self.farm:reset();return true
 end
 function r:financeInput(X,dt)
  if self:section(X,"financePage",3) then
   if self.financePage==3 then self.bankAge=1;X.fin:refresh() else X.fin.index=self.financePage==1 and 1 or 15;X.fin.action=1;X.fin.preview=nil;X.fin:refresh() end
  elseif self.financePage==3 then
   self.marketAge=(self.marketAge or 2)+dt;if self.marketAge>=2 then X.fin:refresh();self.marketAge=0 end
   self:bankInput(X,dt) else X.fin:input(dt) end
 end
 function r:hideoutInput(X)
  if self.basePage==1 and X.hideout.industryPage then self.basePage=2 end
  if self:section(X,"basePage",7) then X.hideout.industryPage=self.basePage==2;X.hideout.confirm=nil;X.hideout.industry:overview();return end
  if self.basePage<=2 then X.hideout:input(X);if X.hideout.industryPage then self.basePage=2 end else self:baseInput(X) end
 end
 function r:partySection(X)
  if self:section(X,"partyPage",3) then X.expedition.page=self.partyPage==2;X.partyDismiss=nil;return true end
  if self.partyPage==3 then self:partyInput(X);return true end
  return false
 end
 function r:financeDraw(X,rect,txt,P)
  if self.financePage==3 then self:bankDraw(rect,txt,P,X.fin) else X.fin:draw(rect,txt,P);txt(1480,117,"Q/E / LT RT: BANK / ATM",14,P.accent,true,2,330) end
 end
 function r:hideoutDraw(X,rect,txt,P,lang,fit,drawMap,thumb,worldMap)
  if self.basePage<=2 then X.hideout:draw(rect,txt,P,lang,fit,drawMap,thumb);Polish.baseTabs(rect,txt,P,X.polishImage,self.basePage)
  else self:baseDraw(rect,txt,P,worldMap,X.polishImage,X) end
 end
 return r
end
return M

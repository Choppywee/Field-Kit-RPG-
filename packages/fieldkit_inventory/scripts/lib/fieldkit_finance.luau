-- USD reference snapshot retrieved 2026-12-26. Equities last traded Dec 24.
-- Columns are ticker, issuer, quote, previous close derived from quote change.
local F={}
F.assets={
{"AAPL","Apple Inc",345.67,342.27000000000004},
{"MSFT","Microsoft Corporation",466.63,460.03},
{"NVDA","NVIDIA Corp",141.83,140.775},
{"TSLA","Tesla Inc",393.52,394.09999999999997},
{"AMZN","Amazon.com Inc.",274.21,273.14},
{"GOOGL","Alphabet Inc",292.91,289.34000000000003},
{"META","Meta Platforms Inc",736.89,729.38},
{"AMD","Advanced Micro Devices",481.1,487.6},
{"NFLX","Netflix Inc.",65.59,64.73},
{"WMT","Walmart Inc",124.71,123.36},
{"KO","Coca-Cola Co",94.07,93.52999999999999},
{"JPM","JPMorgan Chase & Co.",311.5,308.84},
{"DIS","Walt Disney Co",136.27,134.98000000000002},
{"TTWO","Take-Two Interactive",211.25,211.35},
{"BTC","Bitcoin",49292.0,49350},
{"ETH","Ethereum",1574.29,1574.85},
{"DOGE","Dogecoin",0.04929189,0.050011889999999996},
{"SOL","Solana",60.03,60.88},
{"XRP","XRP",0.803591,0.8101710000000001},
{"LTC","Litecoin",41.9,42.11},
}
local A=F.assets
local function money(n)
    if not n then return "--" end
    local s=string.format("%.0f",math.abs(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")
    return (n<0 and "-$" or "$")..s
end
local function price(n)return string.format(n<1 and "$%.6f" or "$%.2f",n) end
local function units(n)return string.format("%.8f",n):gsub("0+$",""):gsub("%.$","") end
local function noise(i,d,seed)
    local v=math.sin(i*73.71+d*17.23+seed*9.86)*43758.5453
    return v-math.floor(v)-.5
end
function F.quote(i,d)
    local a=A[i]
    if d==0 then return a[3] end
    if d==-1 then return a[4] end
    local amp=i>14 and .16 or .065
    return a[3]*math.exp(amp*(noise(i,d,1)+math.sin(d*.32+i)*.65+math.sin(d*.077+i*2)*1.6))
end
function F.date(call)
    local function read(n)local ok,v=call(n,"->i32");if ok and type(v)=="number" and v==math.floor(v) then return v end end
    local y=read("CLOCK::GET_CLOCK_YEAR");local m=read("CLOCK::GET_CLOCK_MONTH");local d=read("CLOCK::GET_CLOCK_DAY_OF_MONTH")
    if not y or not m or not d or m<0 or m>12 or d<1 or d>31 or y<0 or y>9999 then return end
    -- Stable monotone day key, including month and year rollovers.
    return y*372+m*31+d
end
local function encode(p)
    local s={"FK1",tostring(p.date),tostring(p.day)}
    for i,a in ipairs(A) do
        if p[i] then table.insert(s,a[1]..":"..string.format("%.0f",p[i])) end
    end
    return table.concat(s,"|")
end
local function decode(s)
    if type(s)~="string" then return end
    local date,day=s:match("^FK1|(%d+)|(%d+)")
    if not date or tonumber(day)>5000000 then return end
    local p={date=tonumber(date),day=tonumber(day)}
    for sym,q in s:gmatch("|(%u+):(%d+)") do
        for i,a in ipairs(A) do if sym==a[1] and tonumber(q)<=8e15 then p[i]=tonumber(q) end end
    end
    if encode(p)==s then return p end
end
local actions={"BUY","SELL","SELL ALL UNITS","SELL ALL STOCKS"}
local sizes={.0001,.001,.01,.1,1,5,10,25,50,100,500,1000,10000,100000}
-- Keep the position ledger in the same character and story generation as
-- supplies. A legacy standalone record is imported only after strict decoding.
function F.portfolio(api,host,B,context,commit)
    local function get(k,gen)
        if gen==nil then return host.storage.get(k) end
        local g,data,reason=host.gameui.save_get(k)
        if g~=gen or reason=="not_read" then error("portfolio generation unavailable") end
        return data
    end
    local function identity(key,gen)
        return key.."/"..tostring(gen or "local")
    end
    api.mining=function()local _,_,p=context();return p and p.industry and p.industry.earned or 0 end
    api.read=function()
        local key,gen,p=context()
        if not key then return end
        local id=identity(key,gen)
        if p.portfolio then return id,p.portfolio end
        local legacy=key:gsub("%.pack%.",".fin.")
        local raw=get(legacy,gen)
        return id,raw,raw~=nil and raw~=""
    end
    api.save=function(id,data)
        local key,gen,p=context()
        if not key or id~=identity(key,gen) or not decode(data) then return false end
        local n=B.copy(p);n.portfolio=data
        if not commit(n) then return false end
        local ok,valid=pcall(function()
            local blob=B.restore(get(key,gen),function(suffix)return get(key..suffix,gen) end)
            local restored=blob and B.decode(blob)
            return restored and restored.portfolio==data
        end)
        if ok and valid then return true end
        local k,g,current=context()
        if k==key and g==gen and current==n then
            n.portfolio=p.portfolio
            if not commit(p) then api.uncertain=true end
        else api.uncertain=true end
        return false
    end
    return api
end
function F.new(api)
    local function persist(id,data)
        local ok,result=pcall(api.save,id,data)
        return ok and result==true
    end
    local r={index=1,action=1,size=5,age=0}
    function r:refresh()
        self.age=0;self.cash,self.bank=api.balance()
        local ok,id,raw,legacy=pcall(api.read)
        local today=api.day()
        self.p=nil
        if not ok or not id or not today then self.message="Waiting for character save and game clock";return end
        local p
        if raw==nil or raw=="" then p={date=today,day=0} else p=decode(raw) end
        if not p then self.message="Portfolio data invalid. Trading paused";return end
        if today>p.date then
            local delta=today-p.date
            if delta<=4 and today%31==1 then delta=1 end
            p.day=p.day+delta;p.date=today
        end
        if (legacy or (raw and raw~="" and raw~=encode(p))) and not persist(id,encode(p)) then self.message="Portfolio save unavailable";return end
        if self.id~=id or self.day~=p.day or self.raw~=encode(p) then self.preview=nil;self.message=nil end
        self.p=p;self.id=id;self.day=p.day;self.raw=encode(p)
        self.total=0;self.crypto=0
        for i=1,#A do
            local value=(p[i] or 0)/1e8*F.quote(i,p.day)
            if i<=14 then self.total=self.total+value else self.crypto=self.crypto+value end
        end
    end
    function r:order()
        local p=self.p
        if not p or not self.bank then return nil,"BUCK ME or save unavailable" end
        local n=table.clone(p);local amount=0
        local buy=self.action==1
        local first=self.action==4 and 1 or self.index
        local last=self.action==4 and 14 or self.index
        for i=first,last do
            local have=p[i] or 0
            local qty=self.action>=3 and have or math.floor(sizes[self.size]*1e8+.5)
            if not buy and qty>have then return nil,"Insufficient units" end
            local remain=have+(buy and qty or -qty)
            if remain>8e15 then return nil,"Position limit reached" end
            n[i]=remain>0 and remain or nil
            amount=amount+qty/1e8*F.quote(i,p.day)
        end
        local net=buy and -math.ceil(amount) or math.floor(amount)
        if net==0 then return nil,"Choose at least $1 in sale value" end
        if self.bank+net<0 then return nil,"Insufficient BUCK ME funds" end
        if self.bank+net>2147483647 then return nil,"BUCK ME capacity exceeded" end
        return {net=net,data=encode(n),bank=self.bank,id=self.id,raw=self.raw}
    end
    function r:trade()
        if api.uncertain then self.lock=true;return end
        if self.lock or not api.ready() then return end
        local old=self.preview;self:refresh()
        local q,why=self:order()
        if not q then self.preview=nil;self.message=why;return end
        if not old or old.net~=q.net or old.data~=q.data or old.bank~=q.bank or old.id~=q.id or old.raw~=q.raw then
            self.preview=q;self.message=nil;return
        end
        self.preview=nil
        -- Reserve changes before moving money. Roll back either side on a verified refusal.
        self.lock=true
        if not persist(q.id,q.data) then self.lock=false;self.message="Save refused. No funds moved";return end
        local after=api.move(q.net)
        if after~=q.bank+q.net then
            local _,actual=api.balance()
            if actual==q.bank+q.net then after=actual
            elseif actual==q.bank or (actual and math.abs(actual-q.bank)<math.abs(q.net) and (actual-q.bank)*q.net>0 and api.move(q.bank-actual)==q.bank) then
                if persist(q.id,q.raw) then self.lock=false;self.message="Trade refused. Portfolio restored";return end
            end
        end
        if after~=q.bank+q.net then self.message="Settlement uncertain. Check BUCK ME and reload your backup";return end
        self.lock=false;self:refresh();self.message="Settled. Save game before exit  /  "..(q.net>0 and "+" or "")..money(q.net)
    end
    function r:input(dt)
        local b=api.bind
        self.age=self.age+dt
        if self.age>=1 then self:refresh() end
        if self.preview and b("context") then self.preview=nil;return end
        if b("confirm") or api.click() then self:trade();return end
        local direction=api.section("prev") and -1 or api.section("next") and 1 or 0
        local move=b("up") and -1 or b("down") and 1 or 0
        local change=b("left") and -1 or b("right") and 1 or 0
        if direction~=0 or move~=0 or change~=0 or b("context") then
            self.preview=nil;self.message=nil
            local crypto=self.index>14
            if direction~=0 then self.index=crypto and 1 or 15;self.action=1
            elseif move~=0 then local start=crypto and 15 or 1;self.index=start+(self.index-start+move)%(crypto and 6 or 14)
            elseif change~=0 then self.size=math.clamp(self.size+change,1,#sizes)
            else self.action=self.action%(crypto and 3 or 4)+1 end
        end
    end
    function r:draw(rect,txt,P)
        local i=self.index;local a=A[i];local d=self.day or 0
        local mint={.36,.94,.72,1};local blue={.53,.73,1,1};local red={1,.46,.45,1}
        local function label(x,y,s,n,c,align)txt(x,y,s,n,c or P.text,true,align or 0) end
        rect(58,78,1484,756,P.background,12)
        label(88,99,"FIELDKIT / FINANCE",22,mint)
        if api.mining then label(800,102,"MINING DEPOSITS  "..money(api.mining()),14,mint,1) end
        label(1510,102,"SIMULATED MARKET    /    DAY "..(d+1).."    /    USD",15,P.muted,2)
        for k,item in ipairs({{"WALLET",self.cash},{"BUCK ME   /   TRADING",self.bank},{"STOCK VALUE",self.total},{"DIGITAL WALLET",self.crypto}}) do
            local x=88+(k-1)*358
            rect(x,144,346,87,P.panel,8)
            label(x+18,155,item[1],14,k==2 and mint or P.muted)
            label(x+18,180,money(item[2]),27,k==4 and blue or P.text)
        end
        if not self.p then label(800,415,self.message or "Loading portfolio",21,P.warning,1);return end
        local crypto=i>14
        for k,title in ipairs({"STOCKS","CRYPTO"}) do
            local selected=(k==2)==crypto;local x=88+(k-1)*242
            rect(x,250,234,42,selected and P.selected or P.card,6)
            label(x+117,261,title,16,selected and mint or P.muted,1)
        end
        local start=crypto and 15 or math.clamp(i-4,1,6)
        for j=start,math.min(start+8,crypto and 20 or 14) do
            local y=303+53*(j-start);local q=F.quote(j,d);local pct=100*(q/F.quote(j,d-1)-1)
            rect(88,y,476,49,j==i and P.selected or P.panel,5)
            if j==i then rect(88,y,4,49,mint,2) end
            label(104,y+6,A[j][1],17)
            label(104,y+27,self.p[j] and units(self.p[j]/1e8).." held" or A[j][2],12,P.muted)
            label(444,y+14,price(q),16,P.text,2)
            label(550,y+14,string.format("%+.2f%%",pct),15,pct>=0 and mint or red,2)
        end
        local q=F.quote(i,d)
        rect(583,250,927,350,P.panel,8)
        label(608,269,a[2],23)
        label(1480,267,price(q),25,mint,2)
        label(608,309,"14 DAYS    /    SIMULATED HISTORY",13,P.muted)
        label(1480,309,"7 DAYS    /    RANDOM SCENARIO",13,blue,2)
        local points={};local low,high=q,q
        for t=-14,7 do
            local value=t<=0 and F.quote(i,d+t) or points[t+14]*(1+noise(i,t,d+121)*(crypto and .15 or .06))
            table.insert(points,value);low=math.min(low,value);high=math.max(high,value)
        end
        for k=0,4 do
            rect(611,349+k*43,730,1,P.border)
            label(1480,340+k*43,price(high-(high-low)*k/4),13,P.muted,2)
        end
        for k,v in ipairs(points) do
            local x=611+(k-1)*34
            local y=349+172*(high-v)/math.max(1e-10,high-low)
            if k<=15 then rect(x,y,29,522-y,{.2,.87,.6,.07},2) end
            if k==15 then rect(x,342,1,185,mint);label(x,538,"TODAY",12,mint,1) end
            if points[k+1] then
                local dy=172*(v-points[k+1])/math.max(1e-10,high-low)
                for t=0,16 do
                    if k<15 or t%5<2 then rect(x+2*t,y+dy*t/17+math.min(0,dy/17),3,math.abs(dy/17)+2,k<15 and mint or blue,1) end
                end
            end
            rect(x-3,y-3,7,7,k<=15 and mint or blue,4)
        end
        label(611,538,"-14D",12,P.muted);label(1325,538,"+7D",12,blue,2)
        label(611,568,"HELD   "..units((self.p[i] or 0)/1e8).." "..a[1].."     /     "..money((self.p[i] or 0)*q/1e8),16)
        local order,why=self:order()
        local action=actions[self.action]
        rect(583,615,927,165,P.card,8)
        label(609,632,action.."   /   "..(self.action==4 and "EQUITIES ONLY" or a[1]),19,self.action==1 and mint or P.warning)
        label(1482,632,self.action<3 and ("<   "..units(sizes[self.size]).." units   >") or "Entire position",17,P.text,2)
        label(609,672,order and ("BUCK ME   "..money(order.bank).."   >   "..money(order.bank+order.net)) or why,18)
        label(1482,672,order and money(order.net) or "",19,mint,2)
        rect(607,713,877,48,self.preview and P.selected or P.background,6)
        label(1045,728,self.lock and "Settlement uncertain. Trading locked" or self.preview and "CONFIRM "..action.."    /    Enter or Cross again     |     RMB or Triangle cancels" or self.message or "Enter / Cross    Review order",15,self.preview and P.accent or P.text,1)
        label(89,798,"Q E / LT RT   Market      Up Down   Asset      Left Right   Units      RMB / Triangle   Buy or sell      Enter / Cross   Review or confirm",15,P.muted)
    end
    return r
end
return F

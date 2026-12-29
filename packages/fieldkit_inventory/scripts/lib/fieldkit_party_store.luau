-- Paged, protagonist-specific recruitment ledger. No gameplay party-size cap.
-- One verified page per mutation; a new page is published by its manifest last.
local S={pageSize=64,cap=100}
local function int(n,a,b)return type(n)=="number" and n==math.floor(n) and n>=a and n<=b end
function S.hash(h)
    if type(h)~="string" then return nil end
    local v=h:gsub("^0[xX]",""):upper()
    if #v>16 or not v:match("^%x+$") or not v:find("[1-9A-F]") then return nil end
    return "0x"..string.rep("0",16-#v)..v
end
-- Monotonic lifetime hire price prevents dismiss/recruit abuse. Linear curve.
function S.hirePrice(hired) return 10000+10000*math.max(0,hired) end
function S.upgradePrice(lvl) return 1000+250*(lvl-1) end
function S.bonuses(lvl)
    local n=math.max(0,math.min(99,lvl-1))
    return n*.01,math.floor(n*.20),n*.003 -- +99% health, +19 accuracy points, +29.7% run rate
end
function S.encode(page)
    local rows={"FIELDKIT_PARTY_PAGE_1"}
    for _,m in ipairs(page) do rows[#rows+1]=table.concat({m.id,m.model,m.level,m.state,m.armed and 1 or 0},",") end
    return table.concat(rows,"\n")
end
function S.decode(blob,p)
    if type(blob)~="string" or #blob>4096 or not blob:match("^FIELDKIT_PARTY_PAGE_1\n") then return nil end
    local rows={}
    for l in blob:sub(23):gmatch("[^\n]+") do
        local id,h,lvl,state,armed=l:match("^(%d+),(0x%x+),(%d+),([AFD]),([01])$")
        id,lvl=tonumber(id),tonumber(lvl)
        if not int(id,1,1000000000) or id~=(p-1)*S.pageSize+#rows+1 or not int(lvl,1,S.cap) or S.hash(h)~=h then return nil end
        rows[#rows+1]={id=id,model=h,level=lvl,state=state,armed=armed=="1"}
    end
    if #rows<1 or #rows>S.pageSize or S.encode(rows)~=blob then return nil end
    return rows
end
function S.new(host,namespace)
    local prefix=namespace=="pets" and "fieldkit.pets." or "fieldkit.party."
    local r={ready=false,pages={},members={},hired=0,count=0,status="Waiting for story save",pageCount=0,loading=nil}
    local function keyFor(self,p) return self.key.."."..string.format("%06d",p) end
    local function read(self,key)
        if self.mode=="story" then
            local ok,g,b,reason=pcall(host.gameui.save_get,key)
            return ok and g==self.gen and reason~="not_read",b
        elseif self.mode=="local" then local ok,b=pcall(host.storage.get,key);return ok,b end
        return false
    end
    local function write(self,key,blob)
        if #blob>4096 then return false end
        local ok,v
        if self.mode=="story" then ok,v=pcall(host.gameui.save_set,key,self.gen,blob)
        elseif self.mode=="local" then ok,v=pcall(host.storage.set,key,blob)
        else return false end
        return ok and v==true
    end
    function r:clear()
        self.ready=false;self.pages={};self.members={};self.hired=0;self.count=0;self.pageCount=0;self.loading=nil;self.key=nil;self.mode=nil;self.gen=nil;self.bad=false
        self.status="Waiting for story save"
    end
    function r:bind(char,mode,gen,packReady)
        local k=char and prefix..string.format("%08X",char) or nil
        if k~=self.key or mode~=self.mode or gen~=self.gen then
            self:clear();self.key=k;self.mode=mode;self.gen=gen
        end
        if not k or not packReady or not mode then
            if self.ready or self.loading then self.ready=false;self.loading=nil;self.pages={};self.members={};self.hired=0;self.count=0;self.pageCount=0 end
            return
        end
        if self.bad or self.ready then return end
        if not self.loading then
            local ok,b=read(self,k)
            if not ok then return end
            if b==nil then self.ready=true;self.status="Roster ready";return end
            local n=type(b)=="string" and tonumber(b:match("^FIELDKIT_PARTY_1|(%d+)$"))
            if not int(n,1,math.ceil(1000000000/S.pageSize)) then self.bad=true;self.status="Roster manifest unreadable; no changes made";return end
            self.pageCount=n;self.loading=1;self.status="Loading party roster"
        end
        local i=self.loading
        local ok,b=read(self,keyFor(self,i));if not ok then return end
        local page=S.decode(b,i)
        if not page or (i<self.pageCount and #page~=S.pageSize) then self.bad=true;self.status="Roster page unreadable; no changes made";return end
        self.pages[i]=page
        for _,v in ipairs(page) do self.members[v.id]=v;self.hired=v.id;if v.state~="D" then self.count=self.count+1 end end
        if i==self.pageCount then self.ready=true;self.loading=nil;self.status="Roster ready" else self.loading=i+1 end
    end
    function r:verify()
        if not self.ready or not self.key then return false end
        local ok,b=read(self,self.key)
        return ok and ((self.pageCount==0 and b==nil) or b=="FIELDKIT_PARTY_1|"..self.pageCount)
    end
    function r:price() return S.hirePrice(self.hired) end
    function r:add(model,armed)
        model=S.hash(model)
        if not self:verify() or not model then return nil end
        local id=self.hired+1
        local p=math.floor((id-1)/S.pageSize)+1
        local old=self.pages[p] or {}
        local page={};for i,m in ipairs(old) do page[i]=m end
        local m={id=id,model=model,level=1,state="A",armed=armed==true}
        page[#page+1]=m
        if not write(self,keyFor(self,p),S.encode(page)) then return nil end
        if p>self.pageCount and not write(self,self.key,"FIELDKIT_PARTY_1|"..p) then return nil end
        self.pages[p]=page;self.pageCount=math.max(p,self.pageCount);self.members[id]=m;self.hired=id;self.count=self.count+1
        return m
    end
    function r:change(id,action)
        local old=self.members[id]
        if not old or old.state=="D" or not self:verify() then return nil end
        local m={id=id,model=old.model,level=old.level,state=old.state,armed=old.armed}
        if action=="upgrade" and old.state=="A" and old.level<S.cap then m.level=old.level+1
        elseif action=="dismiss" then m.state="D"
        elseif action=="fallen" and old.state=="A" then m.state="F"
        elseif namespace=="pets" and action=="deploy" and old.state=="A" then m.armed=true
        elseif namespace=="pets" and action=="recall" and old.state=="A" then m.armed=false
        else return nil end
        local p=math.floor((id-1)/S.pageSize)+1;local loc=(id-1)%S.pageSize+1
        local page={};for i,v in ipairs(self.pages[p]) do page[i]=i==loc and m or v end
        if not write(self,keyFor(self,p),S.encode(page)) then return nil end
        self.pages[p]=page;self.members[id]=m
        if m.state=="D" then self.count=self.count-1 end
        return m
    end
    function r:roster()
        local out={};for i=1,self.hired do local m=self.members[i];if m and m.state~="D" then out[#out+1]=m end end
        return out
    end
    return r
end
return S

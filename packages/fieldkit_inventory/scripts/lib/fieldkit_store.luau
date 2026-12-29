-- Main store. Only pack reserve orders use the original weight-limited pack.
local V=require("@/fieldkit_vendors")
local S={presets={10,30,100},sections={"BUY","SELL","AMMUNITION","EXTRACT"}}
local cats={"All","Weapons","Ammunition","Food","Beverages","Medical","Drugs","Supplements","Clothing","Equipment","Misc","Implants"}
local sorts={"Original","Name","Price","Rarity","Category"}
local function cat(v,d)
 if v.type=="implant" then return 12 end
 if v.type=="gunshop" or v.type=="tradegun" then return 2 end
 if v.type=="ammoshop" or v.id=="ammo_cache" then return 3 end
 if v.type=="equipment" then return (v.kind=="nvg" or v.named) and 10 or 9 end
 if v.type=="packupgrade" then return 10 end
 if not d then return 11 end
 if d.category=="Supplements" then return 8 end
 if d.kind=="drug" or d.category=="Recreational Drugs" or d.category=="Stimulants" then return 7 end
 return ({food=4,drink=5,medical=6})[d.kind] or 11
end
function S.new(B,A,api)
    local s={section=1,index=1,mode=2,custom=1,query="",rows={}}
    local bn=api.bindName or function(k)return ({context="RMB / Y",shopSort="T / RS",shopTextSearch="LS",back="ESC / B"})[k] or k end
    function s:reset()
        self.gallery=true;self.vendorCursor=1;self.vendor=1;self.filter=1;self.sort=1;self.units=1;self.section=1;self.index=1;self.mode=2;self.query="";self.search=false;self.preview=nil;self.age=1;self.help=false
    end
    function s:overview()
        if self.job then return false end
        self.vendorCursor=self.section==4 and 9 or self.section==3 and 2 or self.vendor or 1
        self.gallery=true;self.preview=nil;self.search=false;self.help=false;self.query="";self.units=1;self.age=1
        return true
    end
    local function pool(row)
        local items=A.find(row.hash,api.X,api.weapons())
        if #items==0 then return end
        local cap=A.capacity(api.call,api.player(),row.hash,items)
        local n=api.count(row.hash)
        if cap and n and cap>=n then return n,cap end
    end
    local function plan(rows,selected,mode,custom)
        local q={lines={},total=0,signature="",skipped=0}
        local seen={}
        for _,row in ipairs(rows) do
            if row.type=="ammoshop" and not seen[row.hash] and (mode==7 or row.hash==selected.hash) then
                seen[row.hash]=true
                local n,cap=pool(row)
                if not n then q.skipped=q.skipped+1
                elseif cap>n then
                    local qty=mode==4 and custom or S.presets[mode] or cap-n
                    if qty>cap-n or qty<1 or math.floor(qty)~=qty then return nil,"Choose a smaller quantity or refill" end
                    local price=api.X.talentPrice({kind="ammo",id="ammo_cache",price=qty*row.baseUnit})
                    if price<=0 then return nil,"Price unavailable" end
                    table.insert(q.lines,{hash=row.hash,label=row.label,n=n,target=n+qty,price=price})
                    q.total=q.total+price;q.signature=q.signature.."|"..row.hash.."/"..n.."/"..qty.."/"..price
                end
            end
        end
        if #q.lines==0 then return nil,q.skipped>0 and "Equip a compatible weapon to verify capacity" or "Ammo full" end
        return q
    end
    s.plan=plan
    -- One outstanding native write. Require two exact readbacks, debit once.
    function s:tick(dt)
        local j=self.job;if not j then return end
        if j.player~=api.player() or j.key~=api.key() then self.job=nil;api.notify("Character changed. Check ammo before retrying");return end
        local v=j.lines[j.i]
        if not v then
            if not j.undo then
                local valid=api.ready() and api.X.paymentLabel()==j.account and api.balance()==j.balance
                for _,r in ipairs(j.lines) do if api.count(r.hash)~=r.target then valid=false end end
                if valid and api.X.debit(j.total) then
                    self.job=nil;if api.reputation then api.reputation(2,j.total) end;self:refresh();api.notify("Ammo confirmed / $"..j.total);return
                end
                j.undo=true;j.i=#j.lines;return
            end
            self.job=nil;self.age=1;api.notify(j.uncertain and "Ammo rollback uncertain. Check reserves" or "Ammo cancelled / no charge");return
        end
        local goal=j.undo and v.n or v.target
        local n=api.count(v.hash)
        if not j.sent then
            if not j.undo and (n~=v.n or not api.ready() or #A.find(v.hash,api.X,api.weapons())==0) then j.undo=true;j.i=j.i-1;return end
            if j.undo and n==v.n then j.i=j.i-1;return end
            if j.undo and (not n or n>v.target or n<v.n) then j.uncertain=true;j.i=j.i-1;return end
            j.sent=true;j.time=0;j.stable=0
            if not api.write(v.hash,goal) then j.time=3 end
            return
        end
        j.time=j.time+dt;j.stable=n==goal and j.stable+1 or 0
        if j.stable>=2 then
            api.X.refreshAmmoRows(v.hash,n);j.sent=false;j.i=j.i+(j.undo and -1 or 1)
        elseif j.time>3 then
            if j.undo then j.uncertain=true;j.i=j.i-1 end
            j.undo=true;j.sent=false
        end
    end
    function s:refresh()
        api.X.shopPath=self.section==4 and api.X.ascensionPath() or nil
        self.age=0;self.rows={};self.quote=nil;self.funds=api.balance();self.cash=api.wallet();local p=api.pack()
        if not p then return end
        local list={}
        if self.section==1 or self.section==3 then
            self.all=api.goods()
            for _,v in ipairs(self.all) do
                if (self.section==1 or v.type=="ammoshop") and api.X.itemEnabled(v) then
                    v.label=v.label or string.format("Throwable %08X",v.hash)
                    table.insert(list,v)
                end
            end
        else
            for h,g in pairs(p.weaponLoot) do
                if g.state=="s" and not (p.stashGuns and p.stashGuns[h]) then
                    local base=api.lookup(g.base)
                    if base then
                        local val=B.exchange(p,h)
                        table.insert(list,{type="tradegun",art=api.X.weaponArt and api.X.weaponArt[g.base],hash=h,kind=base.kind,label=base.label.." "..string.format("%04X",h%65536),price=self.section==4 and val or B.market.sale*val})
                    end
                end
            end
            table.sort(list,function(a,b)return a.hash<b.hash end)
            if self.section==2 then for _,r in ipairs(api.sales()) do r.price=api.X.talentSale(B.byId[r.id]);table.insert(list,r) end end
        end
        for i,v in ipairs(list) do
            local def=B.byId[v.id];v.c=cat(v,def);v.specialist=V.category(v,def,v.c)
            if self.section==2 then v.price=V.salePrice(p,v.specialist,v.price) end
            local rank=({Legendary=5,Epic=4,Rare=3,Uncommon=2})[v.rarity or (def and def.rarity)] or (v.named and 3 or 1)
            v.order=({i,v.label,v.price or 0,-rank,cats[v.c]})[self.sort or 1]
            if V.matches(v,def,v.c,self.vendor or 1,self.section) and (self.section~=1 or (self.filter or 1)==1 or v.c==self.filter) and (v.label.." "..(def and def.category or "").." "..cats[v.c]):upper():find(self.query,1,true) then table.insert(self.rows,v) end
        end
        if self.section==1 and (self.sort or 1)>1 then table.sort(self.rows,function(a,b) if a.order==b.order then if a.label==b.label then return tostring(a.hash)<tostring(b.hash) end;return a.label<b.label end;return a.order<b.order end) end
        self.index=math.clamp(self.index,1,math.max(1,#self.rows))
        local row=self.rows[self.index]
        if row and row.type=="ammoshop" then
            row.live,row.cap=pool(row);local names={}
            for _,w in pairs(api.weapons()) do if w.ammoType==row.hash then table.insert(names,w.label or "?") end end
            table.sort(names);row.compat=table.concat(names,", ")
            if self.section==3 then self.quote,self.reason=plan(self.all,row,self.mode,self.custom) end
        end
    end
    function s:order()
        if not api.ready() then return end
        local old=self.rows[self.index];self:refresh()
        local v=self.rows[self.index];local p=api.pack()
        if not p or not v or not old or old.id~=v.id or old.hash~=v.hash or old.type~=v.type then self.preview=nil;return end
        local q=self.section==3 and self.quote or nil
        if self.section==3 and not q then api.notify(self.reason);self.preview=nil;return end
        if self.section==1 and v.type=="shop" then v.units=self.units or 1 end
        local total=q and q.total or (v.price and v.price*(v.units or 1))
        local balance=api.balance()
        if (self.section==1 or q) and (not balance or not total or balance<total) then api.notify("Insufficient funds or balance unavailable");self.preview=nil;return end
        local path=self.section==4 and api.X.shopPath or nil
        if self.section==4 and not path then self.preview=nil;api.notify("Requires Good or Evil karma");return end
        local id=table.concat({path or "-",p.grace,self.section,self.vendor or 1,v.hash,v.id or "",v.type,total or 0,api.X.paymentLabel(),api.key(),q and q.signature or "",p.blessings,balance or -1,v.buyQty or v.units or 0},":")
        if not self.preview then self.preview=id;self.page=1;return end
        local match=self.preview==id;self.preview=nil
        if not match then api.notify("Order changed. Review again");return end
        if q then q.account=api.X.paymentLabel();q.player=api.player();q.key=api.key();q.balance=balance;q.i=1;self.job=q
        elseif v.type=="tradegun" then
            if api.protected(v.hash) then api.notify("Protected or active weapon");return end
            local n=B.exchangeGun(p,v.hash,self.section==4 and path or false)
            if not n then api.notify("Trade refused");return end
            if self.section==4 then
                V.add(n,9,v.price*100);api.notify(api.commit(n) and (path.." extraction / +"..v.price) or "Save refused")
            else if api.sellGun(p,n,v.price) and api.reputation then api.reputation(v.specialist,v.price) end end
        elseif self.section==2 and v.type=="supply" then
            local n=B.copy(p);if B.take(n,"supply",v.id,1) and v.price and v.price>0 then if api.sellGun(p,n,v.price) and api.reputation then api.reputation(v.specialist,v.price) end else api.notify("Sale unavailable") end
        else if api.buy(v) and api.reputation then api.reputation(v.specialist,v.price*(v.units or 1)) end end
        self:refresh()
    end
    function s:input(dt)
        local X=api.X;local b=X.bind;local key=api.keypress
        self.age=self.age+dt
        if self.job then return end
        if self.search then
            if key("ENTER") or key("ESCAPE") or b("back") then self.search=false
            elseif key("BACKSPACE") then self.query=self.query:sub(1,-2)
            elseif key("SPACE") then self.query=self.query.." "
            else for i=48,90 do if (i<=57 or i>=65) and key(i) and #self.query<32 then self.query=self.query..string.char(i) end end end
            self.index=1;self:refresh();return
        end
        if self.help then if b("remove") or b("back") or b("context") then self.help=false end;return end
        if self.gallery then V.input(self,X,api);return end
        if self.preview then
            if b("back") or b("context") then self.preview=nil
            elseif b("confirm") or key("LMB") then self:order()
            elseif b("down") and self.quote and self.page+6<=#self.quote.lines then self.page=self.page+6
            elseif b("up") then self.page=math.max(1,self.page-6) end
            return
        end
        local d=X.localTabBind("next") and 1 or X.localTabBind("prev") and -1 or 0
        local move=b("up") and -1 or b("down") and 1 or b("pageup") and -9 or b("pagedown") and 9 or 0
        if move~=0 or d~=0 then self.units=1 end
        if d~=0 then self.section=(self.section-1+d)%4+1;if self.vendor==9 and self.section~=4 then self.vendor=1 end;self.query="";self.index=1;self.age=1
        elseif b("remove") and not (self.section==3 and self.mode==4 and b("shopAmmoDown")) then self:overview()
        elseif self.section==1 and (b("context") or b("shopSort")) then
            if b("context") then self.filter=(self.filter or 1)%#cats+1 else self.sort=(self.sort or 1)%#sorts+1 end
            self.index=1;self.age=1
        elseif self.section==1 and b("shopTextSearch") and X.gear then
            X.gear.edit={text="",i=1,letter="A",done=function(s)self.query=s:upper();self.index=1;self:refresh();return true end}
        elseif b("search") then self.units=1;self.search=true;self.query=""
        elseif move~=0 and #self.rows>0 then self.index=(self.index-1+move)%#self.rows+1;self.age=1
        elseif self.section==1 and (b("left") or b("right")) then self.units=math.clamp((self.units or 1)+(b("right") and 1 or -1),1,10)
        elseif self.section==3 and (b("left") or b("right")) then self.mode=(self.mode-1+(b("right") and 1 or -1))%7+1;self.age=1
        elseif self.section==3 and self.mode==4 and (b("context") or b("favorite") or b("sort") or b("shopAmmoDown")) then self.custom=math.clamp(self.custom+(b("context") and 1 or -1)*(X.bindHeld("boost") and 10 or 1),1,1000000);self.age=1
        elseif b("confirm") or key("LMB") then self:order() end
        if self.age>=.5 then self:refresh() end
    end
    function s:draw(rect,txt,pal,icon,note,lang,fit)
        local p=api.pack();local a,t,m=pal.accent,pal.text,pal.muted
        rect(60,70,1480,780,pal.background,7)
        txt(92,94,"FIELDKIT / SHOP",29,a,true)
        txt(1504,100,"WALLET $"..(self.cash or "--").."    /    "..api.X.paymentLabel().." $"..(self.funds or "--").."    /    "..(p and p.blessings or 0).." BLESSINGS   /   "..(p and p.grace or 0).." GRACE",16,a,true,2)
        if self.help then
            for i,line in ipairs(B.guide()) do txt(110,222+(i-1)*43,line,17,i%3==1 and a or t,true) end
            txt(100,799,"DEL / X   RETURN",16,a,true);return
        end
        if self.gallery then V.directoryDraw(self,rect,txt,pal,icon,p,lang,fit);return end
        local vd=V.list[self.section==4 and 9 or self.section==3 and 2 or self.vendor or 1]
        icon({type="vendor",kind="misc",art="vendor_"..vd[4]},92,139,49,vd[5])
        txt(154,142,vd[1].." / "..vd[2],fit and fit(vd[1].." / "..vd[2],lang,15,450) or 15,vd[5],true)
        local rank,_,pts=V.rank(p,self.section==4 and 9 or self.section==3 and 2 or self.vendor or 1);txt(154,168,V.ranks[rank].." / "..pts.." RP",12,pal.muted,true)
        rect(425,171,185,23,pal.dark,3);local back=bn("back").." VENDORS";txt(517,175,back,fit and fit(back,lang,12,173) or 12,a,true,1)
        for i,name in ipairs(S.sections) do local x=620+(i-1)*222;rect(x,148,214,44,i==self.section and pal.selected or pal.card,5);txt(x+107,161,name,15,i==self.section and a or t,true,1) end
        if self.section==1 and p then txt(570,207,bn("context").." "..cats[self.filter or 1].."   "..bn("shopSort").." "..sorts[self.sort or 1].."   "..bn("shopTextSearch").." Search    "..math.floor((B.capacityNow(p)-B.weight(p))/10)/100 .." kg free",14,a,true) end
        txt(98,207,(self.search and "SEARCH: " or "")..self.query.."   "..self.index.." / "..#self.rows,15,m,true)
        local first=math.floor((self.index-1)/9)*9+1
        for i=first,math.min(first+8,#self.rows) do
            local r=self.rows[i];local y=236+(i-first)*56
            rect(90,y,712,52,i==self.index and pal.selected or pal.card,4)
            icon(r,98,y+4,44,a)
            local col=r.set and {.23,.95,.79,1} or a;if r.type=="tradegun" then local _,c=B.rarity(p,r.hash);col=c end
            txt(156,y+15,r.label:sub(1,41),16,t,true)
            txt(785,y+15,self.section==4 and ("+"..r.price..(api.X.shopPath=="Angelic" and " Grace" or api.X.shopPath=="Demonic" and " B" or " / locked")) or self.section==3 and ("$"..r.baseUnit.." / rd") or "$"..tostring(r.price or "--"),16,col,true,2)
        end
        local r=self.rows[self.index]
        rect(820,236,688,501,pal.panel,6)
        local function line(i,str,col)txt(846,255+i*35,str,16,col or t,true)end
        if not r or not p then line(1,"No matching items");line(3,"Nearby > RMB / Y > Collect for trade",a)
        else
            line(0,r.label:sub(1,50),a)
            if self.section==3 then
                local q=self.quote
                line(1,(r.compat or ""):sub(1,59),m)
                line(2,(r.live or "--").." OH / "..(r.cap or "--").." max   Missing "..(r.cap and r.cap-r.live or "--").."   $"..r.baseUnit.." base/round")
                line(3,({"Buy "..S.presets[1],"Buy "..S.presets[2],"Buy "..S.presets[3],"Custom "..self.custom.."   RMB/Y +   V/X -","Refill weapon","Refill type","Refill all verified pools"})[self.mode],a)
                if q then
                    local start=self.preview and self.page or 1
                    for i=start,math.min(start+5,#q.lines) do local v=q.lines[i];line(4+i-start,v.label:sub(1,32).."  +"..(v.target-v.n).."   $"..v.price) end
                    line(10,"Total $"..q.total.."   Remaining $"..((self.funds or 0)-q.total),a)
                    line(11,#q.lines.." pools / "..q.skipped.." unavailable / Up & Down review",m)
                else line(5,self.reason or "Select ammunition",m) end
            elseif r.type=="tradegun" then
                icon(r,1340,300,110,a)
                local tier,col=B.rarity(p,r.hash);local ranks=B.rank(p,r.hash)
                line(2,tier.."   LV "..B.weaponLevel(p,r.hash).level,col)
                line(4,"Damage +"..ranks[1].."   Accuracy +"..ranks[3])
                local path=api.X.shopPath
                local bal=path=="Angelic" and p.grace or p.blessings
                line(6,self.section==4 and (path and (path.." / "..bal.." > "..(bal+r.price)) or "Locked / Good or Evil karma required") or ("Wallet +$"..r.price),a)
                line(8,"Permanently removes this item and its upgrades.",pal.warning)
            else
                icon(r,849,295,125,a)
                line(6,r.type=="ammoshop" and ("Pack reserve / "..(r.buyQty or 0).." rounds") or r.type=="packupgrade" and ("Capacity rank "..r.level.." / "..B.packMax) or self.section==2 and "Sell one to vendor" or r.type=="shop" and "Supply order" or "Purchase one")
                if r.type=="gunshop" then
                    local base=api.lookup(r.hash)
                    if base then
                        line(7,(base.category or base.kind or ""):upper().."   /   "..string.format("%08X",r.hash),a)
                        line(8,"Stock weapon   /   "..(r.kind=="side" and "Sidearm" or r.kind=="long" and "Long gun" or r.kind),m)
                    end
                end
                if r.type=="implant" then
                    line(7,r.rarity.." / LAZARUS implant",a);line(8,require("@/fieldkit_implants").description(r.slot,r.tier,1),m);line(9,"Manage and upgrade in IMPLANTS.",m)
                end
                if r.type=="equipment" then
                    line(7,"Permanent FieldKit gear for this character",a)
                    if r.kind=="facemask" then
                        line(8,"Filter life "..(r.filterCapacity/60).." min / intensity 1",a)
                        line(9,"Equip in Loadout / Face Mask; replace filters as needed.",m)
                    elseif r.description then
                        line(8,r.set and ("SET / "..r.set) or "Legendary footwear",{.23,.95,.79,1});line(9,r.description,m)
                    elseif r.named then
                        line(8,"Indestructible   /   "..r.protection.."% damage reduction",a)
                        line(9,"Equip in Armor. No outfit change.",m)
                    else line(8,r.kind=="nvg" and "Loadout > NVG > Enter / A to switch" or "Outfit checked before payment. Equip under Armor.",m) end
                end
                if r.type=="ammoshop" then line(7,(r.live or "--").." OH / "..(p.ammo[r.hash] or 0).." PACK");line(8,"For direct delivery use Ammunition.",m);line(9,"Reserve only. Auto-load depends on game capacity.",m) end
                if r.type=="shop" and B.byId[r.id] then
                    local def=B.byId[r.id]
                    local n=self.units or 1
                    line(7,(def.category or def.kind).." / Owned "..(p.supplies[r.id] or 0),a)
                    if def.channel then line(8,def.summary);line(9,def.detail);line(11,def.penalty>0 and (def.channel=="Guard" and "Melee -" or "Water drain +")..def.penalty.."%" or "Replaces same channel",m) end
                    if def.radiation then line(8,def.detail,m) end
                    if def.gpu then line(8,def.detail,m);line(9,"Install in Base of Operations / Bitcoin Farm.",m) end
                    if def.traumaDetail and (not def.channel or (api.X.med and api.X.med:detail(r.id))) then line(def.channel and 6 or 8,def.traumaDetail,m) end
                    line(10,"Left / Right   x"..n.."    $"..(r.price*n)..(def.sell and def.sell>0 and ("    Trade $"..api.X.talentSale(def)) or ""),a)
                else line(10,"$"..tostring(r.price or "--"),a) end
            end
            line(12,self.job and "Verifying live ammunition..." or self.preview and "CONFIRM / Enter or A     Cancel / Back" or "Enter / A   Review transaction",a)
        end
        txt(96,752,(self.preview or self.job) and "" or note,16,a,true)
        txt(96,805,"Q E / LT RT   SECTION     UP DOWN   ITEM     LEFT RIGHT   AMMO MODE     /   SEARCH     ESC / B   VENDORS     ENTER / A   REVIEW",14,m,true)
    end
    return s
end
return S

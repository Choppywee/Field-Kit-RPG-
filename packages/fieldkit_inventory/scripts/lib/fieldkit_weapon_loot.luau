-- Native unique firearm definitions and persistent position-bound loot records.
-- Registration is delayed until pickup; no game inventory changes on death.
local M={}
local Industry=require("@/fieldkit_industry")
local function collected(B,p,h)
    local g=p.weaponLoot[h]
    if not g or not g.hunt or g.counted then return end
    g.counted=true
    local name=B.rarity(p,h)
    local stats=p.frStats
    if name:match("^LEGENDARY") then stats.legendaryCollected=math.min(1e9,stats.legendaryCollected+1)
    elseif name=="DEMONIC" then stats.demonicCollected=math.min(1e9,stats.demonicCollected+1) end
end
local tiers={{0,1},{2,3},{4,7},{8,15},{16,31},{32,40}}
function M.roll(random,special,bonus)
    local weights=special=="boss" and {2,8,18,32,27,13} or special=="elite" and {8,18,30,27,13,4} or {40,30,16,9,4,1}
    if bonus and bonus>1 then local high=weights[5]+weights[6];local target=math.min(95,high*bonus);local normal=(100-target)/(100-high);for i=1,4 do weights[i]=weights[i]*normal end;weights[5]=weights[5]*target/high;weights[6]=weights[6]*target/high end
    local n=random(1,100);local tier=1
    for i,w in ipairs(weights) do n=n-w;if n<=0 then tier=i;break end end
    local t=tiers[tier];local sum=random(t[1],t[2])
    local damage=random(math.max(0,sum-20),math.min(20,sum))
    local accuracy=sum-damage
    return {damage,0,accuracy,0,damage,0,accuracy,0}
end
M.display={glow=true,names=true,rarity=true,levels=true,quantity=true,distance=true,range=40,named=15,detail=5,expanded=3,opacity=.92,scale=1,limit=14,colors={}}
-- Handles are session-only. Never serialize or resolve a stale corpse on reload.
local function tint(g,weapon,cash,base)
    if weapon then return base,5 end
    if g.id=="rare_kit" then return base,4 end
    if cash or g.id=="cash" then return {.99,.78,.22,1},3 end
    if g.ammo or g.id=="ammo_cache" then return {.22,.72,1,1},1 end
    if g.id=="bandage" or g.id=="medkit" or g.id=="antidote" or g.id=="adrenaline" then return {.25,1,.48,1},3 end
    return {1,.5,.2,1},2
end
function M.tag(before,after,body)
    if not after or not body then return end
    for _,name in ipairs({"ground","cashDrops"}) do
        local prior={}
        for _,g in ipairs(before[name]) do prior[g.key]=g end
        for _,g in ipairs(after[name]) do
            local old=prior[g.key]
            if not old or old.ammo~=g.ammo or old.id~=g.id or old.x~=g.x or old.y~=g.y or old.z~=g.z or (g.count or 0)>(old.count or 0) then
                g.bodies=table.clone(g.bodies or {})
                if #g.bodies>=8 then table.remove(g.bodies,1) end
                table.insert(g.bodies,body)
            end
        end
    end
end
function M.markers(B,pack,x,y,z,call,lookup,showHunts)
    local c=M.display
    local rows={}
    local function add(g,h,cash)
        local d=(g.x-x)^2+(g.y-y)^2+(g.z-z)^2
        if d<=c.range^2 then table.insert(rows,{g=g,h=h,cash=cash,d=math.sqrt(d)}) end
    end
    for h,g in pairs(pack.weaponLoot) do if g.state=="g" and (not g.hunt or showHunts~=false) then add(g,h) end end
    for _,g in ipairs(pack.ground) do add(g) end
    for _,g in ipairs(pack.cashDrops) do add(g,nil,true) end
    table.sort(rows,function(a,b)return a.d<b.d end)
    local out={}
    local a,b=buffer.create(4),buffer.create(4)
    for i=1,math.min(c.limit,#rows) do
        local m=rows[i];local g=m.g
        local ok,v=call("GRAPHICS::GET_SCREEN_COORD_FROM_WORLD_COORD","v3,buf,buf->b",g.x,g.y,g.z+.08,a,b)
        if ok and v==true then
            m.x=buffer.readf32(a,0);m.y=buffer.readf32(b,0)
            if m.x>=0 and m.x<=1 and m.y>=0 and m.y<=1 then
                local e=m.h and lookup(g.base) or B.byId[g.id]
                m.art=m.h and {type="weapon",hash=g.base,kind=e and e.kind or "long"} or {type="supply",kind=g.ammo and "ammo" or m.cash and "cash" or e and e.kind or "misc",id=g.id,art=e and e.art}
                m.name=m.cash and "Cash" or g.ammo and "Ammo" or e and e.label or "Firearm"
                m.tier,m.color=B.rarity(pack,m.h or 0)
                if g.id=="rare_kit" then m.tier,m.color=B.armorRarity(150) end
                if e and e.researchColor then m.color,m.priority,m.tier=e.researchColor,3,e.researchTier else m.color,m.priority=tint(g,m.h,m.cash,m.color) end
                m.color=c.colors[m.tier] or m.color
                m.level=m.h and B.weaponLevel(pack,m.h).level
                m.count=g.count or g.amount;m.near=B.near(g,x,y,z)
                m.score=m.d+math.min(5,40*((m.x-.5)^2+(m.y-.5)^2))
                table.insert(out,m)
            end
        end
    end
    table.sort(out,function(a,b)return a.score<b.score end)
    return out
end
function M.draw(rows,rect,txt,w,h,bind,icon)
    local c=M.display;local shown={};local k=c.scale
    for _,m in ipairs(rows) do
        local x,y=m.x*w,m.y*h;local col=m.color
        local color={col[1],col[2],col[3],c.opacity*math.clamp((c.range-m.d)/8,.2,1)}
        if not m.glowing then
            for j=3,1,-1 do
                local radius=j*k*4
                rect(x-radius,y-radius,radius*2,radius*2,{col[1],col[2],col[3],color[4]*(j==1 and .7 or .15)},radius)
            end
        end
        if m.d<=c.named and #shown<c.expanded then
            local label=c.names and m.name or ""
            if m.d<=c.detail then
                if c.rarity and m.h then label=label.." / "..m.tier end
                if c.levels and m.level then label=label.." L"..m.level end
                if c.quantity and m.count then label=label.." x"..m.count end
                if c.distance then label=label.."  "..string.format("%.1fm",m.d) end
            end
            x=math.clamp(x,math.min(w/2,200*k),math.max(w/2,w-200*k));y=y-52*k
            for i=1,#shown do
                for _,p in ipairs(shown) do if math.abs(x-p.x)<350*k and math.abs(y-p.y)<38*k then y=p.y-40*k end end
            end
            if y>0 then
                table.insert(shown,{x=x,y=y})
                if icon and m.d<=c.detail and #shown==1 then icon(m.art,x-18*k,y-39*k,35*k,color) end
                txt(x,y,label,13*k,color,true,1)
                if m.near and #shown==1 then txt(x,y+16*k,bind.." / Nearby / Enter or A",11*k,{1,1,1,.9},true,1) end
            end
        end
    end
end
function M.new(host,B,cb)
    local r={known={},seen={},clock=0,interval=math.random(2,3),zeds=0}
    function r:trace(msg)
        if not cb.debug or not cb.debug() then return end
        if self.clock>=(self.logAt or 0) then self.logAt=self.clock+1;self.lines=0 end
        if self.lines<16 then self.lines=self.lines+1;cb.log("Loot: "..msg) end
    end
    r.tag=M.tag
    r.lit={}
    function r:glow(call,rows)
        local desired={}
        for _,m in ipairs(rows or {}) do
            for _,h in ipairs(m.g.bodies or {}) do
                local old=desired[h]
                if not old or old.priority<m.priority then desired[h]=m end
            end
        end
        local function highlight(h,on,t)
            return call("GRAPHICS::_SET_HIGHLIGHT_FOR_ENTITY","h,b,v3->",h,on,t[1],t[2],t[3])
        end
        local live={}
        for h,m in pairs(desired) do
            if host.native.handle_valid(h) then
                local ok,d=call("ENTITY::IS_ENTITY_DEAD","h->b",h)
                if ok and d==true then
                    local old=self.lit[h]
                    if old and old.g==m.g and old.untilTime>self.clock then live[h]=old
                    elseif highlight(h,true,m.color) then live[h]={g=m.g,untilTime=self.clock+1} end
                end
            end
        end
        for h in pairs(self.lit) do
            if not live[h] and host.native.handle_valid(h) then highlight(h,false,{0,0,0}) end
        end
        for _,m in ipairs(rows or {}) do
            m.glowing=false
            for _,h in ipairs(m.g.bodies or {}) do if live[h] then m.glowing=true;break end end
        end
        self.lit=live
    end
    r.draw=M.draw
    local function api()
        local a=host.weapon
        if not a or type(a.can_register)~="function" or type(a.register)~="function" then return nil end
        local ok,yes=pcall(a.can_register);if ok and yes==true then return a end
    end
    local function label(g,h)
        local e=cb.lookup(g.base)
        return (e and e.label or "Firearm").." [FK-"..string.format("%04X",h%65536).."]"
    end
    function r:markers(p,x,y,z,call,showHunts) return M.markers(B,p,x,y,z,call,cb.lookup,showHunts) end
    function r:isUnique(h)
        if self.known[h] then return true end
        return false
    end
    function r:bind(key)
        if self.key~=key then
            self.autoAt=nil;self.toast=nil;self.awaiting=nil;self.key=key;self.seen={};self.deferred={};self.zeds=0;self.interval=math.random(2,3);self.nextSync=0
            self.known={}
            if host.weapon and host.weapon.list_registered then
                local ok,list=pcall(host.weapon.list_registered)
                if ok and type(list)=="table" then for _,v in ipairs(list) do
                    if type(v.label)=="string" and v.label:match("%[FK%-%x%x%x%x%]$") and B.validHash(v.item_hash) then self.known[v.item_hash]=true end
                end end
            end
        end
    end
    function r:register(h,g)
        local a=api();local e=cb.lookup(g.base)
        if not a or not e then return false end
        local ok,yes,reg=pcall(a.register,{name=h,spec=h,template=g.base,label=label(g,h),icon=false,droppable=true})
        if not ok or yes~=true or type(reg)~="table" or reg.weapon_hash~=h or reg.item_hash~=h then return false end
        self.known[h]=true;cb.add(h,e,label(g,h))
        return true
    end
    function r:tick(dt)
        self.clock=self.clock+dt
        if self.clock<(self.nextSync or 0) then return end
        self.nextSync=self.clock+1
        local p=cb.get();if not p then return end
        if not p.pending and self.deferred and #self.deferred>0 then
            for i=1,math.min(6,#self.deferred) do
                local d=table.remove(self.deferred,1)
                if d.supply then d.supply(d.pos,d.roll,d.special,d.body) else self:process(d.pos,d.zombie,d.special,d.dropWeapons,d.chance,d.body) end
            end
            p=cb.get() or p
        end
        -- A record remains deduplicated until that exact managed handle disappears.
        for h in pairs(self.seen) do if not cb.exists(h) then self.seen[h]=nil end end
        local restored=0
        for h,g in pairs(p.weaponLoot or {}) do
            self.known[h]=true
            if g.state~="g" and g.state~="s" then
                if not cb.registered(h) then
                    if restored<2 then self:register(h,g);restored=restored+1 end
                else
                    local e=cb.lookup(g.base);if e then cb.add(h,e,label(g,h)) end
                end
                if g.state=="p" and cb.owned(h)==true and not p.pending then
                    local n=B.copy(p);n.weaponLoot[h].state="o";collected(B,n,h)
                    if cb.commit(n) then
                        self:trace("collected "..h)
                        if self.awaiting==h then self:paidPickup(n,h,true);self.awaiting=nil;self.autoAt=self.clock+.35 else cb.notice(label(g,h).." recovered") end
                        return
                    end
                end
            end
        end
    end
    function r:deferSupply(fn,pos,roll,special,body)
        self.deferred=self.deferred or {}
        if #self.deferred<256 then table.insert(self.deferred,{supply=fn,body=body,pos=pos,roll=roll,special=special}) end
    end
    function r:death(h,pos,zombie,special,dropWeapons,chance)
        if self.seen[h] then return end
        if not pos or not B.validPosition(pos.x,pos.y,pos.z) then self:trace("invalid death location");return end
        self.seen[h]=true
        local p=cb.get();if not p then return end
        if p.pending then
            self.deferred=self.deferred or {}
            if #self.deferred<256 then table.insert(self.deferred,{body=h,pos=pos,zombie=zombie,special=special,dropWeapons=dropWeapons,chance=chance}) end
            return
        end
        self:process(pos,zombie,special,dropWeapons,chance,h)
    end
    function r:process(pos,zombie,special,dropWeapons,chance,body)
        local p=cb.get();if not p or p.pending then return end
        if zombie then
            local ammo=cb.ammo()
            local qty=math.random(12,30)
            local n=ammo and B.dropAmmo(p,ammo,qty,pos.x,pos.y,pos.z,true) or B.groundLoot(p,"ammo_cache",1,pos.x,pos.y,pos.z)
            if n and chance>0 then n=Industry.drop(n,B,pos,math.floor(math.abs(pos.x*19+pos.y*31+pos.z*7)),special,false) end
            M.tag(p,n,body)
            local saved=n and cb.commit(n)
            self:trace("ammo="..tostring(ammo or "cache").." amount="..tostring(ammo and qty or 1).." registered="..tostring(saved==true))
            if saved then p=cb.get() or p end
            self.zeds=self.zeds+1
        end
        if not dropWeapons then return end
        if zombie then
            if self.zeds<self.interval then self:trace("weapon interval "..self.zeds.."/"..self.interval);return end
            self.zeds=0;self.interval=math.random(2,3)
        elseif math.random(1,100)>chance then return
        else
            local n=Industry.drop(p,B,pos,math.floor(math.abs(pos.x*19+pos.y*31+pos.z*7)),special,false)
            if n~=p then M.tag(p,n,body);if cb.commit(n) then p=cb.get() or p end end
        end
        -- FieldKit trade collection works even while native registration is unavailable.
        local list=cb.pool();if #list==0 then self:trace("no verified weapon templates");return end
        local owned,ground,total=0,0,0
        for _,g in pairs(p.weaponLoot or {}) do
            total+=1
            if not g.hunt then if g.state=="g" then ground+=1 else owned+=1 end end
        end
        if owned>=40 then self:trace("collection full");return end
        local e=list[math.random(1,#list)]
        local id
        for _=1,12 do
            local h=host.joaat("fieldkit_loot_"..tostring(self.key).."_"..math.random(1,2147483646))%4294967296
            if B.validHash(h) and not p.weaponRanks[h] and not self.known[h] and not cb.lookup(h) and not cb.registered(h) then id=h;break end
        end
        if not id then self:trace("unique identity allocation failed");return end
        local n=B.copy(p)
        if ground>=12 or owned+ground>=40 or total>=B.frLootMax-(self.huntReserve or 0) then
            local far,replace=-1,nil
            for key,g in pairs(n.weaponLoot) do if g.state=="g" and not g.manual and not g.protected and (not g.hunt or (ground<12 and owned+ground<40)) then local d=(g.x-pos.x)^2+(g.y-pos.y)^2+(g.z-pos.z)^2;if d>far then far,replace=d,key end end end
            if not replace then return end
            n.angelic[replace]=nil;n.demonic[replace]=nil;n.weaponLoot[replace]=nil;n.weaponRanks[replace]=nil;n.weaponLevels[replace]=nil
        end
        n.weaponLoot[id]={bodies={body},base=e.hash,state="g",x=pos.x,y=pos.y,z=pos.z}
        n.weaponRanks[id]=M.roll(math.random,special,self.artifactRare)
        local r=n.weaponRanks[id];local total=r[1]+r[3];local level=total>=32 and 250 or total>=16 and 200 or total>=8 and 150 or total>=4 and 100 or total>=2 and 50 or 0
        if level>0 then n.weaponLevels[id]={level=level,paid=level} end
        if cb.commit(n) then self.known[id]=true;for key in pairs(self.known) do if not n.weaponLoot[key] and not cb.registered(key) then self.known[key]=nil end end;self:trace("registered "..B.rarity(n,id).." "..label(n.weaponLoot[id],id)) else self:trace("weapon save failed") end
    end
    function r:expeditionRewards(p,a,count)
        local E=require("@/fieldkit_expedition")
        local total,ordinary=0,0
        for _,g in pairs(p.weaponLoot) do total=total+1;if not g.hunt then ordinary=ordinary+1 end end
        if p.pending or ordinary+count>40 or total+count>B.frLootMax-(self.huntReserve or 0) then return nil,"Trade storage full; sell weapons first" end
        local pool=cb.pool();if #pool==0 then return nil,"No verified weapon templates" end
        local n=B.copy(p)
        for i=1,count do
            local tier,seed=E.roll(a,i);local e=pool[seed%#pool+1];local id
            for j=1,32 do
                local h=host.joaat("fieldkit_expedition_"..tostring(self.key).."_"..a.seed.."_"..i.."_"..j)%4294967296
                if B.validHash(h) and h~=e.hash and not n.weaponRanks[h] and not n.weaponLoot[h] and not self.known[h] and not cb.lookup(h) and not cb.registered(h) then id=h;break end
            end
            if not id then return nil,"Unique weapon identity unavailable" end
            local sum=({0,2,4,8,16,32})[tier];local dmg=math.min(20,sum);local acc=sum-dmg
            n.weaponRanks[id]={dmg,0,acc,0,dmg,0,acc,0}
            local level=({0,50,100,150,200,250})[tier]
            if level>0 then n.weaponLevels[id]={level=level,paid=level} end
            n.weaponLoot[id]={base=e.hash,state="s",x=0,y=0,z=0}
        end
        Industry.expedition(n,B,a)
        return n
    end
    function r:huntRewards(p,pos,snapshot,body)
        if not p or p.pending or not B.validPosition(pos.x,pos.y,pos.z) then return nil,"pack unavailable" end
        local count=snapshot.frGuaranteed and snapshot.frQty or 0
        local extra=snapshot.extraDemon and 1 or 0
        local total=0;for _ in pairs(p.weaponLoot) do total+=1 end
        if total+count+extra>B.frLootMax then return nil,"collect or trade existing weapons to free reward space" end
        local pool=count+extra>0 and cb.pool() or {}
        if count+extra>0 and #pool==0 then return nil,"no verified weapon templates" end
        local n=B.copy(p)
        local out={}
        for i=1,count+extra do
            local id
            for _=1,32 do
                local h=host.joaat("fieldkit_hunt_"..tostring(self.key).."_"..n.frState.serial.."_"..i.."_"..math.random(1,2147483646))%4294967296
                if B.validHash(h) and not n.weaponRanks[h] and not self.known[h] and not cb.lookup(h) and not cb.registered(h) then id=h;break end
            end
            if not id then return nil,"unique identity unavailable" end
            local e=pool[math.random(1,#pool)]
            local tier=i>count and 7 or snapshot.frRarity
            local sum=({0,2,4,8,16,32,32,32})[tier]
            local dmg=math.min(20,sum);local acc=sum-dmg
            n.weaponRanks[id]={dmg,0,acc,0,dmg,0,acc,0}
            local level=({0,50,100,150,200,200,200,200})[tier]
            if level>0 then n.weaponLevels[id]={level=level,paid=level} end
            if tier==7 then n.demonic[id]=true elseif tier==8 then n.angelic[id]=true end
            n.weaponLoot[id]={base=e.hash,state="g",x=pos.x,y=pos.y,z=pos.z,bodies=body and {body} or {},hunt=true,protected=snapshot.frPreserve,counted=false}
            if B.rarity(n,id)=="LEGENDARY" then n.frStats.legendaryGenerated=math.min(1e9,n.frStats.legendaryGenerated+1) end
            table.insert(out,id)
        end
        if count>0 then local bonus=Industry.drop(n,B,pos,0,"boss",true);M.tag(n,bonus,body);n=bonus end
        return n,out
    end
    function r:craftPool()return cb.pool() end
    function r:craftLookup(h)return cb.lookup(h) end
    function r:craftVerify(recipe,h)
        for _,e in ipairs(cb.pool()) do if e.hash==h then return Industry.template(recipe,e) end end
        return false
    end
    function r:craftWeapon(p,base,tier)
        if not p or p.pending or type(tier)~="number" or tier<1 or tier>6 then return nil,"Invalid craft" end
        local found=false;for _,e in ipairs(cb.pool()) do if e.hash==base then found=true;break end end
        if not found then return nil,"Weapon template unavailable; completed output retained" end
        local total,ordinary=0,0
        for _,g in pairs(p.weaponLoot) do total+=1;if not g.hunt then ordinary+=1 end end
        if ordinary>=40 or total>=B.frLootMax-(self.huntReserve or 0) then return nil,"Trade storage full; completed weapon retained" end
        local n=B.copy(p);if not n.industry or n.industry.serial>=1000000000 then return nil,"Craft identity capacity reached" end
        n.industry.serial+=1
        local id
        for j=1,32 do
            local h=host.joaat("fieldkit_craft_"..tostring(self.key).."_"..n.industry.serial.."_"..j)%4294967296
            if B.validHash(h) and h~=base and not n.weaponRanks[h] and not n.weaponLoot[h] and not self.known[h] and not cb.lookup(h) and not cb.registered(h) then id=h;break end
        end
        if not id then return nil,"Unique weapon identity unavailable" end
        local sum=({0,2,4,8,16,32})[tier];local dmg=math.min(20,sum);local acc=sum-dmg
        n.weaponRanks[id]={dmg,0,acc,0,dmg,0,acc,0}
        local lev=({0,50,100,150,200,200})[tier]
        if lev>0 then n.weaponLevels[id]={level=lev,paid=lev} end
        n.weaponLoot[id]={base=base,state="s",x=0,y=0,z=0}
        return n,id
    end
    function r:rows(p,x,y,z)
        local rows={}
        for h,g in pairs(p.weaponLoot or {}) do
            local e=cb.lookup(g.base)
            if e and ((x==nil and g.state=="s" and not (p.stashGuns and p.stashGuns[h])) or (x~=nil and (g.state=="g" or g.state=="p") and B.near(g,x,y,z))) then
                table.insert(rows,{type="weaponloot",hash=h,kind=e.kind,label=label(g,h),art=cb.art(g.base),stashed=g.state=="s",pending=g.state=="p"})
            end
        end
        return rows
    end
    function r:stash(h,x,y,z,quiet)
        local p=cb.get();local g=p and p.weaponLoot[h]
        if not g or g.state~="g" or p.pending or not B.near(g,x,y,z) or cb.owned(h) then return end
        local n=B.copy(p);n.weaponLoot[h].state="s";collected(B,n,h)
        local ok=cb.commit(n);self:trace("trade pickup "..h.." saved="..tostring(ok))
        if not quiet then cb.notice(ok and "Collected / Pack or Shop > Sell or Extract" or "Save refused. Drop retained") end
        return ok
    end
    local tiers={STOCK=1,ENHANCED=2,SPECIAL=3,ELITE=4,ASCENDANT=5,LEGENDARY=6,ANGELIC=7,DEMONIC=7}
    function r:paidPickup(p,h,keep)
        local cfg=self.options;if not cfg then return end
        local g=p.weaponLoot[h];local tier,color=B.rarity(p,h)
        if cfg.gunSound and host.native and self.clock>=(self.chime or 0) then
            self.chime=self.clock+1
            pcall(host.native.call,"VISE::_PHONE_PLAY_SOUND","u32->b",0x175D347A)
        end
        if not cfg.gunNotice then return end
        local batch=self.toast
        local count=batch and batch.untilAt>self.clock and batch.keep==keep and batch.count+1 or 1
        local value=(count>1 and batch.value or 0)+B.market.sale*B.exchange(p,h)
        self.toast={untilAt=self.clock+2,count=count,keep=keep,value=value,art=cb.art(g.base),color=color,
            text=(count>1 and "Weapons" or label(g,h)).."  /  "..tier.."  +"..count..(keep and " KEPT" or " TRADE  $"..value)}
    end
    function r:receipt(cfg,rect,txt,icon,palette)
        local t=self.toast
        if not t then return end
        if self.clock>=t.untilAt or not cfg.gunNotice then self.toast=nil;return end
        rect(936,692,604,66,palette.panel,4)
        rect(936,692,4,66,t.color,2)
        icon({art=t.art,kind="long"},949,695,58,t.color)
        txt(1020,716,t.text,13,t.color,true)
    end
    function r:auto(cfg,x,y,z)
        if not x or cfg.autoGuns==0 or self.clock<(self.autoAt or 0) then return end
        self.autoAt=self.clock+.35
        local p=cb.get();if not p or p.pending then return end
        local bases={}
        for h,g in pairs(p.weaponLoot) do
            if g.state=="p" then return end
            if g.state~="g" then bases[g.base]=true end
        end
        local best,dist
        for h,g in pairs(p.weaponLoot) do
            if g.state=="g" and not g.manual and B.near(g,x,y,z) and cb.lookup(g.base) then
                local d=(g.x-x)^2+(g.y-y)^2+(g.z-z)^2
                local tier=tiers[B.rarity(p,h):match("^%u+")] or 1
                if d<=cfg.gunReach^2 and (not best or d<dist) and tier>=cfg.gunTier and (tier~=6 or cfg.gunLegend)
                    and (cfg.gunDuplicates or (not bases[g.base] and not cb.owned(g.base))) and not cb.owned(h) then
                    best,dist=h,d
                end
            end
        end
        if not best then return end
        self.options=cfg
        if cfg.autoGuns==2 then
            self.autoAt=self.clock+(cfg.gunRetry or 8);self.awaiting=best
            self:pickup(best,x,y,z)
            local after=cb.get();local g=after and after.weaponLoot[best]
            if not g or g.state~="p" then self.awaiting=nil end
            return
        end
        if self:stash(best,x,y,z,true) then self:paidPickup(p,best,false) end
    end
    function r:drop(h,x,y,z)
        local p=cb.get();local g=p and p.weaponLoot[h]
        if not g or g.state~="s" or (p.stashGuns and p.stashGuns[h]) or p.pending or cb.owned(h) or not B.validPosition(x,y,z) then return false end
        local n=B.copy(p);local v=n.weaponLoot[h]
        v.state="g";v.manual=true;v.x=x;v.y=y;v.z=z;v.bodies={}
        return cb.commit(n)
    end
    function r:pickup(h,x,y,z)
        local p=cb.get();local g=p and p.weaponLoot[h]
        if g and g.state=="p" then cb.notice("Pickup pending native confirmation; no duplicate request");return end
        if not g or p.pending or (p.stashGuns and p.stashGuns[h]) or (g.state~="s" and (g.state~="g" or not B.near(g,x,y,z))) then return end
        local owned=0;for _,v in pairs(p.weaponLoot) do if v.state=="o" or v.state=="p" then owned=owned+1 end end
        if owned>=28 then cb.notice("Unique weapon collection limit reached");return end
        if not self:register(h,g) then self:trace("registration refused "..h);cb.notice("Native weapon registration unavailable; drop retained");return end
        if cb.owned(h)==true then
            local n=B.copy(p);n.weaponLoot[h].state="o";collected(B,n,h);cb.commit(n);return
        end
        local n=B.copy(p);n.weaponLoot[h].state="p"
        if not cb.commit(n) then cb.notice("Weapon save refused; drop retained");return end
        local ok,result=cb.give(h)
        if ok and result==0 then
            local after=cb.get()
            if after and cb.owned(h)~=true then local q=B.copy(after);q.weaponLoot[h].state=g.state;cb.commit(q) end
            self:trace("grant refused "..h);cb.notice("Game refused weapon; drop retained")
        else cb.notice("Weapon pickup submitted; awaiting native ownership") end
    end
function r:classifyEnemy(X,h,player,call)
if h==player or X.party:isMember(h) then return nil end
local r=X.outbreak.records[h]
if r and r.role=="zombie" then return {zombie=true,special=r.special} end
local a,human=call("PED::IS_PED_HUMAN","h->b",h)
local b,isPlayer=call("PED::IS_PED_A_PLAYER","h->b",h)
if not a or human~=true or not b or isPlayer~=false then return nil end
local c,inCombat=call("PED::IS_PED_IN_COMBAT","h,h->b",h,player)
if c and inCombat==true then return {zombie=false} end
local d,rel=call("PED::GET_RELATIONSHIP_BETWEEN_PEDS","h,h->i32",h,player)
if d and (rel==4 or rel==5) then return {zombie=false} end
end
function r:visualTick(X,cfg,dt,player,pack,blocked,call)
X.lootMarkers={}
if not cfg.lootMarkers or not cfg.backpack or not pack or not X.xpHud or blocked then X.weaponLoot:glow(call,nil);X.lastLootMarkers=nil;return end
X.lootMarkerTime=(X.lootMarkerTime or 0)+dt
if X.lootMarkerTime<0.15 then X.lootMarkers=X.lastLootMarkers or {};return end
X.lootMarkerTime=0
local ok,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",player,true)
if ok and B.validPosition(x,y,z) then X.lootMarkers=X.weaponLoot:markers(pack,x,y,z,call,cfg.frLootHUD) end
X.weaponLoot:glow(call,X.lootMarkers)
X.lastLootMarkers=X.lootMarkers
end
    return r
end
return M

local Frontier=require("@/fieldkit_frontier")
-- One bounded hunt coordinator, using the existing Outbreak spawn/AI and loot ledger.
local F=require("@/fieldkit_fracture_config")
local Map=require("@/fieldkit_fracture_map")
local M={}
local names={"The Hollow","Gravewalker","The Revenant","Black Veil","Rotwarden","The Harrow","Dreadmaw","The Forsaken"}
local function inc(s,k,n) s[k]=math.min(1e9,(s[k] or 0)+(n or 1)) end
function M.new(host,B,call,cb)
    local r={clock=0,status="Enable Outbreak and explore outdoors",actors={},suppressed={},cooldown=0,manual=false}
    r.map=Map.new(host,call)
    local markers={}
    local function removeMarker(h)
        local mark=markers[h]
        if mark and mark:clear() then markers[h]=nil end
    end
    local function prune(active)
        for h in pairs(markers) do
            local a=r.actors[h]
            if not active or not a or a.dead or a.missingAt then removeMarker(h) end
        end
    end
    local function valid(h) return type(h)=="string" and #h==16 and host.native.handle_valid(h) end
    local function pos(h)
        if not valid(h) then return nil end
        local ok,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
        local p={x=x,y=y,z=z};if ok and F.position(p) then return p end
    end
    local function health(h)
        if not valid(h) then return nil end
        local ok,hp=call("ENTITY::GET_ENTITY_HEALTH","h->i32",h)
        local yes,m=call("ENTITY::GET_ENTITY_MAX_HEALTH","h,b->i32",h,false)
        if ok and yes and type(hp)=="number" and type(m)=="number" and hp>=0 and hp<=m and m<=100000 then return hp,m end
    end
    local function setHP(h,amount)
        return call("ENTITY::SET_ENTITY_HEALTH","h,i32,u64,u64,b,b->",h,math.round(amount),"0x0000000000000000","0x0000000000000000",false,false)
    end
    function r:trace(c,msg)
        if not c.frDebug then return end
        if self.clock>=(self.logAt or 0) then self.logAt=self.clock+1;self.logCount=0 end
        if self.logCount<12 then self.logCount=self.logCount+1;cb.log("Fractured: "..msg) end
    end
    function r:outdoor(h)
        local a,id=call("INTERIOR::GET_INTERIOR_FROM_ENTITY","h->i32",h)
        if not a or type(id)~="number" then return false end
        local b,inRoom=call("INTERIOR::IS_VALID_INTERIOR","i32->b",id)
        return b and inRoom==false
    end
    function r:mark(c,player,kind)
        local p=pos(player)
        if not p or not self:outdoor(player) then return "Stand outdoors at a valid site" end
        for _,site in ipairs(c.frSites) do if F.distance(site,p)<20 then return "Site already marked nearby" end end
        if #c.frSites>=64 or c.frSiteSerial>=1e9 then return "Location list full; remove an old site" end
        c.frSiteSerial+=1;p.id=c.frSiteSerial;p.kind=kind;table.insert(c.frSites,p)
        return kind.." #"..p.id.." registered"
    end
    function r:remove(c,player)
        local p=pos(player);if not p then return "No player location" end
        local nearest,d=nil,30
        for i,s in ipairs(c.frSites) do local q=F.distance(p,s);if q<d then nearest,d=i,q end end
        if not nearest then return "No marked site within 30 m" end
        if self.mission and self.mission.site.id==c.frSites[nearest].id then return "Active site is protected" end
        table.remove(c.frSites,nearest);return "Location removed"
    end
    function r:choose(c,p,pp)
        local available,spaced={},{}
        local prev
        for _,s in ipairs(c.frSites) do if s.id==(p.frState or {}).lastSite then prev=s end end
        for _,s in ipairs(c.frSites) do
            if ((s.kind=="Target" and c.frTargets) or (s.kind=="Illegal Operation" and c.frOperations))
                and (not (p.frUsed or {})[s.id] or (c.frRepeat and c.frReuse)) then
                table.insert(available,s)
                if not prev or F.distance(prev,s)>=c.frSeparation then table.insert(spaced,s) end
            end
        end
        local list=#spaced>0 and spaced or available
        if #list==0 then return nil end
        if c.frRandom then return list[math.random(1,#list)] end
        table.sort(list,function(a,b)return F.distance(a,pp)<F.distance(b,pp) end)
        return list[1]
    end
    function r:clear()
        prune(false)
        self.map:clear()
        if cb.clear then cb.clear() end
        self.mission=nil;self.actors={};self.request=nil;self.hud=nil;self.previousHP=nil;self.manual=false
    end
    function r:reset() self.banner=nil;self:clear();self.key=nil;self.suppressed={} end
    function r:finishFailure(c,reason,death)
        local p=cb.get()
        if not p or p.pending or not p.frState or p.frState.active==0 then self:clear();self.status=reason;return end
        local n=B.copy(p);n.frState.active=0;n.frState.cooldown=math.round(c.frCooldown*60)
        inc(n.frStats,"failed");if self.mission then inc(n.frStats,"bosses",self.mission.killed) end;if death then inc(n.frStats,"deaths") end
        if not cb.commit(n) then self.status="Failure receipt waiting for save";return end
        self.cooldown=n.frState.cooldown;self:trace(c,"failure "..reason);self:clear();self.status=reason
        if c.frNotices then cb.notice("Fracture Hunt: "..reason) end
    end
    function r:spawned(h,request)
        local m=self.mission
        if not m or request.id~=m.id then return false end
        self.actors[h]={role=request.role,request=request,seen=self.clock,ready=false}
        if request.role=="boss" and not m.s.frOrdinary then self.suppressed[h]=true end
        self.request=nil
        if request.role=="boss" then m.spawned+=1 else m.supportSpawned+=1 end
        self:trace(self.config,"id="..m.id.." actor="..(h:gsub(".",function(x)return string.format("%02X",string.byte(x))end)).." role="..request.role)
        return true
    end
    function r:dead(h,loc,ready)
        local a=self.actors[h];local m=self.mission
        if a and ready then a.ready=true end
        if not m or not a or a.dead or not a.ready or not F.position(loc) then return false end
        a.dead=true
        removeMarker(h)
        if a.role=="boss" then m.killed+=1;m.lastPos=table.clone(loc);m.body=h end
        self:trace(self.config,"id="..m.id.." death="..a.role.." boss count="..m.killed)
        return true
    end
    function r:suppress(h)
        return self.suppressed[h]==true
    end
    function r:requestSpawn(m,role)
        local s=m.s
        self.request={id=m.id,role=role,health=s.baseHealth*(role=="boss" and s.frHealth or s.frSupportHealth),speed=s.baseRate*(role=="boss" and s.frSpeed or 1),damage=role=="boss" and s.frDamage or s.frSupportDamage,minimum=s.frSpawn,site=m.site,radius=s.frActivation+85}
        return self.request
    end
    function r:complete(c,m)
        local p=cb.get()
        if not p or p.pending or not p.frState or p.frState.active~=m.id then self.status="Reward save unavailable";return false end
        local n,ids=cb.rewards(p,m.lastPos,m.s,m.body)
        if not n then self.status="Rewards pending: "..tostring(ids);self:trace(c,self.status);return false end
        local s=m.s;local t=n.frStats;local state=n.frState
        inc(t,"completed");inc(t,"bosses",m.killed);inc(state,"progression")
        local duration=math.max(1,math.round(self.clock-m.started))
        t.fastest=t.fastest==0 and duration or math.min(t.fastest,duration);t.longest=math.max(t.longest,duration);inc(t,"total",duration)
        t.highestPreset=math.max(t.highestPreset,s.difficulty);t.highestHealth=math.max(t.highestHealth,math.round(s.frHealth*100))
        local bonus=s.frBonusBless and math.min(s.frBlessQty,1e9-n.blessings) or 0
        n.blessings+=bonus;inc(t,"blessings",bonus)
        if s.frBonusXP and s.xpEnabled then
            state.xpId=host.joaat("fieldkit.fracture:"..tostring(self.key)..":"..m.id)%4294967296
            if state.xpId==0 then state.xpId=1 end
            state.xpAmount=math.round((cb.questXP or 750)*s.frXP)
        end
        n.frUsed[m.site.id]=true
        -- Drop old site history only if the site has been explicitly removed.
        local keep={};for _,v in ipairs(c.frSites) do keep[v.id]=true end
        for id in pairs(n.frUsed) do if not keep[id] then n.frUsed[id]=nil end end
        state.active=0;state.lastSite=m.site.id;state.cooldown=math.round(s.frCooldown*60)
        if not cb.commit(n) then self.status="Rewards pending: save refused";return false end
        self.cooldown=state.cooldown;self:trace(c,"id="..m.id.." complete loot="..table.concat(ids,",").." cooldown="..self.cooldown)
        self:clear();self.status="Hunt completed"
        if c.frBanner and c.frNotices then
            local label=string.format("%02d:%02d   /   %d weapons   /   +%d Blessings   /   ",math.floor(duration/60),duration%60,#ids,bonus)
            self.banner={at=self.clock,life=8,s=s,title="HUNT CLEARED  /  "..m.name,base=label,receipt=state.xpId,details=label..(state.xpId>0 and "XP pending" or "+0 bonus XP")}
        end
        if c.frNotices then cb.notice("Fracture cleared / "..#ids.." weapon rewards") end
        return true
    end
    function r:xpReceipt()
        local p=cb.get();local state=p and p.frState
        if not state or state.xpId==0 or p.pending or not cb.xpAward then return end
        local ok,gain=cb.xpAward(state.xpId,state.xpAmount)
        if not ok then return end
        local n=B.copy(p);inc(n.frStats,"xp",gain);n.frState.xpId=0;n.frState.xpAmount=0
        if cb.commit(n) and self.banner and self.banner.receipt==state.xpId then
            self.banner.details=self.banner.base.."+"..gain.." bonus XP"
            self.banner.at=self.clock
        end
    end
    function r:resetStats()
        local p=cb.get();if not p or p.pending then return false end
        local n=B.copy(p);n.frStats=F.ledger(F.statKeys)
        return cb.commit(n)
    end
    function r:tick(dt,player,c,key,allowed,gameplay,dead,outbreak)
        self.clock+=dt;self.config=c
        prune(c.frBossBlip and c.frEnabled and c.outbreak and c.enabled and self.mission)
        self.map:tick(self.clock,c.frMap and c.frEnabled and c.outbreak and c.enabled,self.mission and self.mission.site)
        local p=cb.get()
        if not p then self.banner=nil;self:clear();self.key=nil;return end
        if self.key~=key then
            self.banner=nil;self:clear();self.key=key;self.suppressed={};self.cooldown=(p.frState or {}).cooldown or 0
            if p.frState and p.frState.active>0 then self:finishFailure(c,"Previous hunt interrupted by reload",false);return end
        end
        if p.frState and p.frState.xpId>0 and self.clock>=(self.xpRetry or 0) then self.xpRetry=self.clock+1;self:xpReceipt();p=cb.get() or p end
        if not c.frEnabled or not c.outbreak or not c.enabled then
            if self.mission then self:finishFailure(c,"Hunts disabled",false) end
            self.status="Enable Outbreak and Fracture Hunts";return
        end
        if self.mission and not allowed then
            if self.mission.killed>=self.mission.s.frBosses then self:complete(c,self.mission);return end
            self:finishFailure(c,dead and "Player died" or "Left free roam",dead==true);return
        end
        if not allowed or not gameplay then return end
        if self.clock<(self.nextPoll or 0) then return end
        local elapsed=math.min(2,self.clock-(self.lastPoll or self.clock))
        self.lastPoll=self.clock;self.nextPoll=self.clock+c.frPoll
        if self.clock>=(self.suppressAt or 0) then self.suppressAt=self.clock+2;for h in pairs(self.suppressed) do if not valid(h) then self.suppressed[h]=nil end end end
        local pp=pos(player);if not pp then return end
        if self.cooldown>0 then
            self.cooldown=math.max(0,self.cooldown-elapsed)
            self.status="Cooldown "..math.ceil(self.cooldown).." s"
            if self.cooldown==0 and p.frState and p.frState.cooldown>0 and not p.pending then
                local n=B.copy(p);n.frState.cooldown=0;if not cb.commit(n) then self.cooldown=1 end
                if c.frCooldownHUD then cb.notice("Fracture cooldown finished") end
            end
            return
        end
        if not self.mission then
            if p.frState and p.frState.active>0 then self:finishFailure(c,"Interrupted hunt",false);return end
            if p.frState and p.frState.xpId>0 then self.status="Waiting for XP receipt";return end
            if not self.manual and (not c.frAuto or ((p.frState or {}).serial or 0)>0 and not c.frNext) then self.status="Manual activation available";return end
            if not c.backpack or not c.weapons or p.pending then self.status="Backpack and weapons required";return end
            local site=self:choose(c,p,pp)
            local seq=(p.frState or {}).serial or 0
            if c.frExplore and (not site or (seq%2==1 and c.frRandom)) and self:outdoor(player) and outbreak.active then
                if self.clock>=(self.searchAt or 0) then
                    self.searchAt=self.clock+1
                    self.seed=(self.seed or seq*11)+4
                    site=Frontier.find(call,pp,c,self.seed,cb.blocked) or site
                end
            end
            if not site then self.status="Searching for an outdoor hunt site";return end
            local serial=(p.frState or {}).serial or 0
            if serial>=1e9 then self.status="Encounter ID limit";return end
            local s=F.snapshot(c,(p.frState or {}).progression or 0)
            if c.outbreakScaling then s.baseHealth*=1+math.min(1.5,math.max(0,(outbreak.level or 1)-1)*.0015) end
            local reserve=(s.frGuaranteed and s.frQty or 0)+(s.extraDemon and 1 or 0)
            local total=0;for _ in pairs(p.weaponLoot) do total+=1 end
            if total+reserve>B.frLootMax then self.status="Reward storage full: collect and trade existing weapons";return end
            local n=B.copy(p);n.frState.serial=serial+1;n.frState.active=serial+1
            if not cb.commit(n) then self.status="Cannot save encounter";return end
            self.mission={id=serial+1,site=table.clone(site),s=s,name=c.frNames and names[math.random(1,#names)] or "Fracture Boss",spawned=0,killed=0,supportSpawned=0,started=self.clock,activated=false,reserve=reserve}
            self.manual=false
            self:trace(c,"id="..self.mission.id.." site="..site.kind.."#"..site.id.." difficulty="..s.difficultyName.." hp="..s.frHealth.." damage="..s.frDamage.." speed="..s.frSpeed.." rewards="..s.frQty.." rarity="..F.tiers[s.frRarity].." mutations="..table.concat(s.mutations,","))
        end
        local m=self.mission;local s=m.s
        self.map:tick(self.clock,c.frMap,m.site)
        local d=F.distance(pp,m.site)
        local dx,dy=m.site.x-pp.x,m.site.y-pp.y
        local direction=math.abs(dx)>math.abs(dy) and (dx>0 and "E" or "W") or (dy>0 and "N" or "S")
        self.status=m.name.." / "..m.site.kind.." #"..m.site.id.." / "..math.floor(d).." m "..direction
        self.hud={name=m.name,distance=d,site=m.site,mutations=table.concat(s.mutations," / "),objective=self.status}
        if m.killed>=s.frBosses then self:complete(c,m);return end
        if not m.activated then
            if c.frBanner and d<=s.frActivation+30 then
                local preview=c.frPreview and ((s.frGuaranteed and tostring(s.frQty).." "..F.tiers[s.frRarity] or "No guaranteed drops").."   /   "..(s.frBonusXP and s.xpEnabled and math.round((cb.questXP or 750)*s.frXP) or 0).." bonus XP") or "Approach the site"
                if not m.approach and d>s.frActivation then
                    m.approach=true
                    self.banner={at=self.clock,life=5,s=s,title="APPROACHING  /  "..m.name,details=preview.."   /   "..math.floor(d).." m"}
                end
                m.preview=preview
            end
            if d>s.frActivation or not self:outdoor(player) or not outbreak.active then return end
            if c.frBanner then self.banner={at=self.clock,life=5,s=s,title="HUNT STARTED  /  "..m.name,details=(m.preview or s.difficultyName).."   /   00:00"} end
            m.activated=true;m.started=self.clock;m.nextWave=self.clock+s.frSupportInterval
        end
        if d>math.max(s.frCleanup,s.frActivation+5) then self:finishFailure(c,"Encounter area abandoned",false);return end
        local liveSupport,liveHP,liveMax=0,0,0
        for h,a in pairs(self.actors) do
            if not a.dead then
                if not valid(h) then
                    if a.role=="boss" then self:finishFailure(c,"Boss entity no longer streamed",false);return else a.dead=true end
                else
                    local rec=outbreak.records[h]
                    local ok,isDead=call("ENTITY::IS_ENTITY_DEAD","h->b",h)
                    if rec and rec.hunt and rec.hunt.id==m.id and rec.healthTried then
                        if rec.huntHealthOK then a.ready=true else self:finishFailure(c,"Boss/support HP readback refused",false);return end
                    end
                    if ok and isDead then
                        if a.ready then self:dead(h,pos(h) or (rec and rec.pos) or m.site)
                        elseif self.clock-a.seen>5 then self:finishFailure(c,"Actor died before health confirmation",false);return end
                    else
                        if a.ready and (not rec or not rec.hunt or rec.hunt.id~=m.id) then
                            a.missingAt=a.missingAt or self.clock
                            removeMarker(h)
                            if self.clock-a.missingAt>5 then self:finishFailure(c,"Managed actor lost from Outbreak",false);return end
                        else a.missingAt=nil end
                        if not a.ready and self.clock-a.seen>25 then self:finishFailure(c,"Actor enrollment timed out",false);return end
                        if a.role=="support" then liveSupport+=1 end
                        local hp,max=health(h)
                        if a.ready and hp and hp>0 then
                            if a.role=="boss" then
                                if c.frBossBlip and not a.missingAt and ok and isDead==false then
                                    if not markers[h] then
                                        markers[h]=Map.new(host,call)
                                        markers[h].target={id=h,entity=h}
                                    end
                                    local mark=markers[h]
                                    mark:tick(self.clock,true,mark.target)
                                    if c.frDebug and mark.lastStatus~=mark.status then
                                        self:trace(c,"id="..m.id.." native boss marker: "..mark.status)
                                        mark.lastStatus=mark.status
                                    end
                                end
                                local newHP=hp
                                if a.prevHP and hp<a.prevHP then
                                    a.damageAt=self.clock
                                    if s.frResist then newHP=math.min(max,hp+math.floor((a.prevHP-hp)*math.min(s.frResistPct,s.frResistCap)/100)) end
                                end
                                if s.frRegen and self.clock-(a.damageAt or a.seen)>=s.frRegenDelay then
                                    a.regenCarry=(a.regenCarry or 0)+elapsed*s.frRegenRate;local add=math.floor(a.regenCarry);a.regenCarry-=add
                                    newHP=math.max(newHP,math.min(math.floor(max*s.frRegenCap/100),newHP+add))
                                end
                                if newHP~=hp and setHP(h,newHP) then local actual=health(h);if actual then hp=actual end end
                                if s.frEnrage and hp/max<=s.frRageAt/100 and not a.enraged then
                                    a.enraged=true;if rec then rec.huntEnraged=true end;self:trace(c,"boss enraged")
                                end
                                if rec then rec.huntRate=math.min(8,a.request.speed*(a.enraged and s.frRageSpeed or 1)) end
                                liveHP+=hp;liveMax+=max
                                self.hud.boss=pos(h);self.hud.enraged=a.enraged or self.hud.enraged
                            end
                            a.prevHP=hp
                        end
                    end
                end
            end
        end
        if m.killed>=s.frBosses then self:complete(c,m);return end
        self.hud.hp=liveHP;self.hud.max=liveMax;self.hud.reward=s.frGuaranteed and s.frQty or 0;self.hud.rarity=F.tiers[s.frRarity]
        local hp=health(player)
        if hp and hp>0 and self.previousHP and hp<self.previousHP then
            local ok,source=call("ENTITY::GET_LAST_ENTITY_TO_DAMAGE_ENTITY","h->h",player)
            local actor=ok and self.actors[source]
            if actor and actor.ready then
                local mult=math.min(10,actor.request.damage*(actor.enraged and s.frRageDamage or 1))
                local extra=math.floor((self.previousHP-hp)*(mult-1))
                if extra>0 then setHP(player,math.max(0,hp-extra));hp=health(player) or hp end
            end
        end
        self.previousHP=hp
        if not self.request then
            if m.spawned<s.frBosses then self:requestSpawn(m,"boss");m.requestAt=self.clock
            elseif s.frHorde and liveSupport<s.frSupportMax then
                if self.clock>=m.nextWave then m.wave=math.min(s.frSupportCount,s.frSupportMax-liveSupport);m.nextWave=self.clock+s.frSupportInterval end
                if (m.wave or 0)>0 then m.wave-=1;self:requestSpawn(m,"support");m.requestAt=self.clock end
            end
        elseif self.clock-(m.requestAt or self.clock)>90 then
            if self.request.role=="boss" then self:finishFailure(c,"Spawn timed out; clear area or lower zombie population",false);return end
            self.request=nil;m.wave=0
        end
    end
    return r
end
return M

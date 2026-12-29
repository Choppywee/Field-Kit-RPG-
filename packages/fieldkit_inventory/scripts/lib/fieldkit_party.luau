-- Original bounded-work companion manager. No native group-size cap; no raw
-- patches, no mission actor grabbing, no arbitrary weapon grants.
local Track=require("@/fieldkit_tracked_spawn")
local Loyalty=require("@/fieldkit_party_loyalty")
local P={}
local ZERO="0x0000000000000000"
local function finite(n)return type(n)=="number" and n==n and math.abs(n)<1000000 end
local function dist(a,b)return (a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2 end
function P.new(host,call,notify,log,Store,callbacks,Catalog,Spawn)
    local self={store=Store.new(host),clock=0,actors={},byHandle={},order={},peds={},vehicles={},scanAt=-99,vehicleAt=-99,
        retry={},nextScan=0,nextVehicle=0,nextDeploy=0,nextAct=0,actIndex=1,deployIndex=1,serial=0,candidates={},partyTargets={},invincible=true}
    local tracker=Track.new(host,call)
    local loyalty=Loyalty.new(host,call,log)
    local function valid(h)return type(h)=="string" and #h==16 and h~=string.rep(string.char(0),16) and host.native.handle_valid(h) end
    local function flag(n,expected,s,...)local a,b=call(n,s,...);return a and b==expected end
    local function pos(h)
        if not valid(h) then return nil end
        local a,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
        if a and finite(x) and finite(y) and finite(z) then return {x=x,y=y,z=z} end
    end
    local function model(h)local a,v=call("ENTITY::GET_ENTITY_MODEL","h->u64",h);return a and Store.hash(v) or nil end
    local function hp(h)
        local a,v=call("ENTITY::GET_ENTITY_HEALTH","h->i32",h);local b,m=call("ENTITY::GET_ENTITY_MAX_HEALTH","h,b->i32",h,false)
        if a and b and finite(v) and finite(m) and m>0 then return v,m end
    end
    local function setHP(h,n)return call("ENTITY::SET_ENTITY_HEALTH","h,i32,u64,u64,b,b->",h,n,ZERO,ZERO,false,false) end
    local function outdoor(h)
        local a,id=call("INTERIOR::GET_INTERIOR_FROM_ENTITY","h->i32",h)
        return a and type(id)=="number" and flag("INTERIOR::IS_VALID_INTERIOR",false,"i32->b",id)
    end
    local function baseEligible(h,player,spawned)
        return h~=player and valid(h) and flag("ENTITY::IS_ENTITY_A_PED",true,"h->b",h)
            and flag("PED::IS_PED_HUMAN",true,"h->b",h) and flag("PED::IS_PED_A_PLAYER",false,"h->b",h)
            and flag("ENTITY::IS_ENTITY_DEAD",false,"h->b",h) and (spawned or flag("ENTITY::IS_ENTITY_A_MISSION_ENTITY",false,"h->b",h))
            and flag("PED::IS_PED_IN_GROUP",false,"h,b->b",h,false) and flag("PED::IS_PED_IN_ANY_VEHICLE",false,"h,b,b,b->b",h,false,false,false)
            and (spawned or flag("PED::_IS_PED_A_COP",false,"h->b",h))
    end
    local function releaseClaim(h,m)
        if valid(h) and model(h)==m and flag("ENTITY::IS_ENTITY_A_MISSION_ENTITY",true,"h->b",h) then
            local b=buffer.create(16);buffer.writestring(b,0,h)
            call("ENTITY::SET_PED_AS_NO_LONGER_NEEDED","buf->",b)
        end
    end
    function self:isMember(h)
        if self.byHandle[h]~=nil or (self.pending and self.pending.h==h) or (self.job and self.job.h==h) then return true end
        -- Reserve the exact new actor as soon as it arrives in a scan, before
        -- Outbreak or the trade scanner can turn it into an infected NPC.
        local j=self.job
        if j and (j.stage=="arrive" or j.stage=="claim") and not j.before[h] and model(h)==j.model then
            local q=pos(h);if q and dist(q,j.point)<=6^2 then return true end
        end
        return false
    end
    function self:receive(player,list)
        if player==self.player then self.peds=list;self.scanAt=self.clock end
    end
    function self:receiveVehicles(player,list)
        if player==self.player then self.vehicles=list;self.vehicleAt=self.clock end
    end
    -- Exact roster actor only. Preserve and verify the original native flag.
    local function protection(a,enabled)
        if not valid(a.h) or model(a.h)~=a.model or not flag("ENTITY::IS_ENTITY_A_MISSION_ENTITY",true,"h->b",a.h) then return false end
        local ok,v=call("ENTITY::GET_ENTITY_CAN_BE_DAMAGED","h->b",a.h)
        if not ok or type(v)~="boolean" then return false end
        if enabled and a.damageOriginal==nil and v then a.damageOriginal=true end
        local target=enabled and false or a.damageOriginal
        -- Lua's and/or idiom cannot represent false as the selected value.
        if enabled then target=false end
        if target==nil then a.protected=false;return true end
        if v~=target then
            if not call("ENTITY::SET_ENTITY_CAN_BE_DAMAGED","h,b->",a.h,target) then return false end
            if not flag("ENTITY::GET_ENTITY_CAN_BE_DAMAGED",target,"h->b",a.h) then return false end
        end
        a.protected=enabled
        if not enabled then a.damageOriginal=nil end
        return true
    end
    function self:setInvincible(v)
        self.invincible=v==true
        for _,a in pairs(self.actors) do protection(a,self.invincible) end
    end
    local function erase(id)
        local a=self.actors[id];if not a then return end
        self.byHandle[a.h]=nil;self.actors[id]=nil
        for i,v in ipairs(self.order) do if v==id then table.remove(self.order,i);break end end
    end
    local function releaseActor(id)
        local a=self.actors[id];if not a then return end
        if valid(a.h) and model(a.h)==a.model and flag("ENTITY::IS_ENTITY_A_MISSION_ENTITY",true,"h->b",a.h) then
            protection(a,false)
            if flag("ENTITY::IS_ENTITY_DEAD",false,"h->b",a.h) then
                if a.task then call("TASK::CLEAR_PED_TASKS","h,b->",a.h,false) end
                if a.rate then call("PED::_CLEAR_PED_MOVE_RATE_OVERRIDE","h->",a.h) end
                if a.healthSet then
                    local current,max=hp(a.h)
                    if current and current>0 and max==a.healthSet then
                        call("ENTITY::SET_ENTITY_MAX_HEALTH","h,i32->",a.h,a.baseHealth)
                        setHP(a.h,math.max(1,math.floor(current*a.baseHealth/max+.5)))
                    end
                end
                if a.accuracySet then
                    local yes,n=call("PED::GET_PED_ACCURACY","h->i32",a.h)
                    if yes and n==a.accuracySet then call("PED::SET_PED_ACCURACY","h,i32->",a.h,a.baseAccuracy) end
                end
            end
            loyalty:restore(a)
            releaseClaim(a.h,a.model)
        end
        erase(id)
    end
    local function cancelJob()
        if self.job then
            tracker:release(self.job)
            if self.job.purchase then self.buy=nil end
            if self.job.h and not self.byHandle[self.job.h] then
                if self.job.loyalty and valid(self.job.h) and model(self.job.h)==self.job.model and flag("ENTITY::IS_ENTITY_A_MISSION_ENTITY",true,"h->b",self.job.h) then loyalty:restore(self.job.loyalty) end
                releaseClaim(self.job.h,self.job.model)
            end
            call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED","u64->",self.job.model);self.job=nil
        end
    end
    function self:suspend()
        if self.pending then releaseClaim(self.pending.h,self.pending.model);self.pending=nil end
        cancelJob();self.buy=nil
        while #self.order>0 do releaseActor(self.order[#self.order]) end
        self.partyTargets={};self.candidates={};self.retry={};self.attacker=nil;self.threatAt=0;self.deployIndex=1;self.active=false
    end
    function self:reset()
        self:suspend();self.store:clear();self.player=nil;self.peds={};self.vehicles={};self.scanAt=-99;self.vehicleAt=-99;self.nextDeploy=0;self.nextScan=0;self.nextVehicle=0
    end
    local function attach(m,h,prepared)
        if self.actors[m.id] or self.byHandle[h] then return false end
        local v,max=hp(h);local a,acc=call("PED::GET_PED_ACCURACY","h->i32",h)
        local actor=prepared or {h=h,model=m.model}
        actor.baseHealth=max;actor.baseAccuracy=a and finite(acc) and acc>=0 and acc<=100 and acc or nil;actor.health=v;actor.maxHealth=max;actor.pos=pos(h);actor.levelApplied=0;actor.nextTask=0
        self.actors[m.id]=actor
        actor.retask=true;loyalty:clearIfHostile(actor,self.player)
        self.byHandle[h]=m.id;self.order[#self.order+1]=m.id
        if self.invincible then protection(self.actors[m.id],true) end
        return true
    end
    local function claim(h,m)
        if not valid(h) or model(h)~=m or not flag("ENTITY::IS_ENTITY_A_MISSION_ENTITY",false,"h->b",h) then return false end
        return call("ENTITY::SET_ENTITY_AS_MISSION_ENTITY","h,b,b->",h,true,false)
    end
    function self:collect()
        local rows={}
        local pp=pos(self.player)
        if not self.active or not pp or self.clock-self.scanAt>2.5 or not outdoor(self.player) or not flag("PED::IS_PED_IN_ANY_VEHICLE",false,"h,b,b,b->b",self.player,false,false,false) then self.candidates=rows;return rows end
        for _,h in ipairs(self.peds) do
            if not self:isMember(h) and baseEligible(h,self.player) and callbacks.eligible(h) then
                local q=pos(h);local d=q and dist(q,pp)
                if d and d<=12^2 and outdoor(h) then
                    local m=model(h);local health,max=hp(h)
                    local a,armed=call("WEAPON::IS_PED_ARMED","h,i32->b",h,7)
                    if m and health and health>0 and a and type(armed)=="boolean" then
                        rows[#rows+1]={h=h,model=m,distance=math.sqrt(d),health=health,maxHealth=max,armed=armed}
                    end
                end
            end
        end
        table.sort(rows,function(a,b) if a.distance==b.distance then return a.h<b.h end;return a.distance<b.distance end)
        self.candidates=rows;return rows
    end
    local function finishHire()
        local q=self.pending;if not q then return end
        local pp,qp=pos(self.player),pos(q.h)
        if not pp or not qp or dist(pp,qp)>12^2 or not self.active or not valid(q.h) or model(q.h)~=q.model or not flag("ENTITY::IS_ENTITY_DEAD",false,"h->b",q.h) or self.clock>q.deadline then
            releaseClaim(q.h,q.model);self.pending=nil;notify("Recruitment cancelled; no money spent");return
        end
        if not flag("ENTITY::IS_ENTITY_A_MISSION_ENTITY",true,"h->b",q.h) then return end
        self.pending=nil
        if not self.active or not self.store:verify() or callbacks.paymentLabel()~=q.account or self.store:price()~=q.price then releaseClaim(q.h,q.model);notify("Recruitment state changed; no money spent");return end
        local prepared={h=q.h,model=q.model,strict=false}
        loyalty:apply(prepared,self.player,self.clock,false)
        local receipt=callbacks.debit(q.price)
        if not receipt then loyalty:restore(prepared);releaseClaim(q.h,q.model);return end
        local m=self.store:add(q.model,q.armed)
        if not m then
            loyalty:restore(prepared);releaseClaim(q.h,q.model);notify(callbacks.refund(receipt) and "Party save refused; payment refunded" or "Party save refused; refund unconfirmed");return
        end
        attach(m,q.h,prepared);notify("Survivor #"..m.id.." recruited for $"..q.price);log("Party: recruited member "..m.id.." "..m.model)
    end
    function self:hire(h)
        if not self.active or not self.store.ready or self.pending or self.buy or self.job then notify("Party/previous recruit not ready");return end
        local candidate
        for _,c in ipairs(self:collect()) do if c.h==h then candidate=c;break end end
        if not candidate then notify("Choose a nearby healthy civilian");return end
        if not callbacks.detach(h) or not claim(h,candidate.model) then notify("Civilian recruitment refused; no charge");return end
        self.pending={h=h,model=candidate.model,armed=candidate.armed,price=self.store:price(),account=callbacks.paymentLabel(),deadline=self.clock+3}
        finishHire()
    end
    local tierByModel={}
    local function resolve(n)
        local direct=Store.hash(n)
        if direct then return direct end
        if type(host.mm3_64)=="function" then local a,v=pcall(host.mm3_64,n);if a then return Store.hash(v) end end
    end
    for i,t in ipairs(Catalog or {}) do for _,n in ipairs(t.models) do local h=resolve(n);if h then tierByModel[h]=i end end end
    function self:tier(m) return tierByModel[m] or 1 end
    function self:price(i) return Catalog and Catalog.price(i,self.store.hired) or self.store:price() end
    function self:purchase(i)
        if not Catalog or not Catalog[i] or not self.active or not self.store:verify() or self.pending or self.buy or self.job then notify("Recruitment busy or unavailable");return end
        if not outdoor(self.player) or not flag("PED::IS_PED_IN_ANY_VEHICLE",false,"h,b,b,b->b",self.player,false,false,false) then notify("Recruit outdoors on foot");return end
        if i>1 and not loyalty:ready(self.player,self.clock) then notify("Recruit loyalty unavailable; no charge");return end
        local options={}
        for _,n in ipairs(Catalog[i].models) do local h=resolve(n)
            if h and flag("STREAMING::IS_MODEL_VALID",true,"u64->b",h) and flag("STREAMING::IS_MODEL_A_PED",true,"u64->b",h) then options[#options+1]=h end
        end
        if i==1 then
            for _,c in ipairs(self:collect()) do
                if not table.find(options,c.model) and flag("STREAMING::IS_MODEL_VALID",true,"u64->b",c.model) and flag("STREAMING::IS_MODEL_A_PED",true,"u64->b",c.model) then options[#options+1]=c.model end
            end
        end
        log("Party: "..Catalog[i].label.." validated "..#options.." models / "..#Catalog[i].models.." catalog candidates (+ observed civilians)")
        if #options==0 then notify("No verified "..Catalog[i].label.." model available");return end
        if callbacks.prioritize then callbacks.prioritize() end
        local chosen=math.random(1,#options);local first=table.remove(options,chosen)
        self.buy={tier=i,model=first,alternates=options,price=self:price(i),account=callbacks.paymentLabel(),deadline=self.clock+45}
        self.nextDeploy=0;self.waitReason=nil;notify("Recruit requested: "..Catalog[i].label.." — no charge until confirmed")
    end
    function self:canExpedition(id)
        local a=self.actors[id];return not a or (valid(a.h) and model(a.h)==a.model and flag("ENTITY::IS_ENTITY_DEAD",false,"h->b",a.h))
    end
    function self:sendAway(id)
        if self.job and self.job.id==id then cancelJob() end
        releaseActor(id)
    end
    function self:upgrade(id)
        if self.expedition and self.expedition:away(id) then notify("Survivor on expedition");return end
        local m=self.store.members[id]
        if not self.active or not self.store:verify() or not m or m.state~="A" or m.level>=Store.cap then notify("Member unavailable or level capped");return end
        local price=Store.upgradePrice(m.level);local receipt=callbacks.debit(price);if not receipt then return end
        local n=self.store:change(id,"upgrade")
        if not n then notify(callbacks.refund(receipt) and "Upgrade save refused; payment refunded" or "Upgrade refund unconfirmed");return end
        notify("Survivor #"..id.." level "..n.level.." / 100")
    end
    function self:dismiss(id)
        if self.expedition and self.expedition:available(id) then notify("Collect expedition rewards before dismissal");return end
        if not self.store:verify() then return end
        if not self.store:change(id,"dismiss") then notify("Party save refused; member retained");return end
        if self.job and self.job.id==id then cancelJob() end
        releaseActor(id);notify("Survivor #"..id.." dismissed")
    end
    local function stats(a,m)
        local profile=self.profile and self.profile(m.id);local signature=profile and (profile.skill..":"..profile.arms..":"..profile.loyalty..":"..profile.injury) or ""
        if a.levelApplied==m.level and a.artifactHealthApplied==(self.artifactHP or 0) and a.profileApplied==signature then return end
        a.profileApplied=signature
        local health,acc,rate=Store.bonuses(m.level)
        if profile then acc+=math.floor(profile.skill/5)+(profile.arms==1 and 5 or 0);health+=((profile.loyalty-50)/500);acc=math.max(0,acc-math.floor(profile.injury/10)) end
        local current,max=hp(a.h)
        -- Preserve missing HP proportion while increasing the verified max.
        if current and current>0 and a.baseHealth and (max==a.baseHealth or max==a.healthSet) then
            local target=math.min(100000,math.floor(a.baseHealth*(1+health+(self.artifactHP or 0))+.5))
            if target~=max and call("ENTITY::SET_ENTITY_MAX_HEALTH","h,i32->",a.h,target) then
                local _,verified=hp(a.h)
                if verified==target then a.healthSet=target;setHP(a.h,math.max(1,math.floor(current*target/max+.5))) end
            end
        end
        if a.baseAccuracy then
            local target=math.min(100,a.baseAccuracy+acc)
            local ok,currentAcc=call("PED::GET_PED_ACCURACY","h->i32",a.h)
            if ok and (currentAcc==a.baseAccuracy or currentAcc==a.accuracySet) then
                if currentAcc==target or call("PED::SET_PED_ACCURACY","h,i32->",a.h,target) then
                    local ok2,after=call("PED::GET_PED_ACCURACY","h->i32",a.h)
                    if ok2 and after==target then a.accuracySet=target end
                end
            end
        end
        a.rateTarget=1+rate;a.levelApplied=m.level;a.artifactHealthApplied=self.artifactHP or 0
    end
    local function playerThreat(pp)
        if self.clock<(self.threatAt or 0) then return self.attacker end
        self.threatAt=self.clock+.75;self.attacker=nil
        if self.clock-self.scanAt>2 then return nil end
        local best=40^2
        for _,h in ipairs(self.peds) do
            if not loyalty:friendly(h,self.player) and not self:isMember(h) and valid(h) and flag("PED::IS_PED_A_PLAYER",false,"h->b",h)
                and flag("ENTITY::IS_ENTITY_DEAD",false,"h->b",h)
                and flag("ENTITY::IS_ENTITY_A_MISSION_ENTITY",false,"h->b",h) then
                local q=pos(h);local d=q and dist(q,pp)
                if d and d<best and outdoor(h) and flag("PED::IS_PED_IN_COMBAT",true,"h,h->b",h,self.player) then
                    best=d;self.attacker=h
                end
            end
        end
        return self.attacker
    end
    local function updateActor(id,pp,gameplay)
        local a=self.actors[id];local m=self.store.members[id]
        if not a or not m or m.state~="A" or (self.expedition and self.expedition:away(id)) then if a then releaseActor(id) end;return end
        if not valid(a.h) or model(a.h)~=a.model then erase(id);self.retry[id]=self.clock+8;return end
        if flag("ENTITY::IS_ENTITY_DEAD",true,"h->b",a.h) then
            if self.store:change(id,"fallen") then releaseActor(id);notify("Survivor #"..id.." has fallen") end
            return
        end
        if not flag("ENTITY::IS_ENTITY_A_MISSION_ENTITY",true,"h->b",a.h) then erase(id);self.retry[id]=self.clock+15;return end
        local q=pos(a.h);a.pos=q;a.health,a.maxHealth=hp(a.h)
        if not q then return end
        if dist(q,pp)>120^2 then releaseActor(id);self.retry[id]=self.clock+5;return end
        protection(a,self.invincible)
        if self.clock>=(a.loyaltyAt or 0) then
            a.loyaltyAt=self.clock+.65
            a.loyaltyOK=loyalty:apply(a,self.player,self.clock,a.strict)
            if a.strict and not a.loyaltyOK then a.retask=true end
        end
        loyalty:clearIfHostile(a,self.player,function(h)return self:isMember(h) end)
        if a.strict and not a.loyaltyOK then return end
        if not gameplay then return end
        stats(a,m)
        if self.clock<(a.nextTask or 0) then return end
        a.nextTask=self.clock+1.5
        if not flag("PED::IS_PED_IN_ANY_VEHICLE",false,"h,b,b,b->b",self.player,false,false,false) then return end
        local target=dist(q,pp)<=22^2 and (callbacks.threat(a.h,q) or playerThreat(pp)) or nil
        if target and valid(target) and not loyalty:friendly(target,self.player) and not self:isMember(target) and outdoor(a.h) and outdoor(target) then
            if a.task~="fight" or a.target~=target or self.clock>=(a.expires or 0) then
                if call("TASK::TASK_COMBAT_PED","h,h,i32,i32,i32,u32->",a.h,target,0,16,6500,0) then a.task="fight";a.target=target;a.expires=self.clock+5 end
            end
        else
            if not outdoor(self.player) or not outdoor(a.h) then return end
            if a.task=="fight" then call("TASK::CLEAR_PED_TASKS","h,b->",a.h,false);a.task=nil end
            if dist(q,pp)>3^2 or a.task~="follow" or self.clock>=(a.expires or 0) then
                local angle=(id%12)*0.5235988;local radius=2.0+(math.floor(id/12)%3)*1.4
                local speed=2.5
                local ok=call("TASK::TASK_FOLLOW_TO_OFFSET_OF_ENTITY","h,h,v3,f32,i32,f32,b,b,b,b,b->",a.h,self.player,math.cos(angle)*radius,math.sin(angle)*radius,0.0,speed,5000,1.8,true,false,false,false,false)
                if not ok then ok=call("TASK::TASK_GO_TO_ENTITY","h,h,i32,f32,f32->",a.h,self.player,3500,2.5,speed) end
                if ok then a.task="follow";a.target=self.player;a.expires=self.clock+4 end
            end
        end
        if a.rateTarget and a.rateTarget>1 then a.rate=call("PED::SET_PED_MOVE_RATE_OVERRIDE","h,f32->",a.h,a.rateTarget) or a.rate end
    end
    local function spawnPoint(pp)
        return Spawn.find(call,pp,self.peds,self.vehicles,pos,self.serial)
    end
    local function waiting(reason)
        if self.buy and (self.waitReason~=reason or self.clock>=(self.nextWaitLog or 0)) then
            self.waitReason=reason;self.nextWaitLog=self.clock+5;log("Party: waiting — "..reason)
        end
    end
    local function deployment(pp,otherJob)
        if self.buy and not self.job and self.clock>self.buy.deadline then self.buy=nil;notify("Recruit request timed out; no charge");log("Party: queue expired — "..(self.waitReason or "not yet staged")) end
        local j=self.job
        local function failed(reason)
            if j and j.id then self.retry[j.id]=self.clock+30 end
            if j and j.purchase then notify("Recruit "..reason.."; no charge") end
            log("Party: "..reason);cancelJob()
        end
        if j then
            if self.clock>=j.deadline or dist(pp,j.point)>65^2 then
                local q=self.buy
                if j.stage=="load" and j.purchase and q and #q.alternates>0 and self.clock<q.deadline then
                    call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED","u64->",j.model);self.job=nil
                    q.model=table.remove(q.alternates,math.random(1,#q.alternates));self.nextDeploy=self.clock
                    log("Party: model load timeout; trying another verified candidate "..q.model);return
                end
                failed("creation timeout ("..j.stage..")");return
            end
            if j.stage=="load" and not otherJob and self.clock-self.scanAt<=1.5 and flag("STREAMING::HAS_MODEL_LOADED",true,"u64->b",j.model) then
                for _,h in ipairs(self.peds) do j.before[h]=true end
                local p=j.point;local accepted=tracker:start(j,j.model,p,0.0)
                if accepted then j.stage="arrive";j.deadline=self.clock+30;j.scan=self.scanAt;log("Party: creation submitted "..j.model) else failed("create refused") end
            elseif j.stage=="arrive" and (j.request or self.scanAt>j.scan) then
                local found
                local candidates=tracker:results(j,self.peds)
                if not candidates then failed("tracked creation failed");return end
                for _,h in ipairs(candidates) do
                    if not j.before[h] and not self.byHandle[h] and baseEligible(h,self.player,true) and model(h)==j.model and outdoor(h) then
                        local q=pos(h);if q and dist(q,j.point)<=5^2 then if found then failed("ambiguous actor result");return end;found=h end
                    end
                end
                if found then
                    -- Protect the claimed recruit before Outbreak enrolls the scan.
                    -- Spawn correlation proves model and clear local point; the
                    -- creator may already have marked its new ped as mission.
                    if (flag("ENTITY::IS_ENTITY_A_MISSION_ENTITY",true,"h->b",found) or claim(found,j.model)) then
                        tracker:release(j);j.h=found;j.stage="claim";j.deadline=self.clock+5;log("Party: exact new actor matched; verifying claim")
                    else failed("claim refused") end
                end
            elseif j.stage=="claim" then
                local m=j.id and self.store.members[j.id] or nil
                if valid(j.h) and model(j.h)==j.model and flag("ENTITY::IS_ENTITY_A_MISSION_ENTITY",true,"h->b",j.h) and flag("ENTITY::IS_ENTITY_DEAD",false,"h->b",j.h) then
                    local strict=(j.purchase and self.buy and self.buy.tier>1) or self:tier(j.model)>1 or flag("PED::_IS_PED_A_COP",true,"h->b",j.h)
                    j.loyalty={h=j.h,model=j.model,strict=strict}
                    if not loyalty:apply(j.loyalty,self.player,self.clock,strict) then
                        j.loyalty.retask=true;loyalty:clearIfHostile(j.loyalty,self.player)
                        failed("loyalty unavailable");return
                    end
                    j.loyalty.loyaltyOK=true
                    if j.purchase then
                        local q=self.buy
                        if not q or not self.store:verify() or q.price~=self:price(q.tier) or q.account~=callbacks.paymentLabel() then failed("state changed");return end
                        local receipt=callbacks.debit(q.price)
                        if not receipt then failed("payment refused");return end
                        local _,armed=call("WEAPON::IS_PED_ARMED","h,i32->b",j.h,7)
                        m=self.store:add(j.model,armed==true)
                        if not m then
                            notify(callbacks.refund(receipt) and "Recruit save refused; payment refunded" or "Recruit save refused; refund unconfirmed")
                            cancelJob();return
                        end
                        j.id=m.id;self.buy=nil
                        notify(Catalog[q.tier].label.." recruited for $"..q.price)
                    end
                    if not m or m.state~="A" or (self.expedition and self.expedition:away(m.id)) then failed("roster unavailable");return end
                    call("ENTITY::SET_ENTITY_VISIBLE","h,b->",j.h,true);call("ENTITY::SET_ENTITY_ALPHA","h,i32,b->",j.h,255,false)
                    call("ENTITY::PLACE_ENTITY_ON_GROUND_PROPERLY","h,b->b",j.h,false)
                    attach(m,j.h,j.loyalty);log("Party: companion deployed #"..m.id);cancelJob();self.nextDeploy=self.clock+2
                end
            end
            return
        end
        if otherJob then waiting("another spawn operation");return end
        if self.pending or self.clock<self.nextDeploy then return end
        if self.clock-self.scanAt>1.5 or self.clock-self.vehicleAt>2 then waiting("fresh proximity scans");return end
        if not outdoor(self.player) or not flag("PED::IS_PED_IN_ANY_VEHICLE",false,"h,b,b,b->b",self.player,false,false,false) then waiting("outdoor on-foot position");return end
        if self.buy then
            local q=self.buy
            self.serial+=1
            local point,reason=spawnPoint(pp)
            if not point then waiting(reason);self.nextDeploy=self.clock+1;return end
            if not call("STREAMING::REQUEST_MODEL","u64->",q.model) then
                if #q.alternates>0 then q.model=table.remove(q.alternates,math.random(1,#q.alternates));self.nextDeploy=self.clock+1;log("Party: streaming refused; attempting alternate");return end
                self.buy=nil;notify("Recruit streaming refused; no charge");return
            end
            log("Party: model streaming requested "..q.model)
            local before={};for _,h in ipairs(self.peds) do before[h]=true end
            self.job={purchase=true,model=q.model,point=point,before=before,stage="load",deadline=self.clock+15}
            return
        end
        if self.store.hired==0 then return end
        local m
        for _=1,math.min(64,self.store.hired) do
            local id=self.deployIndex;self.deployIndex=id%self.store.hired+1
            local candidate=self.store.members[id]
            if candidate and candidate.state=="A" and not (self.expedition and self.expedition:away(id)) and not self.actors[id] and self.clock>=(self.retry[id] or 0) then m=candidate;break end
        end
        if not m then self.nextDeploy=self.clock+1;return end
        self.nextDeploy=self.clock+3;self.serial+=1
        if self:tier(m.model)>1 and not loyalty:ready(self.player,self.clock) then self.retry[m.id]=self.clock+30;return end
        if not flag("STREAMING::IS_MODEL_VALID",true,"u64->b",m.model) or not flag("STREAMING::IS_MODEL_A_PED",true,"u64->b",m.model) then self.retry[m.id]=self.clock+60;return end
        local point=spawnPoint(pp);if not point then return end
        if not call("STREAMING::REQUEST_MODEL","u64->",m.model) then self.retry[m.id]=self.clock+30;return end
        local before={};for _,h in ipairs(self.peds) do before[h]=true end
        self.job={id=m.id,model=m.model,point=point,before=before,stage="load",deadline=self.clock+12}
    end
    function self:tick(dt,player,char,mode,gen,packReady,allowed,gameplay,otherJob,menu)
        self.clock+=dt
        if self.player~=player then self:reset();self.player=player end
        if self.store.key and (self.store.key~=string.format("fieldkit.party.%08X",char or 0) or self.store.mode~=mode or self.store.gen~=gen) then self:suspend() end
        self.store:bind(char,mode,gen,packReady)
        if not allowed or not self.store.ready or not valid(player) then if self.active or self.job or self.pending then self:suspend() end;return end
        self.active=true
        if (menu or self.store.count>0 or self.pending or self.buy or self.job) and self.clock>=self.nextScan then self.nextScan=self.clock+.65;if host.events then pcall(host.events.emit,"fieldkit.progress.scan") end end
        if (menu or self.store.count>0 or self.buy or self.job) and self.clock>=self.nextVehicle then self.nextVehicle=self.clock+.75;if host.events then pcall(host.events.emit,"fieldkit.response.scan") end end
        if menu and self.clock>=(self.candidateAt or 0) then self.candidateAt=self.clock+.5;self:collect() end
        if self.pending then finishHire() end
        local pp=pos(player);if not pp then return end
        if self.clock>=self.nextAct then
            self.nextAct=self.clock+.12
            local budget=math.min(6,#self.order)
            for _=1,budget do
                if #self.order==0 then break end
                self.actIndex=(self.actIndex-1)%#self.order+1
                local id=self.order[self.actIndex];self.actIndex+=1;updateActor(id,pp,gameplay)
            end
            local targets={}
            for _,id in ipairs(self.order) do local a=self.actors[id];if a and a.pos and a.health and a.health>0 and dist(a.pos,pp)<=85^2 then targets[#targets+1]={h=a.h,pos=a.pos} end end
            self.partyTargets=targets
        end
        if gameplay or (menu and (self.buy or self.job)) then deployment(pp,otherJob) end
    end
    return self
end
return P

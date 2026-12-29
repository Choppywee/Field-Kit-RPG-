-- Pet roster, verified native creation and nearby passive bonuses.
-- No animal files are copied from the game. The engine streams its own models.
local Track=require("@/fieldkit_tracked_spawn")
local P={}
local ZERO="0x0000000000000000"
local function finite(v)return type(v)=="number" and v==v and math.abs(v)<1000000 end
local function dist(a,b)return (a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2 end
function P.new(host,call,notify,log,Store,Catalog,callbacks,Spawn)
    local self={store=Store.new(host,"pets"),clock=0,actors={},order={},byHandle={},catalog={},models={},peds={},vehicles={},scanAt=-99,vehicleAt=-99,retry={},cursor=1,actorCursor=1,probe=1,dirtyCatalog=true,invincible=true}
    for _,r in ipairs(Catalog.rows) do
        local row={name=r.name,label=r.label,price=r.price,kind=r.kind,art=r.art,status="CHECKING"}
        if type(host.mm3_64)=="function" then local a,m=pcall(host.mm3_64,r.name);if a then row.model=Store.hash(m) end end
        if row.model then self.models[row.model]=row else row.status="HASH UNAVAILABLE" end
        self.catalog[#self.catalog+1]=row
    end
    table.sort(self.catalog,function(a,b)return a.label<b.label end)
    local tracker=Track.new(host,call)
    local function valid(h)return type(h)=="string" and #h==16 and h~=string.rep(string.char(0),16) and host.native.handle_valid(h) end
    local function flag(n,s,w,...)local a,b=call(n,s,...);return a and b==w end
    local function model(h)local a,m=call("ENTITY::GET_ENTITY_MODEL","h->u64",h);return a and Store.hash(m) or nil end
    local function pos(h)
        if not valid(h) then return nil end
        local a,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
        if a and finite(x) and finite(y) and finite(z) then return {x=x,y=y,z=z} end
    end
    local function exists(h)return valid(h) and flag("ENTITY::DOES_ENTITY_EXIST","h->b",true,h) end
    local function alive(h)return exists(h) and flag("ENTITY::IS_ENTITY_DEAD","h->b",false,h) end
    local function outside(h)
        local a,n=call("INTERIOR::GET_INTERIOR_FROM_ENTITY","h->i32",h)
        return a and type(n)=="number" and flag("INTERIOR::IS_VALID_INTERIOR","i32->b",false,n)
    end
    local function animal(h,m)
        if not exists(h) or model(h)~=m or not flag("ENTITY::IS_ENTITY_A_PED","h->b",true,h)
            or not flag("PED::IS_PED_HUMAN","h->b",false,h) or not flag("PED::IS_PED_A_PLAYER","h->b",false,h) then return false end
        local known=self.models[m]
        return (known and known.name~=nil) or flag("ENTITY::GET_IS_ANIMAL","h->b",true,h)
    end
    local function mission(h)return flag("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",true,h) end
    -- Preserve the engine's original damageable flag. Only change confirmed
    -- roster actors; never apply protection to nearby ambient animals.
    local function damageable(h)
        local ok,value=call("ENTITY::GET_ENTITY_CAN_BE_DAMAGED","h->b",h)
        if ok and type(value)=="boolean" then return value end
        return nil
    end
    local function writeDamage(h,value)
        return call("ENTITY::SET_ENTITY_CAN_BE_DAMAGED","h,b->",h,value) and damageable(h)==value
    end
    local function damageWarning(a,reason)
        if a.damageWarning~=reason then a.damageWarning=reason;log("Pets: damage protection "..reason.." "..a.model) end
    end
    local function restoreDamage(a)
        a.protected=false
        if a.damageOriginal==nil then return true end
        if not animal(a.h,a.model) then return false end
        local original=a.damageOriginal
        if damageable(a.h)==original or writeDamage(a.h,original) then
            a.damageOriginal=nil;a.damageWarning=nil;return true
        end
        damageWarning(a,"restore unconfirmed")
        return false
    end
    local function applyProtection(a,verified)
        if a.killUntil then return end
        if not self.invincible then restoreDamage(a);return end
        if not verified and (not animal(a.h,a.model) or not mission(a.h) or not alive(a.h)) then a.protected=false;return end
        local current=damageable(a.h)
        if current==nil then a.protected=false;damageWarning(a,"read unavailable");return end
        if current==false then a.protected=true;a.damageWarning=nil;return end
        if a.damageOriginal==nil then a.damageOriginal=current end
        -- Capture the baseline before writing, including if native readback
        -- fails after a write actually succeeded.
        a.protected=writeDamage(a.h,false)
        if a.protected then a.damageWarning=nil else damageWarning(a,"enable unconfirmed") end
    end
    function self:setInvincible(enabled)
        self.invincible=enabled==true
        for _,id in ipairs(self.order) do
            local a=self.actors[id]
            if a and not a.killUntil then applyProtection(a) end
        end
    end
    function self:protectionCount()
        local count=0
        for _,id in ipairs(self.order) do local a=self.actors[id];if a and a.protected and not a.killUntil then count=count+1 end end
        return count
    end
    local function release(h,m,task,blocked)
        if animal(h,m) and mission(h) then
            if alive(h) then
                if task then call("TASK::CLEAR_PED_TASKS","h,b->",h,false) end
                if blocked~=nil then call("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS","h,b->",h,blocked) end
            end
            local b=buffer.create(16);buffer.writestring(b,0,h)
            call("ENTITY::SET_PED_AS_NO_LONGER_NEEDED","buf->",b)
        end
    end
    local function erase(id)
        local a=self.actors[id];if not a then return end
        self.byHandle[a.h]=nil;self.actors[id]=nil
        for i,v in ipairs(self.order) do if v==id then table.remove(self.order,i);break end end
    end
    local function artifactHealth(a,bonus)
        if not a.artifactBase and bonus<=0 then return end
        if not valid(a.h) or not animal(a.h,a.model) or not mission(a.h) then return end
        local ok,cur=call("ENTITY::GET_ENTITY_HEALTH","h->i32",a.h)
        local yes,max=call("PED::GET_PED_MAX_HEALTH","h->i32",a.h)
        if not ok or not yes or type(cur)~="number" or type(max)~="number" or cur<=0 or max<=0 then return end
        if not a.artifactBase and bonus<=0 then return end
        if a.artifactSet and max~=a.artifactSet then a.artifactBase=nil;a.artifactSet=nil;return end
        a.artifactBase=a.artifactBase or max
        local target=math.min(10000,math.floor(a.artifactBase*(1+bonus)+.5))
        if max~=target and call("PED::SET_PED_MAX_HEALTH","h,i32->",a.h,target) then
            local success,after=call("PED::GET_PED_MAX_HEALTH","h->i32",a.h)
            if success and after==target then
                a.artifactSet=target
                call("ENTITY::SET_ENTITY_HEALTH","h,i32,u64,u64,b,b->",a.h,math.max(1,math.floor(cur*target/max+.5)),"0x0000000000000000","0x0000000000000000",false,false)
            end
        end
        if bonus==0 and max==target then a.artifactBase=nil;a.artifactSet=nil end
    end
    local function releaseActor(id)
        local a=self.actors[id];if a then artifactHealth(a,0);restoreDamage(a);release(a.h,a.model,a.task,a.blocked);erase(id) end
    end
    local function cancelJob(reason)
        local j=self.job
        if j then
            tracker:release(j)
            if j.h and not self.byHandle[j.h] then release(j.h,j.model,false,j.blocked) end
            call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED","u64->",j.model)
            if j.id then self.retry[j.id]=self.clock+25 end
            self.job=nil
            if j.purchase and reason then notify(reason.."; no pet purchase charged") end
        end
        if self.pending and reason then notify(reason.."; no pet purchase charged") end
        self.pending=nil
    end
    function self:cancelPending(reason)cancelJob(reason) end
    function self:suspend()
        cancelJob("Pet deployment cancelled")
        while #self.order>0 do releaseActor(self.order[#self.order]) end
        self.active=false;self.canDeploy=false;self.damage=0;self.xp=0;self.retry={};self.cursor=1
    end
    function self:reset()
        self:suspend();self.store:clear();self.player=nil;self.peds={};self.vehicles={};self.scanAt=-99;self.vehicleAt=-99
    end
    function self:receive(player,list)if self.player==player then self.peds=list;self.scanAt=self.clock;if (self.discover or 1)>#list then self.discover=1 end end end
    function self:receiveVehicles(player,list)if self.player==player then self.vehicles=list;self.vehicleAt=self.clock end end
    function self:entry(m)
        return self.models[m] or {label="Animal "..m:sub(-8),art="unknown",kind="wild",price=5000,model=m,status="UNVERIFIED"}
    end
    local function supports(r)
        if not r or not r.model then return false end
        local ok=flag("STREAMING::IS_MODEL_VALID","u64->b",true,r.model) and flag("STREAMING::IS_MODEL_A_PED","u64->b",true,r.model)
        r.status=ok and "AVAILABLE" or "MODEL UNAVAILABLE"
        return ok
    end
    function self:purchase(m)
        local r=self.models[m]
        if not self.active or not self.canDeploy or not self.store:verify() or self.pending or self.job then notify("Pet deployment unavailable or busy; try outdoors on foot");return end
        if not supports(r) then notify("Animal model unavailable in this game build");return end
        if callbacks.prioritize then callbacks.prioritize() end
        self.pending={model=m,price=r.price,account=callbacks.paymentLabel(),deadline=self.clock+45}
        self.nextDeploy=0;self.waitReason=nil
        notify("Requesting "..r.label.." — payment after verified spawn")
    end
    function self:careTick(dt,char,gameplay)
        if self.careChar~=char then
            self.careChar=char;self.care={};self.careAt=0
            local ok,data=pcall(host.storage.get,"fieldkit.petcare."..tostring(char))
            if ok and type(data)=="table" then self.care=data end
        end
        if not gameplay then return end
        self.careAt=(self.careAt or 0)+dt
        if self.careAt<60 then return end
        local span=math.min(120,self.careAt);self.careAt=0
        local neglect=0
        for id,m in pairs(self.store.members) do
            local key=tostring(id)
            if m.state=="A" then
                local a=self.care[key] or {food=900,water=600}
                a.food=math.max(0,(tonumber(a.food) or 900)-span)
                a.water=math.max(0,(tonumber(a.water) or 600)-span)
                if a.food==0 or a.water==0 then neglect=neglect+1 end
                self.care[key]=a
            else self.care[key]=nil end
        end
        pcall(host.storage.set,"fieldkit.petcare."..tostring(char),self.care)
        if neglect>0 and self.karma then self.karma(math.min(12,neglect*2)) end
    end
    function self:carePet(id,action)
        local key=tostring(id);local data=self.care and self.care[key] or {food=900,water=600}
        local field=action=="feed" and "food" or "water"
        local full=field=="food" and 900 or 600
        if (tonumber(data[field]) or full)>full*.8 then notify("Pet already satisfied");return end
        local old=table.clone(data);local n=table.clone(data);n[field]=full
        self.care=self.care or {};self.care[key]=n
        local ok,w=pcall(host.storage.set,"fieldkit.petcare."..tostring(self.careChar),self.care)
        if not ok or w~=true then self.care[key]=old;notify("Pet care save refused");return end
        if self.karma then self.karma(-5) end
        notify(action=="feed" and "Pet fed" or "Pet hydrated")
    end
    function self:action(id,action)
        local m=self.store.members[id]
        if not self.active or not m or m.state=="D" or not self.store:verify() then notify("Pet roster unavailable");return end
        if action=="feed" or action=="hydrate" then if m.state=="A" and self.careChar then self:carePet(id,action) end;return end
        if action=="train" then
            if m.state~="A" or m.level>=100 then notify("Pet unavailable or level 100");return end
            local receipt=callbacks.debit(Catalog.trainPrice(m.level));if not receipt then return end
            local n=self.store:change(id,"upgrade")
            if not n then notify(callbacks.refund(receipt) and "Training save refused; refunded" or "Training refund unconfirmed");return end
            notify("Pet #"..id.." trained to level "..n.level)
        elseif action=="summon" then
            if m.state~="A" or not self.canDeploy then notify("Summon requires a living pet and safe outdoor position");return end
            if self.actors[id] then notify("Pet already deployed");return end
            if self.store:change(id,"deploy") then self.retry[id]=0;self.cursor=id;self.nextDeploy=0;notify("Pet #"..id.." queued for deployment") else notify("Pet save refused") end
        elseif action=="release" or action=="abandon" then
            local what=action=="release" and "recall" or "dismiss"
            if action=="release" and m.state~="A" then notify("Fallen pets can only be abandoned");return end
            if not self.store:change(id,what) then notify("Pet update refused");return end
            if self.job and self.job.id==id then cancelJob() end
            releaseActor(id)
            notify(action=="release" and "Pet released from active duty (still owned)" or "Pet abandoned permanently")
        elseif action=="kill" then
            local a=self.actors[id]
            if m.state~="A" or not a or not animal(a.h,a.model) or not alive(a.h) or not mission(a.h) then notify("Only your confirmed deployed living pet can be killed");return end
            if a.killUntil then notify("Pet death request already pending");return end
            -- The explicit, twice-confirmed Kill command bypasses protection.
            -- Keep its baseline so a refused or unconfirmed kill re-protects.
            local current=damageable(a.h)
            if current==false or (current==nil and a.damageOriginal~=nil) then
                if a.damageOriginal==nil then a.damageOriginal=current end
                if not writeDamage(a.h,true) then applyProtection(a);notify("Pet protection could not be lifted; kill cancelled");return end
            end
            a.protected=false;a.killUntil=self.clock+3
            if call("ENTITY::SET_ENTITY_HEALTH","h,i32,u64,u64,b,b->",a.h,0,ZERO,ZERO,false,false) then notify("Pet death requested; awaiting native confirmation")
            else a.killUntil=nil;applyProtection(a);notify("Pet death request refused") end
        end
    end
    local function spawnPoint(pp)
        self.serial=(self.serial or 0)+1
        return Spawn.find(call,pp,self.peds,self.vehicles,pos,self.serial)
    end
    local function waiting(reason)
        if self.pending and (self.waitReason~=reason or self.clock>=(self.nextWaitLog or 0)) then
            self.waitReason=reason;self.nextWaitLog=self.clock+5;log("Pets: waiting — "..reason)
        end
    end
    function self:observeSpawn(ev)
        local j=self.job
        if not j or j.stage~="arrive" or type(ev)~="table" or ev.kind~="ped" or ev.source~="vise_native" or Store.hash(ev.model)~=j.model then return end
        if finite(ev.x) and finite(ev.y) and finite(ev.z) and dist(j.point,ev)<5^2 then j.event=true end
    end
    local function attach(m,j)
        local h=j.h
        self.actors[m.id]={h=h,model=m.model,pos=pos(h),blocked=j.blocked,checked=self.clock,nextTask=0}
        self.byHandle[h]=m.id;self.order[#self.order+1]=m.id
        applyProtection(self.actors[m.id],true)
        call("ENTITY::SET_ENTITY_VISIBLE","h,b->",h,true);call("ENTITY::SET_ENTITY_ALPHA","h,i32,b->",h,255,false)
        call("ENTITY::PLACE_ENTITY_ON_GROUND_PROPERLY","h,b->b",h,false)
        if j.blocked~=nil then call("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS","h,b->",h,true) end
        self.job=nil
        call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED","u64->",j.model)
        self.nextDeploy=self.clock+1.8
        log("Pets: verified pet deployed #"..m.id.." "..m.model)
    end
    local function advance(pp,other)
        if self.pending and self.clock>self.pending.deadline then log("Pets: queue expired — "..(self.waitReason or "not yet staged"));cancelJob("Pet purchase timed out waiting for a safe spawn");return end
        local j=self.job
        if j then
            if self.clock>j.deadline or dist(pp,j.point)>65^2 or not self.canDeploy then cancelJob("Pet creation timed out or location changed ("..j.stage..")");return end
            if j.stage=="load" then
                if other or not flag("STREAMING::HAS_MODEL_LOADED","u64->b",true,j.model) then return end
                if self.clock-self.scanAt>1.5 then return end
                for _,h in ipairs(self.peds) do j.before[h]=true end
                local p=j.point;local accepted=tracker:start(j,j.model,p,0.0)
                if accepted then j.stage="arrive";j.scan=self.scanAt;j.deadline=self.clock+30;log("Pets: creation submitted "..j.model) else cancelJob("Engine refused animal spawn") end
            elseif j.stage=="arrive" and (j.request or self.scanAt>j.scan) then
                local found
                local candidates=tracker:results(j,self.peds)
                if not candidates then cancelJob("Tracked animal creation failed");return end
                for _,h in ipairs(candidates) do
                    if not j.before[h] and not self.byHandle[h] and alive(h) and animal(h,j.model) and (mission(h) or flag("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",false,h)) then
                        local q=pos(h)
                        if q and dist(q,j.point)<=5^2 then if found then cancelJob("Ambiguous animal spawn");return end;found=h end
                    end
                end
                if found then
                    if mission(found) or call("ENTITY::SET_ENTITY_AS_MISSION_ENTITY","h,b,b->",found,true,false) then
                        tracker:release(j);j.h=found;j.stage="claim";j.deadline=self.clock+5;log("Pets: exact new actor matched; verifying claim; spawn event="..tostring(j.event==true))
                    else cancelJob("Animal ownership refused") end
                end
            elseif j.stage=="claim" and j.h and alive(j.h) and animal(j.h,j.model) and mission(j.h) then
                if not self.store:verify() then cancelJob("Pet roster changed");return end
                local b,v=call("PED::_GET_BLOCKING_OF_NON_TEMPORARY_EVENTS","h->b",j.h)
                j.blocked=b and type(v)=="boolean" and v or nil
                -- Preserve false as a meaningful native readback.
                if b and v==false then j.blocked=false end
                local m
                if j.purchase then
                    if callbacks.paymentLabel()~=j.account then cancelJob("Payment account changed");return end
                    local receipt=callbacks.debit(j.price)
                    if not receipt then cancelJob();return end
                    m=self.store:add(j.model,true)
                    if not m then notify(callbacks.refund(receipt) and "Pet save refused; payment refunded" or "Pet save refused; refund unconfirmed");cancelJob();return end
                    notify("Purchased "..self:entry(m.model).label.." — pet #"..m.id)
                else
                    m=self.store.members[j.id]
                    if not m or m.state~="A" or not m.armed or m.model~=j.model then cancelJob();return end
                end
                attach(m,j)
            end
            return
        end
        if not self.canDeploy then waiting("outdoor on-foot position");return end
        if other then waiting("another spawn operation");return end
        if self.clock<(self.nextDeploy or 0) then return end
        if self.clock-self.scanAt>1.5 or self.clock-self.vehicleAt>2 then waiting("fresh proximity scans");return end
        local r,id,q
        if self.pending then q=self.pending;r=self.models[q.model]
        else
            for _=1,math.min(64,self.store.hired) do
                local n=self.cursor;self.cursor=n%self.store.hired+1
                local m=self.store.members[n]
                if m and m.state=="A" and m.armed and not self.actors[n] and self.clock>=(self.retry[n] or 0) then r=self:entry(m.model);id=n;break end
            end
        end
        if not r then self.nextDeploy=self.clock+.6;return end
        if not supports(r) then if id then self.retry[id]=self.clock+60 else cancelJob("Animal model unavailable") end;return end
        local point,reason=spawnPoint(pp)
        if not point then waiting(reason);self.nextDeploy=self.clock+1;return end
        if not call("STREAMING::REQUEST_MODEL","u64->",r.model) then if id then self.retry[id]=self.clock+30 else cancelJob("Animal streaming refused") end;return end
        log("Pets: model streaming requested "..r.model)
        self.job={id=id,model=r.model,point=point,stage="load",before={},deadline=self.clock+20,purchase=q~=nil,price=q and q.price,account=q and q.account}
        self.pending=nil
    end
    function self:tick(dt,player,char,mode,gen,packReady,allowed,gameplay,other,menu)
        self.clock=self.clock+dt
        if self.player~=player then self:reset();self.player=player end
        local key=char and string.format("fieldkit.pets.%08X",char) or nil
        if self.store.key and (self.store.key~=key or self.store.mode~=mode or self.store.gen~=gen) then self:suspend() end
        self.store:bind(char,mode,gen,packReady)
        if not allowed or not self.store.ready or not valid(player) then if self.active or self.job or self.pending then self:suspend() end;return end
        self.active=true
        self:careTick(dt,char,gameplay)
        self.canDeploy=outside(player) and flag("PED::IS_PED_IN_ANY_VEHICLE","h,b,b,b->b",false,player,false,false,false)
            and flag("PED::IS_PED_SWIMMING","h->b",false,player) and flag("PED::IS_PED_FALLING","h->b",false,player) and flag("PED::IS_PED_CLIMBING","h->b",false,player)
        if (menu or self.store.count>0 or self.job or self.pending) and self.clock>=(self.nextScan or 0) then
            self.nextScan=self.clock+.55
            if host.events then pcall(host.events.emit,"fieldkit.progress.scan");pcall(host.events.emit,"fieldkit.response.scan") end
        end
        if menu then
            for _=1,5 do
                local r=self.catalog[self.probe]
                if not r then break end
                if r.status=="CHECKING" then supports(r) end
                self.probe=self.probe+1
            end
            for _=1,math.min(5,#self.peds) do
                local h=self.peds[self.discover or 1];if not h then break end
                self.discover=(self.discover or 1)+1
                if alive(h) and flag("ENTITY::GET_IS_ANIMAL","h->b",true,h) and flag("ENTITY::IS_ENTITY_IN_WATER","h->b",false,h) then
                    local m=model(h)
                    if m and not self.models[m] and animal(h,m) then
                        local r=self:entry(m);r.label="Observed animal "..m:sub(-8);self.models[m]=r;supports(r);self.catalog[#self.catalog+1]=r
                    end
                end
            end
        end
        local pp=pos(player);if not pp then return end
        if self.clock>=(self.nextAct or 0) then
            self.nextAct=self.clock+.15
            for _=1,math.min(8,#self.order) do
                if #self.order==0 then break end
                self.actorCursor=(self.actorCursor-1)%#self.order+1;local id=self.order[self.actorCursor];self.actorCursor=self.actorCursor+1
                local a=self.actors[id];local m=self.store.members[id]
                if not a or not m or m.state~="A" or not m.armed then releaseActor(id)
                elseif not animal(a.h,a.model) or not mission(a.h) then restoreDamage(a);erase(id);self.retry[id]=self.clock+15
                elseif flag("ENTITY::IS_ENTITY_DEAD","h->b",true,a.h) then
                    a.dead=true
                    if self.store:change(id,"fallen") then releaseActor(id);notify("Pet #"..id.." has fallen") end
                else
                    a.checked=self.clock;a.pos=pos(a.h)
                    if a.killUntil and self.clock>a.killUntil then a.killUntil=nil;notify("Pet death unconfirmed") end
                    if self.clock>=(a.nextProtection or 0) then
                        a.nextProtection=self.clock+1;applyProtection(a,true);artifactHealth(a,self.artifactHP or 0)
                    end
                    if a.pos and dist(a.pos,pp)>100^2 then releaseActor(id);self.retry[id]=self.clock+8
                    elseif gameplay and self.canDeploy and a.pos and outside(a.h) and self.clock>=a.nextTask then
                        a.nextTask=self.clock+3.5;local angle=id*2.399963
                        local ok=call("TASK::TASK_FOLLOW_TO_OFFSET_OF_ENTITY","h,h,v3,f32,i32,f32,b,b,b,b,b->",a.h,player,math.cos(angle)*3,math.sin(angle)*3,0.0,2.5,5000,2.0,true,false,false,false,false)
                        if not ok then ok=call("TASK::TASK_GO_TO_ENTITY","h,h,i32,f32,f32->",a.h,player,3500,3.0,2.5) end
                        a.task=ok or a.task
                    end
                end
            end
        end
        local d,x=0,0
        for _,id in ipairs(self.order) do local a=self.actors[id];local m=self.store.members[id]
            if a and m and m.state=="A" and not a.dead and a.pos and self.clock-a.checked<=3 and dist(a.pos,pp)<=35^2 then d=d+Catalog.damage(m.level);x=x+Catalog.xp(m.level) end
        end
        self.damage=math.min(.25,d);self.xp=math.min(.15,x)
        if gameplay or menu then advance(pp,other) elseif self.job or self.pending then cancelJob("Pet deployment interrupted") end
    end
    return self
end
return P

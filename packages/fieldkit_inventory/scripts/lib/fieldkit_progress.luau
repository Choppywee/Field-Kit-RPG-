-- FieldKit 0.9: protagonist-specific RPG ledger, native live modifiers, XP observation.
local P={}
P.cap=1000
P.hardCap=5000
P.rate=1
P.killXP=100
function P.setTalents(registry) P.talents=registry end
P.questXP=750
P.attributes={"Strength","Cardio","Focus","Vitality","Stamina","Marksmanship","Stealth","Driving","Run Speed"}
P.characters={[0x072B3FF4]={name="Jason Duval",key=0x257E5BAC,scope=0x25350E5C},[0xD058819F]={name="Lucia Caminos",key=0x2FE5AF54,scope=0xB3634B85}}
P.threshold={[1]=0}
local function cost(level)
    local n=level-1
    return 100+5*n+math.floor(n*n/100)
end
for k=1,P.hardCap-1 do P.threshold[k+1]=P.threshold[k]+cost(k) end
P.maxXP=P.threshold[P.cap]
function P.configure(cap,rate)
    P.cap=math.clamp(math.floor(cap or 1000),1000,P.hardCap)
    P.rate=math.clamp(rate or 1,0.25,10)
    P.maxXP=P.threshold[P.cap]
end
function P.required(level)
    if level>=P.cap then return 0 end
    return cost(level)
end
local function int(v,a,b) return type(v)=="number" and v==math.floor(v) and v>=a and v<=b end
local function finite(v) return type(v)=="number" and v==v and math.abs(v)<1e9 end
function P.level(xp)
    local lo,hi=1,P.hardCap
    while lo<hi do
        local m=math.ceil((lo+hi)/2)
        if P.threshold[m]<=xp then lo=m else hi=m-1 end
    end
    return lo
end
-- Presentation-only XP state. The persisted ledger is always authoritative.
function P.newHud(xp)
    return {displayXP=xp,targetXP=xp,fromXP=xp,elapsed=0,duration=0,
        noticeTime=0,noticeXP=0,noticeLevels=0,noticeLevel=0,boundaryLevel=nil}
end
function P.hudAward(h,oldXP,newXP)
    if newXP<=oldXP then return end
    if h.targetXP~=oldXP then
        -- Initialize or recover silently from a reloaded ledger.
        h.displayXP=oldXP; h.targetXP=oldXP
    end
    h.fromXP=h.displayXP; h.targetXP=newXP; h.elapsed=0
    local req=math.max(1,P.required(P.level(oldXP)))
    h.duration=0.42+math.min(0.78,(newXP-oldXP)/req*0.42)
    if h.noticeTime<=0 then h.noticeXP=0; h.noticeLevels=0 end
    h.noticeXP+=newXP-oldXP
    h.noticeLevel=P.level(newXP)
    h.noticeLevels+=h.noticeLevel-P.level(oldXP)
    h.noticeTime=h.noticeLevels>0 and 4.0 or 2.6
end
function P.hudTick(h,xp,dt)
    h.boundaryLevel=nil
    if h.targetXP~=xp then
        -- Binding a save is not earning XP. Never replay old gains.
        return P.newHud(xp)
    end
    h.noticeTime=math.max(0,h.noticeTime-dt)
    if h.displayXP~=h.targetXP then
        local oldLevel=P.level(h.displayXP)
        h.elapsed=math.min(h.duration,h.elapsed+dt)
        local t=h.duration>0 and h.elapsed/h.duration or 1
        local eased=1-(1-t)^3
        h.displayXP=t>=1 and h.targetXP or h.fromXP+(h.targetXP-h.fromXP)*eased
        -- Let a crossed level reach 100% for one frame before rolling over.
        if P.level(h.displayXP)>oldLevel then h.boundaryLevel=oldLevel end
    end
    return h
end
function P.hudFrame(h,xp)
    if h.boundaryLevel then return h.boundaryLevel,1 end
    local shown=h.displayXP or xp
    local lv=P.level(shown)
    local req=P.required(lv)
    return lv,req==0 and 1 or math.clamp((shown-P.threshold[lv])/req,0,1)
end
function P.new()
    local p={karma=0,xp=0,kills=0,damage=0,quests=0,attrs={},questIds={},questOrder={}}
    for i=1,#P.attributes do p.attrs[i]=1 end
    return p
end
function P.copy(p)
    local n={karma=p.karma or 0,xp=p.xp,kills=p.kills,damage=p.damage,quests=p.quests,attrs=table.clone(p.attrs),questIds=table.clone(p.questIds),questOrder=table.clone(p.questOrder)}
    n.frReceipt=p.frReceipt and table.clone(p.frReceipt) or nil
    if p.talents and P.talents then n.talents=P.talents:copy(p.talents) end
    return n
end
function P.karmaLabel(k)
    k=k or 0
    if k<=-750 then return "Saintly" elseif k<=-250 then return "Good" elseif k<0 then return "Kind"
    elseif k>=750 then return "Malevolent" elseif k>=250 then return "Evil" elseif k>0 then return "Cruel" end
    return "Neutral"
end
function P.karmaPath(p)
    local k=p and p.karma or 0
    return k<=-250 and "Angelic" or k>=250 and "Demonic" or nil
end
function P.karmaBar(rect,txt,palette,x,y,w,k)
    k=math.clamp(k or 0,-1000,1000)
    local c=k<0 and {.38,.88,.55,1} or {.96,.28,.31,1}
    rect(x,y,w,6,{.08,.10,.10,.90},2)
    if k~=0 then rect(x+w/2+math.min(0,k)*w/2000,y,math.abs(k)*w/2000,6,c,2) end
    rect(x+w/2-1,y-2,2,10,palette.text,1)
    txt(x,y-17,"Good",12,{.38,.88,.55,1},true)
    txt(x+w,y-17,"Evil",12,{.96,.28,.31,1},true,2)
    txt(x+w/2,y-19,"Karma  "..P.karmaLabel(k).."  "..math.round(k),13,palette.text,true,1)
end
function P.points(p)
    local used=0; for _,n in ipairs(p.attrs) do used+=n-1 end
    return (P.level(p.xp)-1+(p.talents and p.talents.legacyCredit or 0))*2-used
end
function P.change(p,i,d)
    if not int(i,1,#P.attributes) or (d~=1 and d~=-1) then return nil end
    if d>0 and P.points(p)<=0 or not int(p.attrs[i]+d,1,(d<0 and P.hardCap or P.cap)) then return nil end
    local next=P.copy(p); next.attrs[i]+=d; return next
end
function P.award(p,kills,damage,questKey,mods)
    if not int(kills,0,1000) or not int(damage,0,1000000) then return nil,0 end
    local q=questKey~=nil
    if q and (not int(questKey,1,4294967295) or p.questIds[questKey]) then return nil,0 end
    local next=P.copy(p)
    if q then
        if #next.questOrder>=320 then local old=table.remove(next.questOrder,1); next.questIds[old]=nil end
        next.questIds[questKey]=true; table.insert(next.questOrder,questKey); next.quests=math.min(1000000000,next.quests+1)
    end
    next.kills=math.min(1000000000,next.kills+kills)
    next.damage=math.min(1000000000,next.damage+damage)
    mods=mods or {}
    local gain=math.round(((kills*P.killXP+damage)*(1+(mods.xpCombat or 0))+(q and P.questXP*(1+(mods.xpQuest or 0)) or 0))*P.rate*(1+math.min(.45,(mods.xpAll or 0)+(mods.hordeXP or 0)))*(1+math.clamp((mods.armorXP or 0)+(mods.equipmentXP or 0),0,4))*(1+(mods.artifactXP or 0)))
    next.xp=math.max(p.xp,math.min(P.maxXP,next.xp+gain))
    if next.talents and P.talents then next.talents=P.talents:sync(next.talents,P.level(next.xp)) end
    return next,next.xp-p.xp
end
local function encodeLegacy(p)
    local attrs={}; for _,a in ipairs(p.attrs) do table.insert(attrs,tostring(a)) end
    local hex={}; for _,id in ipairs(p.questOrder) do table.insert(hex,string.format("%08X",id)) end
    return "FIELDKIT_PROGRESS_1\n"..table.concat({p.xp,p.kills,p.damage,p.quests},",").."\n"..table.concat(attrs,",").."\n"..table.concat(hex,",")
end
function P.encode(p)
    local old=encodeLegacy(p)
    if (p.karma or 0)~=0 then old=old..string.format("\nFIELDKIT_KARMA,%d",p.karma) end
    if p.frReceipt then old=old..string.format("\nFIELDKIT_FRACTURE_XP,%d,%d",p.frReceipt.id,p.frReceipt.gain) end
    if p.talents and P.talents then return old.."\nFIELDKIT_TALENTS_1\n"..P.talents:encode(p.talents) end
    return old
end
function P.decode(s)
    if s==nil then return P.new() end
    if type(s)~="string" or #s>17000 then return nil end
    local ledger=nil
    local base,tail=s:match("^(.-)\nFIELDKIT_TALENTS_1\n(.+)$")
    if base then
        if not P.talents then return nil end
        ledger=P.talents:decode(tail)
        if not ledger then return nil end
        s=base
    end
    local receipt
    local legacy,id,gain=s:match("^(.-)\nFIELDKIT_FRACTURE_XP,(%d+),(%d+)$")
    if legacy then
        id,gain=tonumber(id),tonumber(gain)
        if not int(id,1,4294967295) or not int(gain,0,1000000) then return nil end
        receipt={id=id,gain=gain};s=legacy
    end
    local karma=0
    local original,k=s:match("^(.-)\nFIELDKIT_KARMA,([%-]?%d+)$")
    if original then karma=tonumber(k);if not int(karma,-1000,1000) then return nil end;s=original end
    if #s>4096 then return nil end
    local a,b,c,d,attrs,quests=s:match("^FIELDKIT_PROGRESS_1\n(%d+),(%d+),(%d+),(%d+)\n([%d,]+)\n([%x,]*)$")
    a,b,c,d=tonumber(a),tonumber(b),tonumber(c),tonumber(d)
    if not int(a,0,P.threshold[P.hardCap]) or not int(b,0,1e9) or not int(c,0,1e9) or not int(d,0,1e9) or not attrs then return nil end
    local p={karma=karma,xp=a,kills=b,damage=c,quests=d,attrs={},questIds={},questOrder={},talents=ledger,frReceipt=receipt}
    for n in attrs:gmatch("%d+") do n=tonumber(n); if not int(n,1,P.hardCap) then return nil end; table.insert(p.attrs,n) end
    if #p.attrs==8 then p.attrs[9]=1;s=s:gsub("\n([%d,]+)\n([%x,]*)$","\n%1,1\n%2") end
    if #p.attrs~=#P.attributes or P.points(p)<0 then return nil end
    local n=0
    for h in quests:gmatch("[^,]+") do
        local v=tonumber(h,16)
        if #h~=8 or not int(v,1,4294967295) or p.questIds[v] then return nil end
        p.questIds[v]=true; table.insert(p.questOrder,v); n+=1
    end
    if n>320 or n~=math.min(d,320) or encodeLegacy(p)~=s then return nil end
    return p
end
local function fromHex(s)
    if type(s)~="string" or #s~=32 or not s:match("^%x+$") then return nil end
    return (s:gsub("..",function(b) return string.char(tonumber(b,16)) end))
end
-- Mod ranks remain 1..1000, independently of small native fitness enums.
-- Additive +0.05 percent per purchased rank; reduction effects use the inverse.
P.effectLabels={"MELEE","MAX STAMINA","FOCUS CHARGE","MAX HEALTH","STAMINA USE","SHOT SPREAD","NOISE","DRIVE TORQUE","RUN SPEED"}
function P.bonus(rank) return (math.clamp(rank,1,1000)-1)*0.0005+math.max(0,math.clamp(rank,1,P.hardCap)-1000)*0.00005 end
function P.rankTarget(base,rank,cap)
    if rank==1 or base>=cap then return base end
    return math.min(cap,base+math.ceil(base*P.bonus(rank)))
end
function P.effectText(i,rank)
    if i==3 then return string.format("+%.3f / SEC", (math.min(rank,1000)-1)*0.002+math.max(0,rank-1000)*0.0002) end
    local pct=P.bonus(rank)*100
    if (i==5 or i==6 or i==7) and pct>0 then pct=-pct/(1+P.bonus(rank)) end
    return string.format("%+.2f%% %s",pct,P.effectLabels[i])
end
-- Slot 0 and these read signatures are verified in the supplied VISE
-- profile. A failed availability query must not hide a valid meter.
function P.focusRead(call,ped)
    local ok,en=call("PLAYER::IS_SPECIAL_ABILITY_ENABLED","h,i32->b",ped,0)
    local om,m=call("PLAYER::_GET_PLAYER_SPECIAL_ABILITY_METER","h,i32->f32",ped,0)
    local enabled=nil
    if ok and type(en)=="boolean" then enabled=en end
    if not om or not finite(m) or m<0 or m>100 then m=nil end
    return m,enabled
end
-- Actual live entity changes only; no guessed fitness enum or managed-script
-- writes. Keep original ped values, never accumulate bonuses on themselves.
function P.effects(host,call)
    local e={ped=nil,char=nil,props={},global={},vehicle=nil,vehicleValue=nil,clock=0,focusClock=0,status={},active=false,time=0}
    local function valid(h) return type(h)=="string" and host.native.handle_valid(h) end
    -- Use the same entity maximum as the medical and healing subsystems.
    -- Ped and entity maximums can disagree; do not report the ped request as HP.
    local function readCap(name,sig,ped,...)
        local ok,v=call(name,sig,ped,...)
        if ok and finite(v) and v>=1 and v<=10000 then return v end
    end
    local function cap(ped)
        return readCap("ENTITY::GET_ENTITY_MAX_HEALTH","h,b->i32",ped,false)
    end
    local function pedCap(ped)
        return readCap("PED::GET_PED_MAX_HEALTH","h->i32",ped)
    end
    local function get(def,ped)
        if def.i==4 then return cap(ped) or pedCap(ped) end
        local ok,v
        if def.attr then ok,v=call("ATTRIBUTE::GET_ATTRIBUTE_RANK","h,i32->i32",ped,def.attr)
        else ok,v=call(def.get,def.integer and "h->i32" or "h->f32",ped) end
        if ok and finite(v) and v>=def.low and v<=def.high then return v end
    end
    local function put(def,ped,v,pedTarget)
        if def.attr then return call("ATTRIBUTE::SET_ATTRIBUTE_BASE_RANK","h,i32,i32->",ped,def.attr,v) end
        if def.i~=4 then return call(def.set,def.integer and "h,i32->" or "h,f32->",ped,v) end
        local entityBefore=cap(ped)
        local prior=entityBefore or pedCap(ped)
        local ok,hp=call("ENTITY::GET_ENTITY_HEALTH","h->i32",ped)
        local wrote=call(def.set,"h,i32->",ped,pedTarget or v)
        local actual=cap(ped)
        -- This is the existing FieldKit companion/outbreak ABI, not a guessed
        -- setter. Only correct the entity side if we can read it back.
        if entityBefore and actual and actual~=v then
            local corrected=call("ENTITY::SET_ENTITY_MAX_HEALTH","h,i32->",ped,v)
            wrote=wrote or corrected
            actual=cap(ped)
        end
        actual=actual or (not entityBefore and pedCap(ped))
        if not wrote or not actual or not prior or not ok or not finite(hp) or hp<=0 then return wrote end
        local read,after=call("ENTITY::GET_ENTITY_HEALTH","h->i32",ped)
        -- Keep genuinely full HP full; never heal an injured player just by
        -- changing equipment. Use actual readback, not a potentially rejected cap.
        local target=hp>=prior and actual or math.min(hp,actual)
        if read and finite(after) and after>0 then
            if after~=target then
                call("ENTITY::SET_ENTITY_HEALTH","h,i32,u64,u64,b,b->",ped,target,"0x0000000000000000","0x0000000000000000",false,false)
                read,after=call("ENTITY::GET_ENTITY_HEALTH","h->i32",ped)
            end
            if read and after==target then e.healthChange={ped=ped,before=hp,after=after} end
        end
        return wrote
    end
    function e:menuHurt(ped,previous,current)
        local q=self.healthChange;self.healthChange=nil
        return previous~=nil and current<previous and not (q and q.ped==ped and q.before==previous and q.after==current)
    end
    local function same(a,b) return a~=nil and b~=nil and math.abs(a-b)<0.00002 end
    local function restored(def,ped,old)
        return same(get(def,ped),old.base) and (def.i~=4 or not old.pedBase or same(pedCap(ped),old.pedBase))
    end
    local defs={
        {i=1,attr=29,low=0,high=100},
        {i=2,attr=31,low=1,high=1000},
        {i=4,get="PED::GET_PED_MAX_HEALTH",set="PED::SET_PED_MAX_HEALTH",integer=true,low=1,high=10000,cap=1000},
        {i=5,get="PED::_GET_STAMINA_DEPLETION_MULTIPLIER",set="PED::_SET_STAMINA_DEPLETION_MULTIPLIER",low=0,high=2},
    }
    local globals={
        {i=6,name="PLAYER::_SET_PLAYER_SHOT_INACCURACY_MODIFIER"},
        {i=7,name="PLAYER::SET_PLAYER_NOISE_MULTIPLIER"},
    }
    function e:resetVehicle()
        if not self.vehicle then return true end
        if not valid(self.vehicle) or call("VEHICLE::SET_VEHICLE_CHEAT_POWER_INCREASE","h,f32->",self.vehicle,1.0) then
            self.vehicle=nil; self.vehicleValue=nil; return true
        end
        return false
    end
    function e:reset()
        self.active=false; self.focusClock=0; self.clock=0; self.status={}
        if not host.native.available() then return false end
        if self.ped and valid(self.ped) then
            for _,def in ipairs(defs) do
                local old=self.props[def.i]
                if old then
                    local current=get(def,self.ped)
                    -- If the game or another mod has replaced our value, don't
                    -- overwrite that new value. Retry only unavailable reads.
                    if current~=nil then
                        local owned=same(current,old.last) or same(current,old.pending)
                        if not owned or restored(def,self.ped,old) or (put(def,self.ped,old.base,old.pedBase) and restored(def,self.ped,old)) then self.props[def.i]=nil end
                    end
                end
            end
        else self.props={} end
        for _,def in ipairs(globals) do
            if self.global[def.i] and call(def.name,"i32,f32->",0,1.0) then self.global[def.i]=nil end
        end
        self:resetVehicle()
        if not next(self.props) and not next(self.global) and not self.vehicle then self.ped=nil; self.char=nil; return true end
        return false
    end
    function e:tick(ped,char,p,dt,enabled,charge,accuracy,mods)
        mods=mods or {}
        if not enabled or not p or not valid(ped) then self:reset(); return end
        if self.ped and (self.ped~=ped or self.char~=char) then
            if not self:reset() then return end
        end
        self.ped=ped; self.char=char; self.active=true
        self.clock+=dt; self.focusClock+=dt;self.time+=dt
        if self.clock>=0.25 or dt==0 then
            self.clock=0
            for _,def in ipairs(defs) do
                local rank=p.attrs[def.i]
                local extra=def.i==2 and (mods.maxStamina or 0) or def.i==4 and (mods.maxHealth or 0) or def.i==5 and (mods.staminaUse or 0) or 0
                local old=self.props[def.i]
                if rank>1 or extra>0 or old then
                    local current=get(def,ped)
                    if current~=nil then
                        if old and old.pending~=nil then
                            -- Unknown post-write state: never infer a new base from
                            -- a possible partially applied upgrade.
                            if same(current,old.pending) or same(current,old.last) then old.last=current; old.pending=nil
                            else self.status[def.i]="READBACK UNCERTAIN"; continue end
                        end
                        if not old or not same(current,old.last) then
                            old={base=current,last=current}; self.props[def.i]=old
                            if def.i==4 then old.pedBase=pedCap(ped) end
                            if def.i==2 then local a,v=call("PED::_GET_PED_MAX_STAMINA","h->f32",ped);if a and finite(v) and v>0 then old.capacity=v end end
                        end
                        local limit=def.i==4 and mods.artifactHP and 10000 or def.cap or def.high
                        local target=(def.attr or def.integer) and P.rankTarget(old.base,rank,limit) or old.base/(1+P.bonus(rank))
                        if extra>0 then
                            if def.attr or def.integer then target=math.max(old.base,math.min(limit,math.ceil(target+old.base*extra)))
                            else target=math.max(0,target*(1-extra)) end
                        end
                        local targetChanged=old.target~=target
                        old.target=target
                        local restoring=rank==1 and extra==0
                        local mismatch=not same(current,target) or (restoring and def.i==4 and old.pedBase and not same(pedCap(ped),old.pedBase))
                        if mismatch then
                            if not (def.i==4 and not targetChanged and dt~=0 and self.time<(old.retryAt or 0)) then
                            if put(def,ped,target,def.i==4 and rank==1 and extra==0 and old.pedBase or nil) then
                                local observed=get(def,ped)
                                if observed~=nil then old.last=observed else old.pending=target end
                                self.status[def.i]=same(observed,target) and (def.i==4 and not cap(ped) and "PED CAP ONLY" or "LIVE") or "NOT CONFIRMED"
                                if def.i==4 then old.retryAt=self.time+1 end
                            else self.status[def.i]="NATIVE REFUSED";if def.i==4 then old.retryAt=self.time+1 end end
                            end
                        else self.status[def.i]=def.i==4 and not cap(ped) and "PED CAP ONLY" or "LIVE" end
                        if restoring and restored(def,ped,old) then self.props[def.i]=nil end
                    else self.status[def.i]="UNAVAILABLE" end
                else self.status[def.i]=nil end
            end
            for _,def in ipairs(globals) do
                local rank=p.attrs[def.i]
                local extra=def.i==6 and (mods.accuracy or 0) or (mods.noise or 0)
                local workshop=def.i==6 and (accuracy or 0)*0.05 or 0
                local target=(1-math.clamp(extra,0,1))/(1+P.bonus(rank)+workshop)
                if rank>1 or extra>0 or workshop>0 or self.global[def.i] then
                    if not same(self.global[def.i],target) then
                        if call(def.name,"i32,f32->",0,target) then
                            self.global[def.i]=(rank>1 or extra>0 or workshop>0) and target or nil
                            self.status[def.i]=rank>1 and "REQUESTED" or nil
                        else self.status[def.i]="NATIVE REFUSED" end
                    end
                end
            end
            local targetVehicle=nil
            if p.attrs[8]>1 or (mods.torque or 0)>0 then
                local ok,v=call("PED::GET_VEHICLE_PED_IS_USING","h,b->h",ped,false)
                if ok and valid(v) then
                    local od,driver=call("VEHICLE::GET_PED_IN_VEHICLE_SEAT","h,i32->h",v,-1)
                    if od and driver==ped then targetVehicle=v end
                end
            end
            if self.vehicle and self.vehicle~=targetVehicle then self:resetVehicle() end
            if targetVehicle and (not self.vehicle or self.vehicle==targetVehicle) then
                local target=1+P.bonus(p.attrs[8])+(mods.torque or 0)
                if self.vehicle~=targetVehicle or not same(self.vehicleValue,target) then
                    if call("VEHICLE::SET_VEHICLE_CHEAT_POWER_INCREASE","h,f32->",targetVehicle,target) then
                        self.vehicle=targetVehicle; self.vehicleValue=target; self.status[8]="REQUESTED"
                    else self.status[8]="NATIVE REFUSED" end
                end
            elseif not self.vehicle then self.status[8]=p.attrs[8]>1 and "WHEN DRIVING" or nil end
        end
        -- Only recharge the real unlocked Focus ability outside its active use.
        -- A refund stops future charge; it never wipes already earned meter.
        if self.focusClock>=(mods.angel and .1 or .5) then
            local step=math.min(self.focusClock,0.75); self.focusClock=0
            if charge and (mods.angel or p.attrs[3]>1 or (mods.focus or 0)>0) then
                local m,en=P.focusRead(call,ped)
                local oa,using=call("PLAYER::IS_SPECIAL_ABILITY_ACTIVE","h,i32->b",ped,0)
                if en==true and (mods.angel or (oa and using==false)) and m~=nil and m<100 then
                    local delta=mods.angel and 100-m or math.min(100-m,((math.min(p.attrs[3],1000)-1)*0.002+math.max(0,p.attrs[3]-1000)*0.0002+(mods.focus or 0))*step)
                    if call("PLAYER::_CHANGE_PED_SPECIAL_ABILITY_METER","h,i32,f32,b,b->",ped,0,delta,true,false) then
                        local ov,after=call("PLAYER::_GET_PLAYER_SPECIAL_ABILITY_METER","h,i32->f32",ped,0)
                        self.status[3]=ov and finite(after) and after>m and "LIVE" or "NOT CONFIRMED"
                    else self.status[3]="NATIVE REFUSED" end
                else self.status[3]=en==false and "FOCUS LOCKED" or en==nil and "FOCUS AVAILABILITY UNKNOWN" or m==nil and "FOCUS READBACK UNAVAILABLE" or "IDLE / FULL" end
            elseif p.attrs[3]==1 then self.status[3]=nil end
        end
    end
    return e
end
-- Each active protagonist binds an independent save blob, using the same verified
-- story generation / local storage fallback as FieldKit's backpack.
function P.runtime(host,call,notify)
    local r={data=nil,ready=false,player=nil,char=nil,key=nil,mode=nil,gen=nil,profile={},seen={},baseline=nil,
        inbox=nil,requestClock=0,bridgeAge=99,profileClock=0,questClock=0,sessionTime=0,
        previousMission=nil,missionStart=nil,missionBefore=nil,missionPending=false,settle=0,priorNodes=nil,
        hud=P.newHud(),effects=P.effects(host,call),pendingKills=0,pendingDamage=0,questInbox={},retryClock=0}
    local function resetObservation()
        r.seen={}; r.baseline=nil; r.inbox=nil; r.previousMission=nil; r.missionStart=nil
        r.missionBefore=nil; r.missionPending=false; r.settle=0; r.priorNodes=nil; r.pendingKills=0; r.pendingDamage=0; r.pendingKarma=0; r.questInbox={}
    end
    function r:clear()
        self.effects:reset(); resetObservation(); self.data=nil; self.ready=false; self.player=nil; self.char=nil; self.key=nil; self.mode=nil; self.gen=nil; self.profile={}; self.bridgeAge=99; self.hud=P.newHud();self.talentStatus=nil;self.migrationRetryAt=nil
    end
    function r:save(p)
        if not p or not self.key or not self.mode then return false end
        local blob=P.encode(p)
        if #blob>4096 then return false end
        local ok,v
        if self.mode=="story" then ok,v=pcall(host.gameui.save_set,self.key,self.gen,blob)
        else ok,v=pcall(host.storage.set,self.key,blob) end
        if ok and v==true then self.data=p; self.ready=true; return true end
        return false
    end
    function r:adjustKarma(delta)
        if not self.ready or not self.data or not int(delta,-1000,1000) then return false end
        local n=P.copy(self.data);n.karma=math.clamp((n.karma or 0)+delta,-1000,1000)
        return self:save(n)
    end
    function r:bind(player,char,mode,gen,packReady)
        if self.player~=player or self.char~=char or self.mode~=mode or self.gen~=gen then
            self:clear(); self.player=player; self.char=char; self.mode=mode; self.gen=gen
            if P.characters[char] then self.key=string.format("fieldkit.progress.%08X",char) end
        end
        if not packReady or not self.key or not mode then self.ready=false;self.talentStatus="Waiting for verified character and backpack save";return end
        if self.ready and (not P.talents or (self.data and self.data.talents) or self.sessionTime<(self.migrationRetryAt or 0)) then return end
        local ok,payload,g,reason
        if mode=="story" then
            ok,g,payload,reason=pcall(host.gameui.save_get,self.key)
            if not ok or g~=gen or reason=="not_read" then self.talentStatus="Waiting for story-save generation";return end
        else ok,payload=pcall(host.storage.get,self.key); if not ok then return end end
        local p=P.decode(payload)
        if not p then self.talentStatus="Progression save unreadable; no changes made";self.ready=false;return end
        if P.talents and not p.talents then
            -- Preserve the exact original progression before the first format upgrade.
            if payload~=nil then
                local saved,result
                local key=self.key..".pre_talents"
                if self.mode=="story" then saved,result=pcall(host.gameui.save_set,key,self.gen,payload)
                else saved,result=pcall(host.storage.set,key,payload) end
                if not saved or result~=true then
                    self.talentStatus="Talent migration backup refused; existing attributes preserved"
                    self.data=p;self.ready=true;self.migrationRetryAt=self.sessionTime+5;return
                end
            end
            p.talents=P.talents:newLedger(P.level(p.xp))
            if not self:save(p) then
                self.talentStatus="Talent save refused; retrying without erasing existing progression"
                p.talents=nil;self.data=p;self.ready=payload~=nil;self.migrationRetryAt=self.sessionTime+5;return
            end
            self.talentStatus=nil
            return
        end
        if p.talents and P.talents then p.talents=P.talents:sync(p.talents,P.level(p.xp)) end
        if payload==nil then if not self:save(p) then return end else self.data=p; self.ready=true end
    end
    function r:backup()
        if not self.ready or not self.data or not self.key then return false end
        local key=self.key..".backup"
        local ok,v
        if self.mode=="story" then ok,v=pcall(host.gameui.save_set,key,self.gen,P.encode(self.data))
        else ok,v=pcall(host.storage.set,key,P.encode(self.data)) end
        return ok and v==true
    end
    function r:saveTalent(t,prestige)
        if not self.ready or not t then return false end
        local n=P.copy(self.data);n.talents=t
        if prestige then n.xp=0 end
        if not self:save(n) then return false end
        if prestige then resetObservation();self.hud=P.newHud(0) end
        return true
    end
    function r:change(i,d)
        if not self.ready then return false end
        local next=P.change(self.data,i,d)
        if not next then notify(d>0 and "No available points or stat at cap" or "Stat already at base"); return false end
        if not self:save(next) then notify("Character save refused"); return false end
        return true
    end
    function r:fractureAward(id,amount)
        if not self.ready or not self.data or not int(id,1,4294967295) or not int(amount,0,1000000) then return false end
        local p=self.data
        if p.frReceipt and p.frReceipt.id==id then return true,p.frReceipt.gain end
        local n=P.copy(p);n.xp=math.max(p.xp,math.min(P.maxXP,p.xp+amount));n.frReceipt={id=id,gain=n.xp-p.xp}
        if n.talents and P.talents then n.talents=P.talents:sync(n.talents,P.level(n.xp)) end
        if not self:save(n) then return false end
        if n.xp>p.xp then P.hudAward(self.hud,p.xp,n.xp) end
        return true,n.frReceipt.gain
    end
    function r:queueQuest(id)
        if not self.ready or not int(id,1,4294967295) or self.data.questIds[id] then return false end
        self.questInbox[id]=true; return true
    end
    function r:externalQuest(payload)
        -- Explicit completion from a local quest mod. Never trusts arbitrary XP amounts.
        if self.enabled~=false and type(payload)=="table" and payload.character==self.char and type(payload.id)=="string" and #payload.id>0 and #payload.id<=100 then
            self:queueQuest(host.joaat("fieldkit.quest:"..payload.id))
        end
    end
    function r:receive(payload)
        if type(payload)~="table" or fromHex(payload.player)~=self.player or type(payload.peds)~="table" or #payload.peds>64 then return end
        self.inbox=payload.peds; self.bridgeAge=0
    end
    local function equalSource(src,player,vehicle) return type(src)=="string" and (src==player or (vehicle and src==vehicle)) end
    local function sampleCombat()
        local list=r.inbox or {}; r.inbox=nil
        local ok,now=call("MISC::GET_GAME_TIMER","->i32")
        if not ok or not finite(now) then now=nil end
        local first=r.baseline==nil
        if first then r.baseline=now or 0 end
        local veh=nil
        local ov,v=call("PED::GET_VEHICLE_PED_IS_USING","h,b->h",r.player,false)
        if ov and type(v)=="string" and host.native.handle_valid(v) then
            local od,driver=call("VEHICLE::GET_PED_IN_VEHICLE_SEAT","h,i32->h",v,-1)
            if od and driver==r.player then veh=v end
        end
        local handles={}
        for _,s in ipairs(list) do local h=fromHex(s); if h and h~=r.player and host.native.handle_valid(h) then handles[h]=true end end
        -- Supplement nearby enumeration with long-range aimed peds, through
        -- the same managed 16-byte handle output the trainer uses.
        local oi,id=call("PLAYER::PLAYER_ID","->u64")
        if type(id)=="string" then id=tonumber(id) end
        if oi and int(id,0,255) then
            local out=buffer.create(16)
            local ot,target=call("PLAYER::GET_ENTITY_PLAYER_IS_FREE_AIMING_AT","i32,buf->b",id,out)
            if not ot or target~=true then ot,target=call("PLAYER::GET_PLAYER_TARGET_ENTITY","i32,buf->b",id,out) end
            if ot and target==true then
                local h=buffer.readstring(out,0,16)
                if h~=r.player and host.native.handle_valid(h) then
                    local op,ped=call("ENTITY::IS_ENTITY_A_PED","h->b",h)
                    if op and ped==true then handles[h]=true end
                end
            end
        end
        -- Track previously seen living targets briefly so their death can still be
        -- observed if the nearby list removes them. Expire dead records only after
        -- entity destruction (same handle generation cannot be credited twice).
        local nearby=table.clone(handles)
        for h,p in pairs(r.seen) do
            if r.sessionTime-p.at>4 and not p.dead then r.seen[h]=nil
            elseif not p.dead then handles[h]=true
            elseif r.sessionTime-p.at>1 then
                local oe,exists=call("ENTITY::DOES_ENTITY_EXIST","h->b",h)
                if oe and exists==false then r.seen[h]=nil else p.at=r.sessionTime end
            end
        end
        local sampled=0
        for h in pairs(handles) do
            if sampled>=120 then break end; sampled+=1
            local prev=r.seen[h]
            if prev and prev.dead then continue end
            local oe,exists=call("ENTITY::DOES_ENTITY_EXIST","h->b",h)
            if not oe or exists~=true then r.seen[h]=nil; continue end
            local od,dead=call("ENTITY::IS_ENTITY_DEAD","h->b",h)
            local oh,hp=call("ENTITY::GET_ENTITY_HEALTH","h->i32",h)
            if not od or type(dead)~="boolean" or not oh or not finite(hp) or hp<0 or hp>100000 then continue end
            local oa,arm=call("PED::_GET_PED_TOTAL_ARMOUR","h->f32",h)
            local total=hp+(oa and finite(arm) and math.clamp(arm,0,100000) or 0)
            local killedByPlayer=false
            local environmental=r.environmentalDeath and r.environmentalDeath(h)
            if dead and not first and not environmental then
                local recent=prev and not prev.dead
                if not recent and now and r.baseline>0 then
                    local ot,t=call("PED::GET_PED_TIME_OF_DEATH","h->u32",h)
                    recent=ot and finite(t) and t>=r.baseline and t<=now and now-t<=1000
                end
                if recent then
                    local os,killer=call("PED::GET_PED_SOURCE_OF_DEATH","h->h",h)
                    if os and equalSource(killer,r.player,veh) then
                        r.pendingKills+=1; killedByPlayer=true
                        if r.artifactKill then r.artifactKill() end
                        local a,human=call("PED::IS_PED_HUMAN","h->b",h)
                        if a and human==true then
                            local inf=(r.isInfected and r.isInfected(h)) or (prev and prev.infected)
                            r.pendingKarma=math.clamp((r.pendingKarma or 0)+(inf and -8 or 15),-1000,1000)
                        end
                    end
                    if r.lootActive and r.onEnemyDeath then
                        local hostile=(r.classifyEnemy and r.classifyEnemy(h)) or (prev and prev.hostile)
                        if hostile then r.onEnemyDeath(h,hostile) end
                    end
                end
            end
            if prev and total<prev.hp and not environmental then
                local os,src=call("ENTITY::GET_LAST_ENTITY_TO_DAMAGE_ENTITY","h->h",h)
                if killedByPlayer or (os and equalSource(src,r.player,veh)) then r.pendingDamage+=math.clamp(math.floor(prev.hp-total),0,1000) end
                local loss=math.max(0,prev.hp-total)
                if not dead and os and src==r.player and r.criticalHit and prev.health and prev.health>hp then
                    local dealt=r.criticalHit(h,prev.health-hp) or 0
                    hp=math.max(0,hp-dealt);total=math.max(0,total-dealt);r.pendingDamage+=math.clamp(math.floor(dealt),0,1000)
                end
                if not dead and os and r.artifactHit then local dealt=r.artifactHit(h,loss,src) or 0;total=math.max(0,total-dealt);hp=math.max(0,hp-dealt) end
            end
            local hostile=not dead and r.lootActive and r.classifyEnemy and r.classifyEnemy(h) or (prev and prev.hostile)
            r.seen[h]={hp=total,health=hp,dead=dead,hostile=hostile,infected=(r.isInfected and r.isInfected(h)) or (prev and prev.infected),at=(nearby[h] or dead or not prev) and r.sessionTime or prev.at}
        end
        -- Bounded state even across dense crowds / repeated world streaming.
        local count=0; for _ in pairs(r.seen) do count+=1 end
        if count>512 then r.seen={}; r.baseline=nil end
    end
    local function snapshotNodes()
        local story=host.story
        if not story or not story.flow_active_count or not story.flow_active_node or not story.list_missions then return nil end
        if not r.catalog then
            local ok,list=pcall(story.list_missions)
            if not ok or type(list)~="table" then return nil end
            r.catalog={}; for _,m in ipairs(list) do if int(m.node,1,4294967295) and m.title then r.catalog[m.node]=true end end
        end
        local ok,n=pcall(story.flow_active_count)
        if not ok or not int(n,0,512) then return nil end
        local out={}
        for i=0,n-1 do local yes,h=pcall(story.flow_active_node,i); if not yes or not int(h,1,4294967295) then return nil end; out[h]=true end
        return out
    end
    local function questTick(mission,alive,dt)
        if mission==nil or not alive then r.missionPending=false; r.previousMission=nil; r.missionStart=nil; r.missionBefore=nil; r.settle=0; r.priorNodes=nil; return end
        r.questClock+=dt
        if r.questClock<1 then return end
        r.questClock=0
        local nodes=snapshotNodes()
        if mission and host.story and host.story.flow_status then
            local ok,st=pcall(host.story.flow_status)
            if ok and (st=="queued" or st=="running") then r.missionJump=true end
        end
        if mission and r.previousMission==false then
            r.missionStart=r.sessionTime; r.missionBefore=r.priorNodes or nodes; r.missionPending=false
            r.missionJump=false
            if host.story and host.story.flow_status then local ok,st=pcall(host.story.flow_status); r.missionJump=ok and (st=="queued" or st=="running") end
        elseif not mission and r.previousMission==true and r.missionStart and r.sessionTime-r.missionStart>=3 then
            r.settle=3
        end
        if not mission and r.settle>0 then
            r.settle-=1
            if r.settle<=0 then
                local removed,count,added=nil,0,0
                if nodes and r.missionBefore then
                    for h in pairs(r.missionBefore) do if not nodes[h] and r.catalog[h] then removed=h; count+=1 end end
                    for h in pairs(nodes) do if not r.missionBefore[h] then added+=1 end end
                end
                -- A flow jump completing is not proof of quest success. Award
                -- only one recognized removed node with positive graph advancement;
                -- otherwise let the player explicitly confirm the completed quest.
                local jumping=false
                if host.story and host.story.flow_status then
                    local ok,s=pcall(host.story.flow_status); jumping=ok and (s=="queued" or s=="running")
                end
                if not jumping and not r.missionJump and count==1 and added>0 then r:queueQuest(removed)
                else r.missionPending=true end
                r.missionStart=nil; r.missionBefore=nil
            end
        end
        r.previousMission=mission
        if not mission then r.priorNodes=nodes end
    end
    function r:confirmMission()
        if not self.ready or not self.missionPending then return false end
        -- Persist a distinct manually confirmed quest ID; never automatically
        -- credit a simple mission-active flag transition.
        local id=host.joaat("fieldkit.confirmed:"..self.char..":"..(self.data.quests+1))
        if self:queueQuest(id) then self.missionPending=false; return true end
        return false
    end
    function r:readProfile(wallet)
        local identity=P.characters[self.char]; if not identity or not self.player or not host.native.handle_valid(self.player) then self.profile={}; return end
        local t={name=identity.name,cash=wallet}
        for _,v in ipairs({
            {"health","ENTITY::GET_ENTITY_HEALTH","h->i32",0,10000},
            {"pedMaxHealth","PED::GET_PED_MAX_HEALTH","h->i32",1,10000},
            {"stamina","PED::_GET_PED_STAMINA","h->f32",0,10000},
            {"maxStamina","PED::_GET_PED_MAX_STAMINA","h->f32",1,10000},
            {"staminaUse","PED::_GET_STAMINA_DEPLETION_MULTIPLIER","h->f32",0,2},
            {"armor","PED::_GET_PED_TOTAL_ARMOUR","h->f32",0,100000},
        }) do
            local o,n=call(v[2],v[3],self.player)
            if o and finite(n) and n>=v[4] and n<=v[5] then t[v[1]]=n end
        end
        local ohp,max=call("ENTITY::GET_ENTITY_MAX_HEALTH","h,b->i32",self.player,false)
        if ohp and finite(max) and max>=1 and max<=10000 then t.maxHealth=max;t.entityMaxHealth=max
        else t.maxHealth=t.pedMaxHealth end
        t.focusMeter,t.focusEnabled=P.focusRead(call,self.player)
        local ok,value=call("PLAYER::_GET_STORY_CHARACTER_TEMPERAMENT_VALUE","i32->f32",identity.key)
        if ok and finite(value) and value>=-100.1 and value<=10.1 then
            local ol,l=call("PLAYER::_GET_STORY_CHARACTER_TEMPERAMENT_LEVEL","u32->i32",identity.key)
            local oc,c=call("PLAYER::_GET_STORY_CHARACTER_TEMPERAMENT_CONDITION","u32->i32",identity.key)
            t.morality=value
            t.tier=oc and c==3 and "Irredeemable" or (ol and ({[7]="Professional",[5]="Hardened",[4]="Violent",[2]="Psycho"})[l]) or (value>-11 and "Professional" or value>-41 and "Hardened" or value>-71 and "Violent" or "Psycho")
        end
        local oh,h=call("PED::_GET_PED_HEIGHT","h->f32",self.player)
        if oh and finite(h) then if h>=0.5 and h<=3 then t.height=math.round(h*100) elseif h>=50 and h<=250 then t.height=math.round(h) end end
        for _,v in ipairs({{"weightRank",14,100},{"muscle",29,100},{"healthRank",30,1000},{"staminaRank",31,1000}}) do
            local oa,a=call("ATTRIBUTE::GET_ATTRIBUTE_RANK","h,i32->i32",self.player,v[2])
            if oa and int(a,0,v[3]) then t[v[1]]=a end
        end
        for i,key in ipairs({0xBA36579A,0x151FA137,0xE391E9E5}) do
            local id,out=buffer.create(16),buffer.create(8)
            buffer.writeu32(id,0,0x29BF0DEE); buffer.writeu32(id,4,key); buffer.writeu32(id,8,identity.scope); buffer.writeu32(id,12,0xFFFFFFFF)
            local ov,v=call("STATS::STAT_ID_IS_VALID","buf->b",id)
            if ov and v==true then
                local os,s=call("STATS::STAT_ID_GET_INT","buf,buf->b",id,out)
                local lv=buffer.readi32(out,0)
                if os and s==true and int(lv,0,(i==1 and self.char==0xD058819F) and 4 or 3) then t["fitness"..i]=lv+1 end
            end
        end
        self.profile=t
    end
    function r:tick(dt,canObserve,mission,alive,enabled)
        if enabled==false and not self.lootActive and not self.isInfected then resetObservation(); self.hud=P.newHud(self.data and self.data.xp or nil); return end
        self.sessionTime+=dt; self.bridgeAge+=dt
        if not self.ready and not self.lootActive then return end
        if enabled~=false and self.ready then self.hud=P.hudTick(self.hud,self.data.xp,dt) end
        if canObserve and alive then
            self.requestClock+=dt
            if self.requestClock>=0.20 then
                self.requestClock=0
                if host.events and host.events.emit then pcall(host.events.emit,"fieldkit.progress.scan") end
                sampleCombat()
            elseif self.inbox then sampleCombat() end
        else
            self.inbox=nil; self.seen={}; self.baseline=nil
        end
        if not self.ready then return end
        if enabled==false then
            if (self.pendingKarma or 0)~=0 and self:adjustKarma(self.pendingKarma) then self.pendingKarma=0 end
            self.pendingKills=0;self.pendingDamage=0;self.questInbox={};self.previousMission=nil;self.missionPending=false;return
        end
        questTick(mission,alive,dt)
        self.retryClock+=dt
        if self.retryClock<0.25 then return end
        self.retryClock=0
        local k,d=math.min(self.pendingKills,1000),math.min(self.pendingDamage,1000000)
        local id=next(self.questInbox)
        if k>0 or d>0 or id or (self.pendingKarma or 0)~=0 then
            local oldXP=self.data.xp
            local oldTP=P.talents and self.data.talents and P.talents:points(self.data.talents) or 0
            local nextData,gain=P.award(self.data,k,d,id,self.talentMods)
            if nextData then nextData.karma=math.clamp((nextData.karma or 0)+(self.pendingKarma or 0),-1000,1000) end
            if nextData and self:save(nextData) then
                self.pendingKills-=k; self.pendingDamage-=d;self.pendingKarma=0
                if id then self.questInbox[id]=nil end
                if gain>0 then P.hudAward(self.hud,oldXP,nextData.xp) end
                if P.talents and nextData.talents and P.talents.config.notifications~=false then
                    local tp=P.talents:points(nextData.talents)-oldTP
                    if tp>0 then notify("Talent points earned +"..tp) end
                end
            elseif not nextData and id then self.questInbox[id]=nil end
        end
    end
    return r
end
function P.drawXP(X,cfg,rect,txt,palette,vw,vh,p)
	local hud=X.progress.hud
	local lv,frac=X.Progress.hudFrame(hud,p.xp)
	local green={0.38,0.88,0.41,1}
	local track={0.045,0.095,0.060,0.82}
	local barWidth=vw-103
	if cfg.xpHud then
		rect(12,6,barWidth,5,track,2)
		if frac>0 then rect(12,6,barWidth*frac,5,green,2) end
		txt(vw-12,1,lv>=X.Progress.cap and "LV "..lv.." MAX" or "LV "..lv,13,green,true,2)
	end
	if cfg.xpNotices and hud.noticeTime>0 then
		local alpha=math.min(1,hud.noticeTime/0.35)
		local glow={green[1],green[2],green[3],alpha}
		local ink={palette.text[1],palette.text[2],palette.text[3],alpha}
		local bg={0.015,0.025,0.018,0.76*alpha}
		local cy=vh-78
		local xpText="+"..hud.noticeXP.." XP"
		if hud.noticeLevels>0 then
			rect(vw/2-201,cy-26,402,58,bg,5)
			txt(vw/2,cy-21,"LEVEL UP  /  LEVEL "..hud.noticeLevel,20,glow,true,1)
			txt(vw/2,cy+5,xpText.."   |   +"..(hud.noticeLevels*2).." ATTRIBUTE POINTS",13,ink,true,1)
		else
			rect(vw/2-83,cy,166,29,bg,4)
			txt(vw/2,cy+5,xpText,16,glow,true,1)
		end
	end
end
return P

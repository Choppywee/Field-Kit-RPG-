-- Independent equipment milestone Codex. Every 10 equipped levels unlocks
-- one stack on the next entry; after the last entry the sequence repeats.
local T={}
local function d(name,when,stat,value,stat2,value2)
    return {name=name,when=when,stat=stat,value=value,stat2=stat2,value2=value2}
end
T.armor={
 d("Vital Plate","always","maxHealth",.006),d("Ballistic Weave","always","resist",.004),d("Field Scholar","always","xp",.009),
 d("Load Bearing","always","maxStamina",.008),d("Endurance Mesh","always","staminaUse",.006),d("Silent Fibers","always","noise",.006),
 d("Clear Mind","always","focus",.008),d("Recoil Harness","always","accuracy",.005),d("Combat Harness","always","damage",.006),
 d("Last Line","wounded","resist",.009),d("Trauma Lining","wounded","maxHealth",.009),d("Cornered Beast","wounded","damage",.012),
 d("Steady Nerves","wounded","accuracy",.009),d("Prime Condition","healthy","xp",.010),d("Survivor's Oath","outbreak","xp",.015),
 d("Containment Shell","outbreak","resist",.009),d("Horde Breaker","outbreak","damage",.010),d("Night Watch","night","xp",.012),
 d("Solar Fabric","day","maxStamina",.012),d("Pursuit Shield","wanted","resist",.008)
}
T.weapon={
 d("Sharpened Edge","always","damage",.009),d("Precision Machining","always","accuracy",.008),d("Battle Study","always","xp",.012),
 d("Defensive Grip","always","resist",.005),d("Balanced Frame","always","staminaUse",.007),
 d("Peak Performance","healthy","damage",.013),d("Controlled Breath","healthy","accuracy",.012),d("Clear Victories","healthy","xp",.018),
 d("Solid Stance","healthy","resist",.007),d("Fresh Reserve","healthy","maxStamina",.011),
 d("Last Resort","wounded","damage",.017),d("Desperate Precision","wounded","accuracy",.014),d("Hard Lessons","wounded","xp",.022),
 d("Iron Resolve","wounded","resist",.012),d("Second Wind","wounded","staminaUse",.013),
 d("Containment Force","outbreak","damage",.016),d("Horde Focus","outbreak","accuracy",.012),d("Outbreak Veteran","outbreak","xp",.028),
 d("Infected Ward","outbreak","resist",.010),d("Survival Rhythm","outbreak","focus",.025),
 d("Midnight Strike","night","damage",.013),d("Night Sight","night","accuracy",.014),d("Dark Harvest","night","xp",.020),
 d("Silent Hunter","night","noise",.018),d("Moonlit Method","night","staminaUse",.012),
 d("Daybreak","day","damage",.011),d("Sunlit Sight","day","accuracy",.011),d("Bright Future","day","xp",.018),
 d("Day Patrol","day","maxHealth",.007),d("Relentless March","day","maxStamina",.010),
 d("Final Rounds","lowAmmo","damage",.018),d("Make It Count","lowAmmo","accuracy",.018),d("Scarcity Lessons","lowAmmo","xp",.025),
 d("Close Defense","lowAmmo","resist",.009),d("Reserve Focus","lowAmmo","focus",.030),
 d("Loaded Momentum","highAmmo","damage",.012),d("Prepared Marksman","highAmmo","accuracy",.010),d("Well Supplied","highAmmo","xp",.016),
 d("Ready Position","highAmmo","maxHealth",.006),d("Sustained Action","highAmmo","staminaUse",.010),
 d("Heat Seeker","wanted","damage",.015),d("Under Pressure","wanted","accuracy",.014),d("Infamy Lessons","wanted","xp",.022),
 d("Bulletproof Nerves","wanted","resist",.010),d("Quiet Escape","wanted","noise",.014),
 d("Unbroken Will","always","maxHealth",.005,"resist",.003),d("Perfect Rhythm","always","damage",.005,"accuracy",.005),
 d("Tactical Reserve","always","maxStamina",.006,"staminaUse",.005),d("Veteran Instinct","always","xp",.008,"focus",.009),
 d("Masterwork","always","damage",.008,"accuracy",.006)
}
T.labels={damage="DMG",accuracy="ACCURACY",xp="XP",resist="ARMOR",maxHealth="MAX HP",maxStamina="STAMINA",staminaUse="STAMINA EFFICIENCY",noise="QUIET",focus="FOCUS / SEC"}
T.conditions={always="While equipped",healthy="HP 80%+",wounded="HP 35% or less",outbreak="Outbreak active",night="20:00–05:59",day="06:00–19:59",lowAmmo="1–15 OH rounds",highAmmo="60+ OH rounds",wanted="Wanted level 1+"}
T.caps={damage=1.5,accuracy=.75,xp=2,resist=.35,maxHealth=.5,maxStamina=.45,staminaUse=.45,noise=.5,focus=1}
-- Parallel track preserves every pre-expansion stack on old saves.
local original={weapon=50,armor=20}
local keys={"damage","accuracy","xp","resist","maxStamina","staminaUse","noise","focus"}
local amount={.0015,.001,.002,.0006,.001,.001,.001,.002}
local triggers={
 weapon={{"Range","always"},{"Vanguard","healthy"},{"Last Stand","wounded"},{"Plague","outbreak"},{"Nightfall","night"},{"Sunrise","day"},{"Reserve","lowAmmo"},{"Stockpile","highAmmo"},{"Fugitive","wanted"},{"Blackout","night","outbreak"}},
 armor={{"Patrol","always"},{"Daybreak","day","healthy"},{"Sundown","night","healthy"},{"Triage","wounded","outbreak"},{"Quarantine","day","outbreak"},{"Manhunt","wanted","night"},{"Roadblock","wanted","day"},{"Evacuation","outbreak","healthy"},{"Escape","wounded","wanted"},{"Siege","wanted","outbreak"}}
}
local names={
 weapon={"Sight Picture","Field Notes","Counterfire","Heavy Draw","Follow Through","Silent Strike","Deadeye","Range Log","Brace","Long Hold","Breath Control","Ghost Sight","Fine Focus","Hard Lessons","Trail Guide","Drill","Scout","Study","Backstop","Recovery","Ambush","Overwatch","Second Wind","Quiet Step","Steady Hand"},
 armor={"Gauntlet","Insignia","Breastplate","Shoulder Rig","Flex Guard","Soft Shell","Visor","Lens","Neck Guard","Webbing","Harness","Veil","Faceplate","Service Patch","Utility Belt","Field Manual","Soft Boots","Headset","Rib Guard","Knee Pads","Lining","Shield","Boot Treads","Cloak","Wrist Wrap"}
}
local required={}
for kind,group in pairs(triggers) do
    local pairsList={}
    for a=1,7 do for b=a+1,8 do table.insert(pairsList,{a,b}) end end
    for j=1,25 do
        local pair=pairsList[j]
        for k=1,10 do
            local rule=group[(k+j-2)%10+1]
            local key=rule[2]
            if rule[3] then
                key=rule[2].."_"..rule[3]
                required[key]={rule[2],rule[3]}
                T.conditions[key]=T.conditions[rule[2]].." + "..T.conditions[rule[3]]
            end
            local a,b=pair[1],pair[2]
            local scale=kind=="armor" and 1.25 or 1
            table.insert(T[kind],d(rule[1].." "..names[kind][j],key,keys[a],amount[a]*scale,keys[b],amount[b]*scale))
        end
    end
end
function T.active(v,ctx)
    local r=required[v.when]
    if r then return ctx[r[1]]==true and ctx[r[2]]==true end
    return v.when=="always" or ctx[v.when]==true
end
local cache={}
local flags={"healthy","wounded","outbreak","night","day","lowAmmo","highAmmo","wanted"}
function T.stacks(level,index,count)
    if count==300 or count==270 then
        local base=count-250
        if index>base then index=index-base;count=250 else count=base end
    end
    local milestones=math.floor(math.clamp(level or 0,0,10000)/10)
    return math.floor(milestones/count)+(index<=milestones%count and 1 or 0)
end
function T.context(ctx,call,player,rounds)
        local a,h=call("ENTITY::GET_ENTITY_HEALTH","h->i32",player);local b,m=call("ENTITY::GET_ENTITY_MAX_HEALTH","h,b->i32",player,false)
 if not b or type(m)~="number" or m<=0 then b,m=call("PED::GET_PED_MAX_HEALTH","h->i32",player) end
        ctx.healthy=a and b and type(h)=="number" and type(m)=="number" and m>0 and h/m>=.8
        ctx.wounded=a and b and type(h)=="number" and type(m)=="number" and m>0 and h/m<=.35
        local c,t=call("CLOCK::GET_CLOCK_HOURS","->i32");ctx.night=c and type(t)=="number" and (t>=20 or t<6);ctx.day=c and type(t)=="number" and t>=6 and t<20
        local e,w=call("PLAYER::GET_PLAYER_WANTED_LEVEL","i32->i32",0);ctx.wanted=e and type(w)=="number" and w>0

        ctx.lowAmmo=type(rounds)=="number" and rounds>=1 and rounds<=15;ctx.highAmmo=type(rounds)=="number" and rounds>=60
    return ctx
end
function T.modifiers(kind,level,ctx)
    local list=T[kind];local out={}
    if not list or level<=0 then return out end
    local mask=0
    for _,key in ipairs(flags) do mask=mask*2+(ctx[key] and 1 or 0) end
    local bucket=kind..(mask==0 and "sheet" or "live")
    local old=cache[bucket]
    if old and old.level==level and old.mask==mask then return old.value end
    -- The independent weapon level path itself has a small effect each rank.
    if kind=="weapon" then out.damage=level*.0001;out.accuracy=level*.00006;out.xp=level*.0001 end
    for i,v in ipairs(list) do
        local n=T.stacks(level,i,#list)
        if n>0 and T.active(v,ctx) then
            out[v.stat]=(out[v.stat] or 0)+v.value*n
            if v.stat2 then out[v.stat2]=(out[v.stat2] or 0)+v.value2*n end
        end
    end
    for k,v in pairs(out) do out[k]=math.min(T.caps[k] or v,v) end
    cache[bucket]={level=level,mask=mask,value=out}
    return out
end
function T.combine(a,b)
    local c={}
    for k,v in pairs(a) do c[k]=v end
    for k,v in pairs(b) do c[k]=(c[k] or 0)+v end
    for k,v in pairs(c) do c[k]=math.min(T.caps[k] or v,v) end
    return c
end
function T.next(kind,level)
    local list=T[kind];local n=math.floor(level/10)
    if level>=10000 then return "ALL MILESTONES COMPLETE" end
    return list[n%original[kind]+1].name.." + "..list[original[kind]+n%250+1].name.." at LV "..((n+1)*10)
end
function T.description(v)
    local function part(k,n) return (T.labels[k] or k).." +"..(k=="focus" and string.format("%.4f",n) or string.format("%.3f%%",100*n)) end
    return part(v.stat,v.value)..(v.stat2 and "  /  "..part(v.stat2,v.value2) or "")
end
function T.render(ui,kind,level,label,first)
    local txt,rect,p=ui.txt,ui.rect,ui.palette
    local list=T[kind];first=math.clamp(first,1,math.max(1,#list-9))
    rect(112,181,1376,542,p.panel,5)
    txt(134,198,kind=="armor" and "CLOTHING TALENTS CODEX" or "WEAPON TALENTS CODEX",22,p.accent,true)
    txt(1466,198,"LV "..level.." / 10000  |  "..(2*math.floor(level/10)).." STACKS  |  "..first.."–"..math.min(first+9,#list).." / "..#list,15,p.accent,true,2)
    txt(134,226,label.."  |  Next: "..T.next(kind,level),14,p.muted,false)
    for i=first,math.min(#list,first+9) do
        local v=list[i];local n=T.stacks(level,i,#list);local y=254+(i-first)*45
        rect(132,y,1336,41,n>0 and p.selected or p.card,3)
        txt(146,y+10,v.name,17,n>0 and p.text or p.muted,true)
        txt(451,y+10,T.description(v),13,p.text,false)
        txt(939,y+10,T.conditions[v.when],13,p.muted,false)
        txt(1450,y+10,n>0 and ("STACK "..n) or ("UNLOCK LV "..((i>original[kind] and i-original[kind] or i)*10)),14,n>0 and p.accent or p.muted,true,2)
    end
    txt(800,749,"Every 10 levels grants one original and one bonus talent. Each track repeats independently. Equip gear to activate effects.",14,p.muted,false,1)
    txt(800,787,"LEFT ORIGINAL  |  RIGHT BONUS  |  UP / DOWN SCROLL  |  PGUP / PGDN PAGE  |  DEL / X RETURN",14,p.muted,true,1)
end
return T

-- Shared Fractured settings and immutable encounter snapshots.
local F={}
F.categories={"General","Boss Configuration","Combat Modifiers","Rewards","Mission Configuration","Difficulty Presets","Interface","Lifetime Statistics","Performance","Diagnostics"}
F.presets={{"Casual",5,1,3},{"Standard",10,1,5},{"Veteran",20,1.5,7},{"Nightmare",35,2,10},{"Cataclysm",50,3,15},{"Extinction",100,5,25}}
F.tiers={"STOCK","ENHANCED","SPECIAL","ELITE","ASCENDANT","LEGENDARY","DEMONIC","ANGELIC"}
F.mutations={"Titan","Berserker","Stalker","Undying","Juggernaut","Overlord","Ravager","Abomination"}
F.statKeys={"completed","bosses","failed","deaths","legendaryGenerated","legendaryCollected","demonicCollected","blessings","xp","highestPreset","highestHealth","fastest","longest","total"}
F.stateKeys={"serial","active","lastSite","cooldown","xpId","xpAmount","progression"}
function F.ledger(keys,old)
    local out={};for _,k in ipairs(keys) do out[k]=old and old[k] or 0 end;return out
end
F.rowsList={};F.defaultsMap={};F.groups={};F.actions={}
local function add(g,k,label,desc,default,lo,hi,step)
    local row={k,label,desc,lo,hi,step}
    F.defaultsMap[k]=default;F.groups[g]=F.groups[g] or {};table.insert(F.groups[g],row);table.insert(F.rowsList,row)
end
local function act(g,k,label,desc) add(g,k,label,desc,false);F.actions[k]=true end
add(1,"frEnabled","Fracture Hunts","Generate repeatable Outbreak boss hunts at marked locations.",true)
add(1,"frAuto","Automatic mission generation","Select eligible locations automatically.",true)
add(1,"frRepeat","Repeatable encounters","Allow completed hunt locations to become available again.",true)
add(1,"frRandom","Randomized locations","Otherwise choose nearest available location.",true)
add(1,"frNames","Randomized boss names","Choose a name from the FieldKit boss registry.",true)
add(1,"frReuse","Reuse completed locations","When repeatability is enabled.",true)
add(1,"frTrack","Track active missions","Show current objective and distance on HUD.",true)
add(1,"frManual","Manual activation","Allow Start Hunt from Mission Configuration.",true)
add(1,"frNext","Automatic next hunt","Generate again after completion and cooldown.",true)
act(1,"frDefaults","Restore Fractured defaults","Restore settings only; keep saved locations and character progress.")
add(2,"frHealth","Boss health multiplier","Times standard infected health, applied on spawn.",10,1,100,1)
add(2,"frDamage","Boss damage multiplier","Extra observed damage attributable to this boss.",1,1,10,.5)
add(2,"frSpeed","Boss movement multiplier","Times ordinary infected movement rate.",1,.5,3,.25)
add(2,"frBosses","Boss count","Maximum simultaneous bosses in one encounter; rewards once per hunt.",1,1,5,1)
add(3,"frRegen","Health regeneration","Restore missing HP after a quiet period.",false)
add(3,"frRegenRate","Regeneration HP per second","Health points per second.",20,1,500,1)
add(3,"frRegenDelay","Regeneration delay (seconds)","After the latest observed damage.",5,0,30,1)
add(3,"frRegenCap","Regeneration ceiling (%)","Maximum fraction of original max HP.",75,10,100,5)
add(3,"frResist","Damage resistance","Refund a fraction of observed nonlethal damage.",false)
add(3,"frResistPct","Damage reduction (%)","Limited by resistance cap.",20,0,90,5)
add(3,"frResistCap","Resistance cap (%)","Bound recovery per damage sample.",60,0,90,5)
add(3,"frEnrage","Enraged behavior","Increase speed and damage at low HP.",false)
add(3,"frRageAt","Enrage threshold (%)","Remaining HP threshold.",25,5,90,5)
add(3,"frRageSpeed","Enrage speed multiplier","Applied to snapshot speed, bounded by runner.",1.5,1,3,.25)
add(3,"frRageDamage","Enrage damage multiplier","Applied to snapshot damage.",1.5,1,3,.25)
add(3,"frHorde","Supporting horde","Request nearby supporting infected through existing spawner.",false)
add(3,"frSupportCount","Reinforcement wave size","Number of supporting zombies requested per interval.",3,1,20,1)
add(3,"frSupportMax","Active reinforcement cap","Subject to global Outbreak streaming budget.",8,1,24,1)
add(3,"frSupportInterval","Reinforcement interval (s)","Wait between waves.",30,5,120,5)
add(3,"frSupportHealth","Supporting health multiplier","Times standard zombie health.",1,1,10,.5)
add(3,"frSupportDamage","Supporting damage multiplier","Extra observed damage attributable to support.",1,1,10,.5)
add(3,"frMutate","Randomized mutations","Choose from enabled mutation types.",false)
add(3,"frMutChance","Mutation probability (%)","One draw per encounter.",50,0,100,5)
for i,name in ipairs(F.mutations) do add(3,"frMut"..i,name,"Eligible in the random mutation pool.",true) end
act(3,"frAllMods","Toggle all optional modifiers","Enable all if any are off; otherwise disable all.")
add(4,"frGuaranteed","Guaranteed weapon loot","Generate fixed tier weapons once all bosses are defeated.",true)
add(4,"frQty","Guaranteed loot quantity","Number of weapons per completed encounter.",5,1,25,1)
add(4,"frRarity","Guaranteed rarity","Select existing FieldKit rarity tier.",6,1,#F.tiers,1)
add(4,"frBonusBless","Bonus Blessings","Award extra Blessings on completion.",false)
add(4,"frBlessQty","Blessings quantity","Added to existing currency after verified save.",0,0,1000,1)
add(4,"frBonusXP","Bonus experience","Optional completion XP through the character XP ledger.",false)
add(4,"frXP","Bonus XP multiplier","Times the existing quest XP base.",1,.25,10,.25)
add(4,"frBonusDemon","Bonus Demonic loot","Separate extra weapon, not a guaranteed slot.",false)
add(4,"frDemonChance","Demonic probability (%)","One roll per encounter.",0,0,100,5)
add(4,"frOrdinary","Additional ordinary boss loot","Allow normal Outbreak death rewards as well.",false)
add(4,"frPreserve","Preserve uncollected rewards","Protect ground loot from the ordinary cache rotation.",true)
add(5,"frExplore","Automatic outdoor sites","Find walkable hunt sites near you across the map. Marking is optional.",true)
add(5,"frTargets","Targets locations","Use marked Targets sites.",true)
add(5,"frOperations","Illegal Operations locations","Use marked Illegal Operations sites.",true)
add(5,"frCooldown","Cooldown (minutes)","Time between completed or failed encounters.",5,0,60,1)
add(5,"frActivation","Activation distance (m)","Boss requests begin when within this distance of a site.",65,20,150,5)
add(5,"frSpawn","Boss spawn distance (m)","Minimum spawn stand-off from player.",35,15,65,5)
add(5,"frCleanup","Cleanup distance (m)","Encounter fails if player leaves this area.",150,90,500,10)
add(5,"frSeparation","Consecutive location spacing (m)","Minimum distance when another eligible site exists.",50,0,1000,25)
act(5,"frMarkTarget","Mark current Target location","Stand outside at the actual site in free roam; Enter/A.")
act(5,"frMarkOperation","Mark current Illegal Operation","Stand outside at the actual site in free roam; Enter/A.")
act(5,"frRemove","Remove nearest marked site","Requires confirmation; active sites remain protected.")
act(5,"frStart","Start hunt","Select eligible registered site. Close settings to activate.")
add(6,"frPresetChoice","Preview difficulty preset","Left/right select; Apply Preset confirms the preview.",2,1,#F.presets,1)
act(6,"frApplyPreset","Apply difficulty preset","Review selected HP, damage and reward count, then confirm.")
add(6,"frProgressive","Progressive difficulty","Increase future difficulty after completions.",false)
add(6,"frHealthStep","Health increase per hunt","Add to multiplier.",.5,0,10,.25)
add(6,"frDamageStep","Damage increase per hunt","Add to multiplier.",.05,0,1,.05)
add(6,"frHealthMax","Progressive health cap","Bound at 100x.",100,1,100,1)
add(6,"frDamageMax","Progressive damage cap","Bound at 10x.",10,1,10,.5)
add(6,"frRewardInterval","Reward scaling interval","One extra guaranteed weapon per N completions.",10,1,100,1)
add(6,"frRewardMax","Progressive loot cap","Bound at 25.",25,1,25,1)
add(6,"frMutationAfter","Mutation threshold","At this many completions, enable eligible mutations.",20,1,1000,1)
for _,row in ipairs({
    {"frBanner","Difficulty banners"},{"frBar","Boss health bar"},{"frNameHUD","Boss name"},{"frPercent","Boss health percentage"},{"frNumeric","Numerical boss health"},{"frMutationHUD","Active mutations"},
    {"frTargetHUD","Boss target indicator"},{"frMap","Mission map marker"},{"frObjective","Mission objective display"},{"frNotices","Mission completion notifications"},{"frCooldownHUD","Cooldown notification"},
    {"frPreview","Reward preview"},{"frStatsHUD","Lifetime statistics"},{"frLootHUD","Fracture loot indicators"}
}) do add(7,row[1],row[2],"Change this display immediately.",true) end
add(7,"frBossBlip","Native boss marker","Attach a red map marker to each live hunt boss. Excludes reinforcements.",true)
act(8,"frResetStats","Reset lifetime statistics","Confirm twice. Does not change inventory, quests or currencies.")
add(9,"frPoll","Encounter sample interval (s)","Bounded native health and location checks.",.25,.1,1,.05)
add(10,"frDebug","Diagnostic logging","Rate-limited encounter, spawn, death and reward messages.",false)
F.categoryRow={"frCategory","Fractured category","Left/right to choose category.",1,#F.categories,1}
F.defaultsMap.frCategory=1;table.insert(F.rowsList,F.categoryRow)
function F.defaults(c)
    for k,v in pairs(F.defaultsMap) do c[k]=v end
    c.frSites=c.frSites or {};c.frSiteSerial=c.frSiteSerial or 0
end
function F.sites(c,prior)
    c.frSites={};c.frSiteSerial=0
    if type(prior)~="table" or type(prior.frSites)~="table" then return end
    local seen={}
    for i=1,math.min(64,#prior.frSites) do
        local v=prior.frSites[i]
        if type(v)=="table" and type(v.id)=="number" and v.id>=1 and v.id<=1000000000 and v.id==math.floor(v.id) and not seen[v.id] and (v.kind=="Target" or v.kind=="Illegal Operation") and F.position(v) then
            table.insert(c.frSites,{id=v.id,kind=v.kind,x=v.x,y=v.y,z=v.z});seen[v.id]=true;c.frSiteSerial=math.max(c.frSiteSerial,v.id)
        end
    end
    local s=prior.frSiteSerial
    if type(s)=="number" and s==math.floor(s) and s>=c.frSiteSerial and s<=1000000000 then c.frSiteSerial=s end
end
function F.position(p)
    if type(p)~="table" then return false end
    for _,k in ipairs({"x","y","z"}) do local v=p[k];if type(v)~="number" or v~=v or math.abs(v)>100000 then return false end end
    return p.x~=0 or p.y~=0 or p.z~=0
end
function F.distance(a,b) return math.sqrt((a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2) end
function F.rows(c)
    local out={F.categoryRow}
    for _,r in ipairs(F.groups[c.frCategory] or F.groups[1]) do table.insert(out,r) end
    return out
end
function F.preset(c)
    for i,p in ipairs(F.presets) do if c.frHealth==p[2] and c.frDamage==p[3] and c.frQty==p[4] and c.frRarity==6 and c.frGuaranteed then return i,p[1] end end
    return 0,"Custom"
end
function F.applyPreset(c)
    local p=F.presets[c.frPresetChoice];c.frHealth=p[2];c.frDamage=p[3];c.frQty=p[4];c.frRarity=6;c.frGuaranteed=true
end
function F.snapshot(c,completed,random)
    random=random or math.random
    local s={}
    for k,v in pairs(F.defaultsMap) do s[k]=c[k]~=nil and c[k] or v;if c[k]==false then s[k]=false end end
    local i,name=F.preset(s);s.difficulty=i;s.difficultyName=name
    if s.frProgressive then
        s.frHealth=math.min(100,math.max(s.frHealth,math.min(s.frHealthMax,s.frHealth+completed*s.frHealthStep)))
        s.frDamage=math.min(10,math.max(s.frDamage,math.min(s.frDamageMax,s.frDamage+completed*s.frDamageStep)))
        s.frQty=math.min(25,math.max(s.frQty,math.min(s.frRewardMax,s.frQty+math.floor(completed/s.frRewardInterval))))
    end
    s.xpEnabled=c.xp==true
    s.baseHealth=c.outbreakHealth or 1
    s.baseRate=c.outbreakRunRate or 2
    s.mutations={}
    local function mutate(n)
        table.insert(s.mutations,F.mutations[n])
        if n==1 then s.frHealth=math.min(100,s.frHealth*1.5)
        elseif n==2 then s.frDamage=math.min(10,s.frDamage*1.5)
        elseif n==3 then s.frSpeed=math.min(3,s.frSpeed*1.5)
        elseif n==4 then s.frRegen=true
        elseif n==5 then s.frResist=true
        elseif n==6 then s.frHorde=true
        elseif n==7 then s.frEnrage=true end
    end
    if (s.frMutate or (s.frProgressive and completed>=s.frMutationAfter)) and random(1,100)<=s.frMutChance then
        local pool={};for j=1,8 do if s["frMut"..j] then table.insert(pool,j) end end
        if #pool>0 then
            local n=pool[random(1,#pool)];mutate(n)
            if n==8 then
                local candidates={};for _,v in ipairs(pool) do if v~=8 then table.insert(candidates,v) end end
                for _=1,math.min(3,#candidates) do mutate(table.remove(candidates,random(1,#candidates))) end
            end
        end
    end
    s.extraDemon=s.frBonusDemon and random(1,100)<=s.frDemonChance or false
    return s
end
function F.value(c,k)
    if k=="frCategory" then return F.categories[c[k]] end
    if k=="frRarity" then return F.tiers[c[k]] end
    if k=="frPresetChoice" then local p=F.presets[c[k]];return p[1].." / "..p[2].."x HP / "..p[3].."x DMG / "..p[4].." loot" end
end
return F

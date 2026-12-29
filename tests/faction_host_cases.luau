-- Continue the existing synthetic Outbreak actor fixture, using its verified
-- native signatures and actual controller to exercise faction combat leases.
    local ledger={}
    faux.storage={get=function(k)return ledger[k] end,set=function(k,s)ledger[k]=s;return true end}
    -- Keep response spawns out of this focused faction scenario.
    local response={isManaged=function()return false end,receivePeds=function()end,reset=function()end,tick=function()end,units={},vehicles={},counts={}}
    mode=O.new(faux,c,function()end,{new=function()return response end})
    setting.outbreakFactions=true;setting.outbreakFactionWar=false
    setting.outbreakShare=0;setting.outbreakMinimum=0;setting.outbreakRespawn=false;setting.outbreakReanimate=false
    setting.outbreakAudio=false;setting.outbreakCrowdAudio=false;setting.outbreakEnemies=false;setting.outbreakPartner=false
    setting.outbreakNight=false;setting.outbreakNoise=false;setting.outbreakSafe=true
    mode.factions:bind(0x072B3FF4)
    observe(30,true)
    expect(mode.factions.active and mode.count==0 and mode.records[armed],"human population tagged without adding any zombie or other spawn")
    local nearest
    for _,rec in ipairs(mode.ordered) do
        expect(rec.faction~=nil and rec.role=="human","eligible human classified")
        rec.faction=3
        if rec.h~=armed then nearest=rec end
    end
    mode.records[armed].faction=2
    observe(25,true)
    expect(acted[armed] and acted[armed].type=="fight" and acted[armed].target==p,"hostile armed faction targets player via owned finite combat task")
    expect(not mode:canRecruit(armed),"hostile survivor cannot enter party")
    expect(mode:partyThreat(companion,{x=24,y=0,z=0})==armed,"party and base defense can respond to an active hostile faction attack")
    for _,h in ipairs({missionPed,companion,driver,animal,body,player2}) do expect(not mode.records[h] and not acted[h],"protected actor remains unmanaged") end
    setting.outbreakFactionWar=true;nearest.faction=1
    observe(25,true)
    expect(acted[armed] and acted[armed].target~=p,"nearer rival attacks take priority")
    -- The existing actor controller must stop treating a former rival as a target.
    -- Force an observed diplomatic ceasefire through confirmed casualty accounting.
    local f=mode.factions
    while f:atWar(1,2) do expect(f:warDeath(1,2),"persist confirmed faction casualty") end
    observe(40,true)
    expect(not acted[armed] or acted[armed].target~=nearest.h,"ceasefire releases the former rival")
    expect(f:hostile(mode.records[armed]),"player standing remains independent of the ceasefire")
    setting.outbreakFactionWar=false;setting.outbreakFactions=false;observe(30,true)
    expect(not acted[armed] and mode.active and mode.count==0,"disabling factions clears owned attack without restarting Outbreak")
    setting.outbreakFactions=true;observe(20,true)
    nearest.faction=3
    local old=mode.factions:rep(3)
    local contractEvents=0;mode.contractActive=true;mode.onContractDeath=function(rec)if rec.h==nearest.h then contractEvents=contractEvents+1 end end
    people[nearest.h].dead=true;people[nearest.h].killer=p
    observe(35,true)
    expect(mode.factions:rep(3)==old-12,"actual Outbreak death scan reports confirmed human death exactly once")
    observe(20,true);expect(mode.factions:rep(3)==old-12,"repeated scans cannot repeat standing loss")
    expect(contractEvents==1,"Contracts receives exactly one death observation even alongside factions")
    setting.outbreakFactions=false;mode:tick(.1,p,false,setting,false,true)
    expect(not mode.factions.active and not next(mode.factions.counts),"Outbreak cleanup releases faction state")
    print("PASS faction Outbreak integration: classified safe ambient humans, hostile player targeting, rival targeting, protected NPC and recruit guard, scoped disable, confirmed death scan and once-only standing")
    -- Reuse the real Outbreak death processing, now with an environmental cause.
    local R=mod("fieldkit_radiation");local victim=add(97,23,{hp=100})
    local partner=add(98,24,{hp=100});local shelter=add(99,22,{hp=100,inside=true})
    local guard=add(100,25,{hp=100});local far=add(101,95,{hp=100})
    local contract=add(102,26,{hp=100});local base=add(103,27,{hp=100})
    local infected=add(104,28,{hp=100});local writes=0
    local function rc(name,sig,h,...)
        if name=="PLAYER::_GET_PARTNER_PED" then return true,partner end
        if name=="ENTITY::GET_ENTITY_MODEL" and sig=="h->u64" then return true,"0x0000000000000001" end
        if name=="ENTITY::SET_ENTITY_HEALTH" and h~=p then
            local hp,_,_,respect=...;expect(respect==true,"radiation honors invincibility")
            people[h].hp=hp;people[h].dead=hp==0;writes+=1;return true
        end
        return c(name,sig,h,...)
    end
    mode=O.new(faux,rc,function()end,{new=function()return response end})
    mode.shelter=function(q)return q.x==27 end
    mode.guardHandles={[guard]=true}
    setting.outbreakFactions=false;setting.outbreakReanimate=true;setting.outbreak=true
    setting.radiation=true;setting.radDust=false;setting.radNpcDamage=true;setting.radNpcRadius=55;setting.radIntensity=5
    observe(35,true)
    expect(mode.records[victim] and mode.records[victim].role=="human","radiation victim confirmed non-infected")
    expect(mode.records[infected]~=nil,"infected fixture classified")
    mode.records[infected].role="zombie"
    local pack=B.new();local mask=R.masks[4]
    local r=R.new(faux,B,rc,{get=function()return pack end,commit=function(n)pack=n;return true end,gear=function()return {owned={[mask.id]=true},equipped={facemask=mask.id}}end,outbreak=function()return mode end,notice=function()end,strain=function()error("masked player")end})
    local progress={seen={[victim]={hp=100}}}
    local x={outbreak=mode,progress=progress,tradeAge=0,tradePeds={victim,victim,partner,shelter,guard,far,contract,base,infected,missionPed,companion,driver,animal,player2},contracts={targets={{h=contract}}},scanHost=faux}
    r:attach(x)
    -- One bounded batch; a duplicate handle cannot take two hits.
    setting.radNpcDamage=false;r:tick(.25,p,true,true,setting,1);expect(writes==0,"NPC toggle disables processing")
    setting.radNpcDamage=true
    for _=1,8 do r:tick(.25,p,true,true,setting,1) end
    expect(writes==1 and people[victim].hp==80 and progress.seen[victim].hp==80,"one hit, XP baseline corrected, duplicates and protected actors skipped")
    for _=1,90 do r:tick(.25,p,true,true,setting,1) end
    expect(people[victim].dead and writes==5 and progress.environmentalDeath(victim),"environmental death recognized once")
    for _,h in ipairs({partner,shelter,guard,far,contract,base,infected}) do expect(people[h].hp==100,"protected/remote/infected NPC untouched") end
    local reward=0;mode.contractActive=true;mode.onContractDeath=function(rec)if rec.h==victim then reward+=1 end end
    local oldRevives=revives
    -- Restore the synthetic infected classification for the normal scan fixture.
    mode.records[infected].role="human"
    setting.radiation=false;r:tick(.25,p,true,true,setting,1)
    observe(35,true);expect(not mode.risePending[victim] and not mode.riseReady[victim] and not mode.risen[victim] and revives==oldRevives and reward==0,"radiation death not revived or counted after mode toggle")
    mode:reset();expect(r:isVictim(victim),"death ledger survives Outbreak reset")
    print("PASS radiation NPC lifecycle: actual ambient classification, bounded duplicate-free pulses, protected actors, damage attribution, no reward or reanimation after toggle")
end

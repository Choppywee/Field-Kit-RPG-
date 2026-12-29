local F=require("@/fieldkit_fracture_config")
local U={}
local function time(t) return string.format("%dm %02ds",math.floor(t/60),math.floor(t%60)) end
function U.rows(cfg,r,p)
    local rows=F.rows(cfg)
    local st=p and p.frStats or F.ledger(F.statKeys)
    local function read(k,label,desc,val) table.insert(rows,{k,label,desc,nil,nil,nil,true,tostring(val)}) end
    if cfg.frCategory==1 then
        read("frStatus","Current status","Hunts run only in free roam with Outbreak enabled.",r.status)
        read("frOverlap","Encounter conflicts","One encounter at a time; up to five bosses in it.","Protected")
    elseif cfg.frCategory==2 then read("frSize","Physical scaling","No verified general ped scaling; bosses use existing glow and available models.","Unavailable")
    elseif cfg.frCategory==5 then
        read("frSiteCount","Registered sites","Optional custom sites. Outdoor sites are generated separately.",#cfg.frSites)
        read("frActiveMax","Maximum active encounters","Exclusive encounter owns the existing Outbreak spawn queue.","1")
    elseif cfg.frCategory==6 then
        local _,name=F.preset(cfg);read("frCurrent","Active difficulty","Custom if the base values differ from a preset.",name)
        local preview=table.clone(cfg);preview.frMutate=false;preview.frMutChance=0;local s=F.snapshot(preview,p and p.frState and p.frState.progression or 0,function(a,b)return b end)
        read("frNextPreview","Next encounter (before random mutations)","HP / damage / guaranteed weapons.",string.format("%.2fx / %.2fx / %d",s.frHealth,s.frDamage,s.frGuaranteed and s.frQty or 0))
    elseif cfg.frCategory==7 then read("frNativeMap","Mission marker status","VISE world blip at the active registered site; HUD tracking is independent.",r.map and r.map.status or "Unavailable")
    elseif cfg.frCategory==8 and cfg.frStatsHUD then
        local stats={
            {"completed","Hunts completed"},{"bosses","Bosses defeated"},{"failed","Failed encounters"},{"deaths","Player deaths"},
            {"legendaryGenerated","Legendary items generated"},{"legendaryCollected","Legendary items collected"},{"demonicCollected","Demonic items collected"},
            {"blessings","Blessings earned"},{"xp","Completion XP earned"},{"highestPreset","Highest preset completed"},{"highestHealth","Highest health multiplier"},
            {"fastest","Fastest completion"},{"longest","Longest completion"},{"total","Total encounter time"}
        }
        for _,v in ipairs(stats) do
            local val=st[v[1]]
            if v[1]=="highestPreset" then val=F.presets[val] and F.presets[val][1] or "None / Custom"
            elseif v[1]=="highestHealth" then val=string.format("%.2fx",val/100)
            elseif v[1]=="fastest" or v[1]=="longest" or v[1]=="total" then val=time(val) end
            read("frStat_"..v[1],v[2],"Confirmed and saved character events.",val)
        end
        read("frAvg","Average completion","Total divided by completed encounters.",time(st.completed>0 and st.total/st.completed or 0))
        read("frActive","Current mission","Selected encounter.",r.mission and r.mission.name or "None")
        read("frLocation","Current location","Marked location ID.",r.mission and (r.mission.site.kind.." #"..r.mission.site.id) or "None")
        read("frRemaining","Cooldown remaining","Free-roam gameplay timer.",time(r.cooldown))
    end
    return rows
end
function U.action(k,c,r,p,player,inPause,ready,notice,save)
    local confirm=k=="frResetStats" or k=="frDefaults" or k=="frApplyPreset" or k=="frRemove"
    if confirm and r.confirm~=k then r.confirm=k;notice("Confirm again with Enter / A");return end
    r.confirm=nil
    if k=="frDefaults" then F.defaults(c);notice("Fractured defaults restored")
    elseif k=="frApplyPreset" then F.applyPreset(c);notice("Difficulty applied to future hunts")
    elseif k=="frResetStats" then notice(r:resetStats() and "Statistics reset" or "Save unavailable; no change")
    elseif k=="frAllMods" then
        local on=not(c.frRegen and c.frResist and c.frEnrage and c.frHorde and c.frMutate)
        c.frRegen=on;c.frResist=on;c.frEnrage=on;c.frHorde=on;c.frMutate=on
        if on then for i=1,#F.mutations do c["frMut"..i]=true end end
        notice(on and "Optional modifiers enabled" or "Optional modifiers disabled")
    elseif k=="frStart" then
        if c.frEnabled and c.outbreak and c.frManual and not r.mission and r.cooldown<=0 then r.manual=true;notice("Hunt request queued; close Settings")
        else notice("Enable Hunts, Outbreak and manual activation; wait for cooldown") end
    elseif inPause or not ready then notice("Use F6 outdoors in free roam")
    elseif k=="frMarkTarget" then notice(r:mark(c,player,"Target"))
    elseif k=="frMarkOperation" then notice(r:mark(c,player,"Illegal Operation"))
    elseif k=="frRemove" then notice(r:remove(c,player)) end
    save()
end
function U.hud(c,r,rect,txt,p,call)
    local h=r.hud
    if not h then return end
    local lines={}
    if c.frTrack and c.frObjective then table.insert(lines,h.objective) end
    if h.max and h.max>0 and h.distance<=150 then
        local parts={}
        if c.frNameHUD then table.insert(parts,h.name..(h.enraged and " / ENRAGED" or "")) end
        if c.frPercent then table.insert(parts,math.floor(h.hp/h.max*100).."%") end
        if c.frNumeric then table.insert(parts,math.floor(h.hp).." / "..math.floor(h.max).." HP") end
        if #parts>0 then table.insert(lines,table.concat(parts,"  |  ")) end
        if c.frMutationHUD and h.mutations~="" then table.insert(lines,h.mutations) end
        if c.frPreview and h.reward then table.insert(lines,h.reward.." "..h.rarity.." rewards") end
    end
    for i,line in ipairs(lines) do txt(800,55+(i-1)*19,line,15,p.accent,true,1) end
    if c.frTargetHUD and h.boss and h.distance<=150 and call then
        local a,b=buffer.create(4),buffer.create(4)
        local ok,v=call("GRAPHICS::GET_SCREEN_COORD_FROM_WORLD_COORD","v3,buf,buf->b",h.boss.x,h.boss.y,h.boss.z+1.1,a,b)
        if ok and v==true then
            local x,y=buffer.readf32(a,0),buffer.readf32(b,0)
            if x>=0 and x<=1 and y>=0 and y<=1 then txt(x*1600,y*900,"◆",20,{1,.75,.20,1},true,1) end
        end
    end
    if c.frBar and h.max and h.max>0 and h.distance<=150 then
        local y=59+#lines*19;rect(600,y,400,7,p.dark,3);rect(600,y,400*math.clamp(h.hp/h.max,0,1),7,h.enraged and {1,.18,.10,1} or {1,.75,.20,1},3)
    end
end
function U.codex(rect,txt,p,c)
    local rows={
        {"FRACTURE HUNTS","Outdoor hunts generate automatically. Optional custom locations are under Mission Configuration."},
        {"ACTIVATION","Enable Outbreak and Hunts; approach the selected site. No stock mission script is replaced."},
        {"STANDARD","One boss / "..F.presets[2][2].."x ordinary zombie health / "..F.presets[2][4].." Legendary weapons."},
        {"DIFFICULTY","Casual 5x / Standard 10x / Veteran 20x / Nightmare 35x / Cataclysm 50x / Extinction 100x."},
        {"OPTIONAL MODIFIERS","Regeneration, resistance, enrage, reinforcements, and eight configurable mutations."},
        {"PROGRESSION","Optional bounded difficulty and reward scaling. Active encounter settings are frozen."},
        {"REWARDS","Nearby collections use the existing loot, rarity, sale and extraction system. Bonus Blessings, XP and Demonic rolls are optional."},
        {"COOLDOWN / STATISTICS",c.frCooldown.." minute configured cooldown. Confirmed completion and collection stats persist per character."},
        {"LIMITATIONS","Native location list and physical scale remain unavailable. Auto sites use walkable terrain. HUD and supported world blips provide tracking."}
    }
    for i,v in ipairs(rows) do local y=224+(i-1)*61;rect(94,y,1412,55,p.panel,4);txt(112,y+7,v[1],16,p.accent,true);txt(112,y+30,v[2],14,p.text,false) end
end
return U

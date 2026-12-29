-- Read-only browser of the actual character and equipment registries.
local Combat=require("@/fieldkit_combat")
local Lore=require("@/fieldkit_backstory")
local D={page=1,index=1,storyScroll=1,names={"BACK STORY","ASCENSION","CHARACTER","WEAPONS","CLOTHING","FRACTURED","COLLECTIBLES","ARTIFACTS","LAZARUS","MEDICAL","IMPLANTS","CONTRACTS","RADIATION","HIDEOUT","FACTIONS","CRAFTING"}}
function D.input(X,dt,readOnly)
    local b=X.bind
    local d=X.localTabBind("prev") and -1 or X.localTabBind("next") and 1 or 0
    if d~=0 then D.page=(D.page-1+d)%#D.names+1;D.index=1;D.storyHeld=nil;return end
    if D.page>=11 then return end
    if D.page==10 then return end
    if D.page==9 then X.research:input(X,true);return end
    if D.page==8 then X.artifacts:input(X,readOnly);return end
    if D.page==7 then X.cards:input(X);return end
    if D.page==1 then
        local move=b("up") and -1 or b("down") and 1 or b("pageup") and -(Lore.visible-1) or b("pagedown") and (Lore.visible-1) or 0
        -- Repeat only the vertical scrolling controls after a short hold.
        if X.bindHeld then
            local held=X.bindHeld("up") and -1 or X.bindHeld("down") and 1 or 0
            if held==0 then D.storyHeld=nil
            elseif held~=D.storyHeld then D.storyHeld=held;D.storyRepeat=0.35
            else
                D.storyRepeat=D.storyRepeat-math.clamp(tonumber(dt) or 0,0,0.25)
                if D.storyRepeat<=0 then if move==0 then move=held end;D.storyRepeat=0.08 end
            end
        end
        if b("left") then D.storyScroll=Lore.jump(D.storyScroll,-1)
        elseif b("right") then D.storyScroll=Lore.jump(D.storyScroll,1)
        else D.storyScroll=Lore.scroll(D.storyScroll,move) end
        return
    end
    local n=({1,2,#X.Talent.definitions,#X.Equipment.weapon,#X.Equipment.armor,1})[D.page]
    local move=b("up") and -1 or b("down") and 1 or (b("left") or b("pageup")) and -10 or (b("right") or b("pagedown")) and 10 or 0
    D.index=(D.index-1+move)%n+1
end
function D.draw(X,B,pack,rect,txt,p,img)
    local t,a,m=p.text,p.accent,p.muted
    local E=X.Equipment
    local i=D.index
    local page=D.page
    local list=({{false},{"Angelic","Demonic"},X.Talent.definitions,E.weapon,E.armor,{false},{false},{false}})[page]
    local v=list and list[i]
    local function wrap(x,y,str,width,size,color)
        local line=""
        for word in str:gmatch("%S+") do
            if #line+#word>width then txt(x,y,line,size,color,false);line="";y=y+size+7 end
            line=line..word.." "
        end
        txt(x,y,line,size,color,false)
    end
    rect(60,70,1480,790,p.background,8)
    txt(96,95,"FIELDKIT / CODEX",29,a,true)
    txt(1504,103,(#X.Talent.definitions+#E.weapon+#E.armor).." TALENTS    /    02 PATHS",16,m,true,2)
    for j,name in ipairs(D.names) do
        local first=j<=8
        local width=1416/(first and 8 or (#D.names-8))
        local x=94+width*(first and j-1 or j-9)
        local y=first and 134 or 174
        rect(x,y,width-8,34,page==j and p.selected or p.card,5)
        txt(x+(width-8)/2,y+8,name,16,page==j and a or t,true,1)
        if j==page then rect(x,y+31,width-8,3,a,1) end
    end
    if page==16 then require("@/fieldkit_industry").codex(rect,txt,p,pack);return end
    if page==15 then
        require("@/fieldkit_factions").codex(rect,txt,p);return
    end
    if page==14 then
        txt(96,230,"BASE OF OPERATIONS / EXPEDITION",27,a,true)
        local rows={{"Build and upgrade","Hideout: left/right selects modules; built rooms light up. Enter/A builds or Y/RMB upgrades; confirm twice. Three levels; prerequisites shown."},{"Production","Buy generator fuel from Wrench. Build Power plant first; Up opens fuel input, left/right selects Insert 1 or Fill Tank, Enter/A transfers. Down returns to modules. Tank fuel and materials are consumed once per batch."},{"Collect","When the batch is ready, Enter/A transfers its output into Pack. Full inventory leaves the batch intact."},{"Facility benefits","Supply depot increases pack capacity by 5 kg per level. Intelligence hub shortens future expeditions. Solar Lv 2 saves fuel."},{"Deploy survivors","Party > Q/E or LT/RT > Expedition. Select a member and mission. They leave the active party and return automatically."},{"Rewards","Claim cash to the selected account and unique weapons to Trade. Higher member levels improve cash and rarity. Uncertain cash receipts cannot pay twice."},{"Timers","Production and deployments advance during eligible gameplay. Saved remaining time resumes after reload."},{"Vendor reputation","Shop > choose a specialist. Esc/B returns to vendor overview. Confirmed trade earns RP; higher ranks add up to 10% to eligible cash sales. Father Ash follows karma."}}
        for j,r in ipairs(rows) do local y=270+(j-1)*66;rect(96,y,1408,60,p.panel,5);txt(112,y+7,r[1],18,a,true);txt(112,y+32,r[2],14,t,false) end
        return
    end
    if page==13 then require("@/fieldkit_radiation").codex(rect,txt,p);return end
    if page==12 then require("@/fieldkit_contracts").codex(rect,txt,p);return end
    if page==11 then
        local I=require("@/fieldkit_implants")
        txt(96,230,"LAZARUS / IMPLANT CATALOG",27,a,true)
        txt(96,268,"Five tiers per slot. Purchase in Shop or Implants; upgrade to level 1000, enable one per slot. Disable without losing ownership.",16,t,false)
        for j,slot in ipairs(I.slots) do local y=305+(j-1)*58;rect(96,y,1408,51,p.panel,5);txt(110,y+6,slot[1].." / "..slot[3][5],17,a,true);txt(110,y+28,I.description(j,5,1000),14,t,false) end
        txt(96,794,"Bonuses combine with research, talents and artifacts; native caps and gameplay feature toggles still apply.",15,m,false)
        return
    end
    if page==10 then
        txt(96,230,"LAZARUS / MEDICAL FIELD MANUAL",27,a,true)
        local rows={
          {"Blood reserve and wounds","Untreated bleeding depletes blood. Burns and wounds may become infected. Critical blood loss causes health drain."},
          {"Concussion and organ trauma","Severe head or torso hits may cause internal trauma. Injury penalties reduce movement and melee efficiency."},
          {"Medical supplies","Transfusion packs restore blood. Surgery treats internal trauma or fractures. Prosthetics restore partial limb function."},
          {"LAZARUS regeneration","Use serum to restore a selected region. Reinforcement matrices grant +5% regional protection per rank, five ranks maximum."},
          {"Biological drops","Elite: serum 5%, matrix 3%. Boss: 45%, 35%. Verified Fracture boss: one of each, subject to ground cache capacity."},
          {"Medical proficiency and drugs","Successful treatments raise skill up to 100. Drugs retain original timed RPG effects and may modify trauma symptoms."},
          {"Full recovery","Medical tab: select Full Recovery ($500), confirm twice. Restores HP, blood and wounds; preserves permanent reinforcement and skill."}
        }
        for j,r in ipairs(rows) do local y=282+(j-1)*73;rect(96,y,1408,65,p.panel,5);txt(112,y+8,r[1],18,a,true);txt(112,y+34,r[2],15,t,false) end
        return
    end
    if page==9 then X.research:draw(rect,txt,p,X.thumbnail,true);return end
    if page==8 then X.artifacts:draw(rect,txt,p,img);return end
    if page==7 then X.cards:draw(rect,txt,p,img);return end
    if page==1 then
        Lore.draw(D.storyScroll,rect,txt,p)
        txt(800,814,"Q E / LT RT  SECTION     UP DOWN  SCROLL     PGUP PGDN  PAGE     LEFT RIGHT  CHAPTER     TAB / LB RB  MAIN TAB",14,a,true,1)
        return
    elseif page==6 then require("@/fieldkit_fracture_ui").codex(rect,txt,p,X.bookConfig or {frCooldown=5})
    elseif page==2 then
        local path=X.bookPath
        txt(98,232,"EXTRACT   /   "..(path and path:upper().." AVAILABLE" or "PROFILE LOCKED"),18,a,true)
        txt(1500,232,"SHOP  /  EXTRACT     >     WEAPON UPGRADES  /  RIGHT TWICE",15,m,true,2)
        for j,name in ipairs(list) do
            local angel=j==1
            local x=94+(j-1)*715
            local c=angel and B.market.gold or B.market.color
            local bal=pack and (angel and pack.grace or pack.blessings) or 0
            local cost=B.market.cost
            local n=0
            if pack then for _ in pairs(angel and pack.angelic or pack.demonic) do n=n+1 end end
            rect(x,276,693,446,p.panel,8);rect(x,276,693,5,c,2)
            txt(x+26,306,name:upper(),32,c,true)
            txt(x+665,315,angel and "GOOD KARMA -250" or "EVIL KARMA +250",16,c,true,2)
            txt(x+26,365,bal.." / "..cost..(angel and " GRACE" or " BLESSINGS"),18,t,true)
            txt(x+665,365,n.." ASCENDED",15,m,true,2)
            rect(x+26,400,639,7,p.dark,3)
            if bal>0 then rect(x+26,400,639*math.min(1,bal/cost),7,c,3) end
            local rows=angel and {{"Regeneration","+3 HP every 0.5 s"},{"Storm rounds","Lightning on impact"},{"Stamina","Zero depletion"},{"Unlocked Focus","Refill every 0.1 s"}} or {{"Inferno","Flame aura + extinguish"},{"Fire guard","Recover detected burn loss"},{"Ignition","4 m radius every second"},{"Thorns","50% of observed HP loss"}}
            table.insert(rows,1,{"Weapon damage","+"..math.floor(B.market.bonus*100+.5).."%"})
            local extra=Combat.epic[name] or {}
            for _,v in ipairs(extra) do table.insert(rows,v) end
            for k,r in ipairs(rows) do
                local y=414+(k-1)*19
                if k%2==1 then rect(x+18,y,657,18,p.card,2) end
                txt(x+30,y+1,r[1],12,t,true);txt(x+660,y+1,r[2],12,c,true,2)
            end
        end
        txt(800,752,"Good: infected kills and pet care. Evil: other human kills and neglect. Draw an ascended weapon to activate powers.",17,t,false,1)
    else
        local char=page==3
        local level=(page==4 and X.bookGunLevel or X.bookArmorLevel) or 0
        local first=math.clamp(i-4,1,#list-9)
        rect(94,224,576,543,p.panel,7)
        for j=first,first+9 do
            local y=236+(j-first)*52
            local r=list[j]
            if i==j then rect(106,y,552,48,p.selected,5);rect(106,y,4,48,a,1) end
            txt(126,y+13,string.format("%03d",j),15,m,true)
            txt(181,y+13,r.name,16,i==j and a or t,true)
        end
        rect(688,224,818,543,p.panel,7)
        rect(688,224,818,4,a,2)
        txt(723,259,char and (v.category:upper().."    /    "..v.tier:upper()) or (page==4 and "WEAPON" or "BODY ARMOR").."    /    EQUIPPED LV "..level,17,a,true)
        txt(723,310,v.name,25,t,true)
        if char then
            img(v.icon,1390,250,80)
            local data=X.progress.data
            local ledger=data and data.talents
            local rank=ledger and X.Talent:rank(ledger,v.id) or 0
            local req={}
            for _,id in ipairs(v.prerequisites) do table.insert(req,X.Talent.byId[id].name) end
            wrap(723,374,v.description,61,18,t)
            txt(723,477,"RANK "..rank.." / "..v.maxRank.."     •     "..(v.enabled and v.type or "UNAVAILABLE"),18,a,true)
            txt(723,529,"Levels    "..table.concat(v.rankLevels,"  /  "),17,t,true)
            txt(723,571,"Costs     "..table.concat(v.costs,"  /  ").."  points",17,t,true)
            wrap(723,620,"Requires    "..(#req>0 and table.concat(req,", ") or "No prerequisite talents"),65,16,m)
            wrap(723,689,v.implementation.." / "..v.module,68,15,m)
        else
            local base=#list-250
            local period=i>base and 250 or base
            local unlock=(i>base and i-base or i)*10
            local stacks=E.stacks(level,i,#list)
            txt(723,380,E.description(v),17,a,true)
            wrap(723,433,"Condition    "..E.conditions[v.when],58,18,t)
            txt(723,524,"FIRST UNLOCK    LV "..unlock.."      /      REPEATS EVERY "..(period*10).." LEVELS",16,m,true)
            txt(723,582,stacks.." STACKS    /    "..E.stacks(10000,i,#list).." AT MAX LEVEL",20,a,true)
            rect(723,634,745,9,p.dark,4)
            if stacks>0 then rect(723,634,745*stacks/E.stacks(10000,i,#list),9,a,4) end
            wrap(723,687,"Every 10 levels unlocks one original and one bonus talent. Bonuses stack while equipped.",68,16,m)
        end
        txt(102,784,i.." / "..#list,15,m,true)
    end
    txt(800,814,"Q E / LT RT   SECTION        UP DOWN   ENTRY        LEFT RIGHT   10 ENTRIES        TAB / LB RB   MAIN TAB",15,a,true,1)
end
return D

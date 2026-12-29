-- FieldKit's shared style, no gameplay-native mutations in renderer.
local U={}
local Toggle=require("@/fieldkit_toggle_ui")
local petActions={{id="summon",label="Summon"},{id="release",label="Release / recall"},{id="train",label="Train +1 level"},{id="feed",label="Feed"},{id="hydrate",label="Hydrate"},{id="abandon",label="Abandon"},{id="kill",label="Kill"},{id="rename",label="Rename"}}
local function clamp(n,a,b)return math.max(a,math.min(b,n)) end
local function page(i,n)return math.floor((i-1)/n)*n+1 end
local function text(v)return v==nil and "UNAVAILABLE" or tostring(v) end
function U.petInput(X,bind,localBind,notify)
    local roster=X.pets.store:roster();local shop=X.pets.catalog
    local owned=X.petFocus=="roster";local rows=owned and roster or shop;local field=owned and "petRosterIndex" or "petShopIndex"
    X[field]=clamp(X[field] or 1,1,math.max(1,#rows))
    if bind("left") or bind("right") then X.petFocus=owned and "shop" or "roster";X.petConfirm=nil
    elseif bind("up") then X[field]=math.max(1,X[field]-1);X.petConfirm=nil
    elseif bind("down") then X[field]=math.min(math.max(1,#rows),X[field]+1);X.petConfirm=nil
    elseif bind("pageup") then X[field]=math.max(1,X[field]-7);X.petConfirm=nil
    elseif bind("pagedown") then X[field]=math.min(math.max(1,#rows),X[field]+7);X.petConfirm=nil
    elseif owned and localBind("prev") then X.petAction=(X.petAction-2)%#petActions+1;X.petConfirm=nil
    elseif owned and localBind("next") then X.petAction=X.petAction%#petActions+1;X.petConfirm=nil
    elseif bind("confirm") then
        local r=rows[X[field]]
        if not r then return end
        if owned then
            if r.id~=X.petRenderedRoster then notify("Pet list changed; select again");return end
            local a=petActions[X.petAction]
            if a.id=="rename" then X.gear.edit={id="pet_"..r.id,text="",letter="A",i=1};return end
            local destructive=a.id=="abandon" or a.id=="kill"
            local code=tostring(r.id)..":"..a.id
            if destructive and X.petConfirm~=code then X.petConfirm=code;notify("Confirm "..a.label.." for pet #"..r.id.." — press again");return end
            X.petConfirm=nil;X.pets:action(r.id,a.id)
        elseif r.model and r.model==X.petRenderedShop then X.pets:purchase(r.model)
        else notify("Animal unavailable; wait for catalog") end
    end
end
function U.garageInput(X,bind,notify)
    local g=X.garage;local rows=g.rows;local right=X.garageFocus=="mods"
    X.garageIndex=clamp(X.garageIndex or 1,1,math.max(1,#rows))
    X.garageAction=clamp(X.garageAction or 1,1,#X.Garage.actions)
    if bind("left") then X.garageFocus="list";g:cancel()
    elseif bind("right") then X.garageFocus="mods";g:cancel()
    elseif bind("up") then
        if right then X.garageAction=math.max(1,X.garageAction-1) else X.garageIndex=math.max(1,X.garageIndex-1) end;g:cancel()
    elseif bind("down") then
        if right then X.garageAction=math.min(#X.Garage.actions,X.garageAction+1) else X.garageIndex=math.min(math.max(1,#rows),X.garageIndex+1) end;g:cancel()
    elseif bind("pageup") then
        if right then X.garageAction=X.garageAction>11 and 11 or X.garageAction>8 and 8 or 1
        else X.garageIndex=math.max(1,X.garageIndex-7) end;g:cancel()
    elseif bind("pagedown") then
        if right then X.garageAction=X.garageAction<8 and 8 or X.garageAction<11 and 11 or #X.Garage.actions
        else X.garageIndex=math.min(math.max(1,#rows),X.garageIndex+7) end;g:cancel()
    elseif right and (bind("confirm") or bind("remove")) then
        local r=rows[X.garageIndex];local a=X.Garage.actions[X.garageAction]
        if r and r.id==X.garageRendered then
            if bind("confirm") then g:action(r.id,a.id,1)
            elseif a.id=="tune" then g:action(r.id,a.id,-1) end
        else g:cancel();notify("Vehicle list changed; select again") end
    end
    local r=rows[X.garageIndex];g:select(r and r.id or nil)
end
function U.pets(ctx,X,account,note,toggleBind)
    local rect,txt,line,image,p=ctx.rect,ctx.txt,ctx.line,ctx.image,ctx.palette
    local S=X.pets.store;local roster=S:roster();local shop=X.pets.catalog
    local owned=X.petFocus=="roster";local ri=clamp(X.petRosterIndex or 1,1,math.max(1,#roster));local si=clamp(X.petShopIndex or 1,1,math.max(1,#shop))
    X.petRenderedRoster=roster[ri] and roster[ri].id;X.petRenderedShop=shop[si] and shop[si].model
    rect(90,66,1420,766,p.background,7);rect(90,66,1420,4,p.accent)
    txt(122,90,"FIELDKIT / PETS",30,p.accent,true)
    txt(1478,94,account,20,p.text,true,2)
    txt(122,137,string.format("OWNED  %d   |   DEPLOYED  %d   |   NO MOD PET LIMIT",S.count,#X.pets.order),15,p.muted,true)
    txt(1478,137,string.format("NEARBY BONUS  +%.2f%% DAMAGE   +%.2f%% XP",(X.pets.damage or 0)*100,(X.pets.xp or 0)*100),16,p.accent,true,2)
    line(122,166,1356,p.border)
    rect(112,181,675,477,p.panel,5);rect(799,181,689,477,p.panel,5)
    txt(134,197,"YOUR PETS",20,owned and p.accent or p.text,true)
    txt(765,203,#roster.." OWNED",12,p.muted,true,2)
    txt(821,197,"ANIMAL SHOP",20,not owned and p.accent or p.text,true)
    txt(1466,203,#shop.." MODELS",12,p.muted,true,2)
    local first=page(ri,7)
    for i=first,math.min(#roster,first+6) do
        local m=roster[i];local r=X.pets:entry(m.model);local a=X.pets.actors[m.id];local y=233+(i-first)*59
        local selected=owned and i==ri
        rect(132,y,635,53,selected and p.selected or p.card,4)
        if selected then rect(132,y,4,53,p.accent) end
        image("pets/"..r.art,141,y+3,47)
        txt(199,y+6,(X.gear.names["pet_"..m.id] or r.label).."  #"..m.id,15,p.text,true)
        txt(750,y+6,"LV "..m.level.." / 100",14,p.accent,true,2)
        local status=m.state=="F" and "FALLEN" or a and "DEPLOYED" or m.armed and "AWAITING DEPLOYMENT" or "RECALLED"
        txt(199,y+29,status,12,m.state=="F" and p.warning or p.muted,true)
        txt(750,y+29,m.state=="A" and string.format("+%.2f%% DMG / +%.2f%% XP",m.level*.1,m.level*.05) or "ABANDON ONLY",11,p.muted,true,2)
    end
    first=page(si,7)
    for i=first,math.min(#shop,first+6) do
        local r=shop[i];local y=233+(i-first)*59;local selected=not owned and i==si
        rect(819,y,649,53,selected and p.selected or p.card,4)
        if selected then rect(819,y,4,53,p.accent) end
        image("pets/"..r.art,828,y+3,47)
        txt(886,y+6,r.label,15,p.text,true)
        txt(1452,y+6,"$"..r.price,15,p.accent,true,2)
        txt(886,y+29,r.status,12,r.status=="AVAILABLE" and p.muted or p.warning,true)
        txt(1452,y+29,r.kind:upper(),11,p.muted,true,2)
    end
    if #roster==0 then txt(448,411,"No owned pets — choose an animal to buy",19,p.muted,true,1) end
    rect(112,669,1376,148,p.dark,5)
    local m=owned and roster[ri] or nil;local r=not owned and shop[si] or nil
    if not S.ready or not X.pets.active then
        txt(134,688,S.ready and "Pets unavailable in current gameplay" or S.status,18,p.warning,true)
    elseif m then
        local selected=X.petAction or 1
        for i,a in ipairs(petActions) do
            local x=134+(i-1)*165
            rect(x,686,158,38,i==selected and p.selected or p.card,3)
            txt(x+79,697,a.label,12,i==selected and p.accent or p.text,true,1)
        end
        local a=petActions[selected]
        local care=X.pets.care and X.pets.care[tostring(m.id)] or {food=900,water=600}
        local detail=(a.id=="feed" or a.id=="hydrate") and ("Food "..math.round((care.food or 900)/9).."% | Water "..math.round((care.water or 600)/6).."%") or a.id=="rename" and "Name this pet or clear to restore." or a.id=="train" and (m.level==100 and "MAX LEVEL" or ("TRAINING COST  $"..X.PetCatalog.trainPrice(m.level))) or a.id=="release" and "Release from active duty; retain ownership." or a.id=="summon" and "Deploy this owned pet outdoors nearby." or a.id=="abandon" and "Permanently remove from your roster; no refund." or "Only confirmed deployed pet; permanent death."
        txt(134,740,detail,15,p.text,true)
        txt(134,773,X.petConfirm and "PRESS CONFIRM AGAIN TO COMPLETE" or "Q / E or LT / RT choose action   |   ENTER / A confirm",14,X.petConfirm and p.warning or p.muted,true)
    elseif r then
        image("pets/"..r.art,134,681,100)
        txt(252,686,r.label,22,p.accent,true)
        txt(252,721,"PURCHASE  $"..r.price.."  |  LEVEL 1",16,p.text,true)
        txt(252,751,"Enter / A — spawn verified animal first, then charge selected account.",14,p.muted,false)
        txt(252,776,"Illustration • actual game model availability and AI vary by species.",12,p.muted,false)
    end
    if X.pets.job or X.pets.pending then txt(1465,789,"DEPLOYMENT IN PROGRESS",14,p.accent,true,2)
    elseif note and note~="" then txt(1465,789,note:sub(1,65),12,p.warning,false,2) end
    local protection=X.pets.invincible and ("INVINCIBILITY ON  /  "..X.pets:protectionCount().."/"..#X.pets.order.." PROTECTED") or "INVINCIBILITY OFF"
    txt(800,91,protection,15,X.pets.invincible and p.accent or p.muted,true,1)
    txt(800,113,(toggleBind or "RMB / Y").." TOGGLE",12,p.muted,true,1)
    txt(800,854,"LEFT / RIGHT PANEL   |   UP / DOWN SCROLL   |   PGUP / PGDN PAGE   |   TAB / L1 R1 MAIN TAB",15,p.muted,true,1)
end
function U.garage(ctx,X,note)
    local rect,txt,line,image,p=ctx.rect,ctx.txt,ctx.line,ctx.image,ctx.palette
    local g=X.garage;local rows=g.rows;local idx=clamp(X.garageIndex or 1,1,math.max(1,#rows));local r=rows[idx]
    X.garageRendered=r and r.id;local right=X.garageFocus=="mods";local action=clamp(X.garageAction or 1,1,#X.Garage.actions)
    local gold={.95,.76,.40,1};local green=Toggle.color(true);local red=Toggle.color(false)
    local owned,keys=0,0
    for _,v in ipairs(rows) do if v.reg then owned+=1;if v.reg.cloned then keys+=1 end end end
    rect(55,66,1490,775,p.background,8);rect(55,66,1490,4,p.accent)
    txt(78,87,"FIELDKIT / GARAGE",30,p.accent,true,0,500)
    -- Fleet counters are live registry counts, not stock game garage inventory.
    local function summary(x,label,value,c)
        rect(x,83,170,57,p.card,5);txt(x+12,90,label,12,p.muted,true,0,146);txt(x+12,107,tostring(value),20,c,true,0,146)
    end
    summary(635,"FLEET",#rows,p.text);summary(815,"REGISTERED",owned.."/"..X.Garage.maxOwned,p.accent)
    summary(995,"CLONED KEYS",keys,gold);summary(1175,"PAYMENT",X.paymentLabel(),p.text)
    line(78,150,1444,p.border)
    -- Three independently legible panes.
    rect(77,162,380,638,p.panel,6);rect(469,162,476,638,p.panel,6);rect(957,162,566,638,p.panel,6)
    txt(93,178,"YOUR VEHICLES",20,not right and p.accent or p.text,true,0,240)
    txt(441,184,#rows.." TRACKED",12,p.muted,true,2,96)
    local first=page(idx,7)
    for i=first,math.min(#rows,first+6) do
        local v=rows[i];local y=215+(i-first)*78;local selected=i==idx
        rect(89,y,356,70,selected and p.selected or p.card,4)
        if selected then rect(89,y,4,70,not right and p.accent or gold) end
        image("garage/"..v.kind,99,y+10,48)
        txt(157,y+8,v.label,16,p.text,true,0,228)
        txt(430,y+9,"#"..v.id,11,p.muted,true,2,42)
        local status=v.reg and (v.expired and "OWNED / LAST KNOWN" or "OWNED / LIVE") or v.expired and "NOT STREAMED" or g.current==v.id and "CURRENT DRIVER" or g.last==v.id and "LAST VEHICLE" or v.source
        txt(157,y+29,status,12,v.expired and p.warning or p.muted,true,0,270)
        txt(157,y+48,v.plate or "PLATE UNAVAILABLE",11,p.muted,false,0,124)
        txt(430,y+48,v.reg and (v.reg.cloned and "KEY CLONED" or v.reg.tier==2 and "ADV GPS" or v.reg.tier==1 and "GPS" or "REGISTERED") or "UNREGISTERED",11,v.reg and v.reg.cloned and gold or p.accent,true,2,125)
    end
    if #rows==0 then txt(267,430,"No tracked vehicles",18,p.muted,true,1,340) end
    txt(267,775,idx.."/"..math.max(1,#rows),13,p.muted,true,1)
    if not r then
        image("garage/vehicle",637,239,140)
        txt(707,411,"Drive a vehicle, park it, then open Garage.",17,p.text,true,1,430)
        txt(1240,420,"No tracked vehicles",17,p.muted,true,1,500)
    else
        local d=r.details
        local active=d and not r.expired
        rect(481,174,452,218,p.dark,5)
        txt(495,187,r.label,24,p.accent,true,0,425)
        image("garage/"..r.kind,492,223,144)
        txt(647,226,r.kind:upper(),15,p.text,true,0,270)
        txt(647,247,r.year and tostring(r.year) or "YEAR UNAVAILABLE",13,p.muted,true,0,270)
        txt(647,270,active and d.distance and string.format("%.1f M AWAY",d.distance) or "NOT STREAMED / SYNCING",14,active and p.text or p.warning,true,0,270)
        txt(647,292,"PLATE "..(d and d.plate or r.plate or "—"),13,p.text,true,0,270)
        txt(647,313,"KIT "..(d and d.kit and string.format("%08X",d.kit) or "—"),12,p.muted,false,0,270)
        txt(647,331,"GROUPS "..(d and d.groups or "—"),12,p.muted,false,0,270)
        txt(495,373,"MODEL "..r.model,11,p.muted,false,0,425)
        local function health(x,y,label,v)
            local c=v and (v>=.75 and green or v>=.4 and gold or red) or p.muted
            txt(x,y,label,12,p.muted,true,0,230)
            txt(x+416,y,v and string.format("%.0f%%",v*100) or "—",14,c,true,2,125)
            rect(x,y+21,416,8,p.card,4)
            if v then local amount=clamp(v,0,1);if amount>0 then rect(x,y+21,416*amount,8,c,4) end end
        end
        rect(481,402,452,167,p.dark,5);txt(495,412,"VEHICLE CONDITION",16,p.text,true,0,420)
        health(498,439,"ENGINE",d and d.engine);health(498,482,"BODY",d and d.body);health(498,525,"TANK",d and d.tank)
        rect(481,579,220,64,p.card,4);rect(713,579,220,64,p.card,4)
        txt(495,589,"EST. MAX SPEED",12,p.muted,true,0,196);txt(495,609,d and d.maxSpeed and string.format("%.0f km/h",d.maxSpeed*3.6) or "—",19,p.accent,true,0,196)
        txt(727,589,"CURRENT SPEED",12,p.muted,true,0,196);txt(727,609,d and d.speed and string.format("%.0f km/h",d.speed*3.6) or "—",19,p.text,true,0,196)
        -- Access card: no misleading promise that an offline vehicle is spawned or reachable.
        rect(481,653,452,135,r.reg and r.reg.cloned and {.18,.15,.10,1} or p.dark,5)
        rect(481,653,4,135,gold)
        txt(495,665,"VEHICLE KEY",17,gold,true,0,425)
        txt(495,691,r.reg and r.reg.cloned and "KEY CLONED" or "NO CLONED KEY",20,r.reg and r.reg.cloned and green or p.muted,true,0,425)
        txt(495,721,r.reg and r.reg.cloned and "Unlock verified vehicle within 35 m" or "Clone and register a driven vehicle",13,p.text,false,0,425)
        txt(495,746,r.reg and (r.reg.tier==2 and "ADVANCED" or r.reg.tier==1 and "STANDARD" or "REGISTERED") or "UNREGISTERED",12,p.muted,true,0,170)
        txt(917,746,g.trackKey and g.trackKey==r.regKey and "TRACKING" or "",12,p.accent,true,2,245)
        -- All actions remain visible. Explicit states share the original FieldKit toggle.
        local values={
            repair="SERVICE",wash=d and d.dirt and string.format("DIRT %.2f",d.dirt) or "—",
            tune=string.format("TIER %d / 5  |  +%d%% POWER",r.rank,r.rank*5),
            plate=r.plateOriginal and "RESTORE ORIGINAL" or "APPLY FIELDKIT PLATE",
            clone=r.reg and r.reg.cloned and "KEY CLONED" or "$"..X.Garage.keyPrice,
            usekey="UNLOCK VEHICLE",revokekey="CONFIRM / NO REFUND",
            register="FREE / CONFIRM",standard="$"..X.Garage.prices.standard,
            advanced="$"..(X.Garage.prices.advanced-(r.reg and r.reg.tier==1 and X.Garage.prices.standard or 0)),
            track=g.trackKey and g.trackKey==r.regKey and "TRACKING" or "SET MAP TARGET",deregister="CONFIRM / NO REFUND"}
        local function header(y,label,c)txt(973,y,label,15,c,true,0,520) end
        header(178,"SERVICES & TUNING",right and action<8 and p.accent or p.text)
        header(420,"KEY MANAGEMENT",gold)
        header(543,"REGISTRATION & TRACKING",right and action>=11 and p.accent or p.text)
        for i,a in ipairs(X.Garage.actions) do
            local y=i<=7 and 202+(i-1)*30 or i<=10 and 443+(i-8)*30 or 564+(i-11)*30
            local selected=right and i==action;local available=not not g:available(r,a.id)
            local gc=i>=8 and i<=10 and gold or p.accent
            rect(969,y,542,27,selected and p.selected or p.card,3)
            if selected then rect(969,y,4,27,gc) end
            txt(981,y+6,a.label,14,available and p.text or p.muted,true,0,285)
            local state
            if available and d then
                if a.id=="tyres" then state=not d.tyres
                elseif a.id=="lock" then state=d.locked==2
                elseif a.id=="engine" then state=d.engineRunning end
            end
            if state~=nil then
                Toggle.draw(rect,txt,1379,y+1,119,25,state)
                if a.id=="tyres" and state then txt(1367,y+7,"REINFORCED",10,green,true,2,90) end
            else
                local val=available and values[a.id] or (a.id=="clone" and r.reg and r.reg.cloned and "KEY CLONED" or "UNAVAILABLE")
                txt(1496,y+6,val or "—",13,available and gc or p.muted,true,2,210)
            end
        end
        local pending=g.confirmId==r.id and g.confirmAction
        if pending then
            rect(969,718,542,70,{.22,.17,.08,1},4)
            txt(981,730,"PRESS CONFIRM AGAIN TO COMPLETE",15,gold,true,0,515)
            txt(981,751,g.confirmPrice and ("$"..g.confirmPrice) or "$0",19,p.text,true,0,180)
            txt(1496,755,g.confirmAccount or "",13,p.text,true,2,300)
        else
            rect(969,718,542,70,p.dark,4)
            txt(981,729,"SERVICE RANGE: 35 M",13,p.muted,true,0,510)
            txt(981,752,"Registered vehicles retain keys and trackers.",13,p.text,false,0,510)
        end
    end
    -- No overlapping notification and control text.
    if note and note~="" then txt(800,809,note,15,p.warning,true,1,1410) end
    txt(800,853,"LEFT / RIGHT PANEL   |   UP / DOWN SELECT   |   PAGE UP / DOWN JUMP   |   ENTER / A APPLY   |   DELETE / X LOWER TUNE",14,p.muted,true,1,1450)
end
return U

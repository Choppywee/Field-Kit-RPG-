-- FieldKit's shared style, no gameplay-native mutations in renderer.
local U={}
local petActions={{id="summon",label="Summon"},{id="release",label="Release / recall"},{id="train",label="Train +1 level"},{id="abandon",label="Abandon"},{id="kill",label="Kill"}}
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
            local destructive=a.id=="abandon" or a.id=="kill"
            local code=tostring(r.id)..":"..a.id
            if destructive and X.petConfirm~=code then X.petConfirm=code;notify("Confirm "..a.label.." for pet #"..r.id.." — press again");return end
            X.petConfirm=nil;X.pets:action(r.id,a.id)
        elseif r.model and r.model==X.petRenderedShop then X.pets:purchase(r.model)
        else notify("Animal unavailable; wait for catalog") end
    end
end
function U.garageInput(X,bind,notify)
    local rows=X.garage.rows;local right=X.garageFocus=="mods"
    X.garageIndex=clamp(X.garageIndex or 1,1,math.max(1,#rows))
    X.garageAction=clamp(X.garageAction or 1,1,#X.Garage.actions)
    if bind("left") then X.garageFocus="list"
    elseif bind("right") then X.garageFocus="mods"
    elseif bind("up") then
        if right then X.garageAction=math.max(1,X.garageAction-1) else X.garageIndex=math.max(1,X.garageIndex-1) end
    elseif bind("down") then
        if right then X.garageAction=math.min(#X.Garage.actions,X.garageAction+1) else X.garageIndex=math.min(math.max(1,#rows),X.garageIndex+1) end
    elseif bind("pageup") and not right then X.garageIndex=math.max(1,X.garageIndex-7)
    elseif bind("pagedown") and not right then X.garageIndex=math.min(math.max(1,#rows),X.garageIndex+7)
    elseif right and (bind("confirm") or bind("remove")) then
        local r=rows[X.garageIndex];local a=X.Garage.actions[X.garageAction]
        if r and r.id==X.garageRendered then
            if bind("confirm") then X.garage:action(r.id,a.id,1)
            elseif a.id=="tune" then X.garage:action(r.id,a.id,-1) end
        else notify("Vehicle list changed; select again") end
    end
    local r=rows[X.garageIndex];X.garage:select(r and r.id or nil)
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
        txt(199,y+6,r.label.."  #"..m.id,15,p.text,true)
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
            local x=134+(i-1)*264
            rect(x,686,250,38,i==selected and p.selected or p.card,3)
            txt(x+125,697,a.label,15,i==selected and p.accent or p.text,true,1)
        end
        local a=petActions[selected]
        local detail=a.id=="train" and (m.level==100 and "MAX LEVEL" or ("TRAINING COST  $"..X.PetCatalog.trainPrice(m.level))) or a.id=="release" and "Release from active duty; retain ownership." or a.id=="summon" and "Deploy this owned pet outdoors nearby." or a.id=="abandon" and "Permanently remove from your roster; no refund." or "Only confirmed deployed pet; permanent death."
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
    X.garageRendered=r and r.id;local right=X.garageFocus=="mods"
    rect(90,66,1420,766,p.background,7);rect(90,66,1420,4,p.accent)
    txt(122,90,"FIELDKIT / GARAGE",30,p.accent,true)
    txt(1478,94,"LIVE VEHICLE SESSION",20,p.text,true,2)
    txt(122,137,#rows.." TRACKED   |   CURRENT / LAST / PREVIOUSLY DRIVEN",15,p.muted,true)
    txt(1478,137,"SERVICES & TUNING  •  FREE",15,p.accent,true,2)
    line(122,166,1356,p.border)
    rect(112,181,521,548,p.panel,5);rect(645,181,843,548,p.panel,5)
    txt(134,197,"YOUR VEHICLES",20,not right and p.accent or p.text,true)
    txt(611,203,#rows.." TRACKED",12,p.muted,true,2)
    local first=page(idx,7)
    for i=first,math.min(#rows,first+6) do
        local v=rows[i];local y=233+(i-first)*68;local selected=not right and i==idx
        rect(132,y,481,62,selected and p.selected or p.card,4)
        if selected then rect(132,y,4,62,p.accent) end
        image("garage/"..v.kind,142,y+6,49)
        txt(201,y+8,v.label,16,p.text,true)
        txt(596,y+8,"#"..v.id,14,p.muted,true,2)
        txt(201,y+34,v.expired and "NOT STREAMED" or g.current==v.id and "CURRENT DRIVER" or g.last==v.id and "LAST VEHICLE" or v.source,12,v.expired and p.warning or p.muted,true)
        txt(596,y+34,"TUNE "..v.rank.."/5",12,p.accent,true,2)
    end
    if not r then
        txt(372,405,"No tracked vehicles",20,p.muted,true,1)
        txt(1065,326,"Drive a vehicle, park it, then open Garage.",21,p.text,true,1)
        image("garage/vehicle",975,375,180)
    else
        local d=r.details
        image("garage/"..r.kind,670,209,140)
        txt(829,211,r.label,24,p.accent,true)
        txt(829,244,r.kind:upper().."  |  "..(r.year and tostring(r.year) or "YEAR UNAVAILABLE"),14,p.muted,true)
        txt(829,268,"MODEL "..r.model,12,p.muted,false)
        txt(829,292,d and d.distance and string.format("%.1f M AWAY",d.distance) or "NOT STREAMED / SYNCING",14,d and p.text or p.warning,true)
        txt(829,315,"PLATE "..(d and d.plate or "—").."  |  KIT "..(d and d.kit and string.format("%08X",d.kit) or "—").."  |  GROUPS "..(d and d.groups or "—"),12,p.muted,false)
        local function health(v)return v and string.format("%.0f%%",v*100) or "—" end
        rect(665,357,803,85,p.dark,3)
        txt(680,368,"ENGINE",12,p.muted,true);txt(680,390,health(d and d.engine),19,p.text,true)
        txt(842,368,"BODY",12,p.muted,true);txt(842,390,health(d and d.body),19,p.text,true)
        txt(1004,368,"TANK",12,p.muted,true);txt(1004,390,health(d and d.tank),19,p.text,true)
        txt(1166,368,"EST. MAX SPEED",12,p.muted,true);txt(1166,390,d and d.maxSpeed and string.format("%.0f km/h",d.maxSpeed*3.6) or "—",17,p.text,true)
        local values={
            repair="SERVICE",wash=d and d.dirt and string.format("DIRT %.2f",d.dirt) or "—",
            tyres=d and type(d.tyres)=="boolean" and (d.tyres and "STANDARD" or "REINFORCED") or "—",
            tune=string.format("TIER %d / 5  |  +%d%% POWER",r.rank,r.rank*5),
            lock=d and d.locked and (d.locked==1 and "UNLOCKED" or d.locked==2 and "LOCKED" or "OTHER") or "—",
            engine=d and type(d.engineRunning)=="boolean" and (d.engineRunning and "ON" or "OFF") or "—",
            plate=r.plateOriginal and "RESTORE ORIGINAL" or "APPLY FIELDKIT PLATE"}
        for i,a in ipairs(X.Garage.actions) do
            local y=452+(i-1)*40;local sel=right and i==X.garageAction
            local available=g:available(r,a.id)
            rect(665,y,803,36,sel and p.selected or p.card,3)
            if sel then rect(665,y,4,36,p.accent) end
            txt(681,y+10,a.label,15,available and p.text or p.muted,true)
            txt(1451,y+10,available and values[a.id] or "UNAVAILABLE",13,available and p.accent or p.muted,true,2)
        end
    end
    rect(112,740,1376,77,p.dark,5)
    txt(134,753,"ENTER / A APPLY   |   DELETE / X LOWER ENGINE TUNE   |   LEFT / RIGHT CHANGE PANEL",15,p.text,true)
    txt(134,779,"Live kit metadata only; stock stored-car list and cosmetic apply unavailable.",13,p.muted,false)
    if note and note~="" then txt(1466,779,note:sub(1,53),12,p.warning,false,2) end
    txt(800,854,"UP / DOWN SCROLL   |   PGUP / PGDN PAGE   |   TAB / L1 R1 MAIN TAB",15,p.muted,true,1)
end
return U

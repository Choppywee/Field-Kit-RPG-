-- Appended to the existing mock host setup by run_unified_tests.py.
charId=0x072B3FF4
for i=1,25 do step() end
rowByName["Enable FieldKit inventory"](true)
for i=1,45 do step() end
local lastStep="startup"
local runStep=step
step=function(k,p) lastStep=tostring(k or p or "idle");runStep(k,p) end
local function tab(body)
    expect(has(body),"expected current page: "..body.." after "..lastStep.." | "..table.concat(drawn," / "):sub(1,250).." LOG "..table.concat(log," | "):sub(-2000))
    for _,name in ipairs({"CHARACTER SHEET","MEDICAL","TALENTS","INVENTORY","PARTY","PETS","GARAGE","CODEX","WEAPON UPGRADES","CLOTHING UPGRADES","FACTIONS","INTEL","CONTRACTS","RESEARCH","IMPLANTS","SETTINGS"}) do
        expect(has(name),"shared tab label missing: "..name.." after "..lastStep.." log "..table.concat(log," / "):sub(-1300))
    end
end
local function noPage()
    expect(not has("CHARACTER SHEET"),"shared header closed")
end
local function loadingPreview(label)
    if not CAPTURE_PREVIEW then return end
    local w,h=viewportW,viewportH;viewportW,viewportH=1600,900
    drawOps={};captureDraws=true;hudfn();captureDraws=false
    for _,op in ipairs(drawOps) do
        local fields={}
        for i,v in ipairs(op) do fields[i]=tostring(v):gsub("|","/"):gsub("\n"," ") end
        print("COMPANION_"..label.."|"..table.concat(fields,"|"))
    end
    viewportW,viewportH=w,h
end
-- Phone input may overlap the game's wheel or a FieldKit shortcut. Test the
-- actual main tick with an independent phone action and native overlay.
do
 local phone,wheel=j("INPUT_PHONE"),j("INPUT_OPEN_WHEEL_MENU")
 local x
 for i=1,80 do local k,v=debug.getupvalue(tickfn,i);if k=="X" then x=v;break end end
 expect(x~=nil,"phone guard fixture")
 extra.observedBlocks={};step();expect(not extra.observedBlocks[phone],"idle phone never suppressed")
 -- Open/close the UI: still protect navigation inside it, release after close.
 extra.observedBlocks={};step("C");expect(extra.observedBlocks[phone],"actual UI keeps native phone input isolated")
 step("ESCAPE");extra.observedBlocks={};step();expect(not extra.observedBlocks[phone],"closed UI no phone suppression")
 extra.phonePressed=true;extra.observedBlocks={};step("I");noPage()
 expect(not extra.observedBlocks[phone] and not extra.observedBlocks[wheel],"native phone takes priority over inventory and wheel suppression")
 extra.observedBlocks={};step("WHEEL");noPage();expect(not extra.observedBlocks[phone] and not extra.observedBlocks[wheel],"simultaneous wheel request yields to phone")
 extra.observedBlocks={};step("F6");noPage();expect(not extra.observedBlocks[phone],"phone request beats overlapping settings hotkey")
 extra.observedBlocks={};step("F8");expect(not has("FIELDKIT LAB") and not extra.observedBlocks[phone],"phone request beats overlapping lab hotkey")
 extra.phonePressed=false;phoneOpen=true;extra.observedBlocks={};step()
 expect(not extra.observedBlocks[phone] and not overlay,"native phone open without FieldKit taking ownership")
 phoneOpen=false;step();extra.observedBlocks={};x.blockMenu(true);expect(not extra.observedBlocks[phone],"construction placement does not suppress phone")
 extra.observedBlocks={};x.blockMenu();expect(not extra.observedBlocks[phone],"out-of-context guard cannot block phone")
 local tickCore,flightList;for i=1,100 do local k,v=debug.getupvalue(tickfn,i);if k=="tick" then tickCore=v;break end;if not k then break end end
 if tickCore then for i=1,150 do local k,v=debug.getupvalue(tickCore,i);if k=="flightBlocks" then flightList=v;break end;if not k then break end end end
 expect(flightList and not table.find(flightList,phone) and table.find(flightList,j("INPUT_ATTACK")),"flight phone action free while other safety controls retained")
 extra.observedBlocks=nil;extra.phonePressed=nil;step("C");tab("LIVE CHARACTER PROFILE");step("ESCAPE");step();noPage()
 print("PASS 1.5.5 phone input isolation: idle, UI close, native phone priority, overlapping shortcuts, native phone overlay ownership and placement")
end
-- Every legacy entry point opens the same shell; six body markers are distinct.
step("F6");for i=1,15 do step() end
for i=1,7 do step("Q") end;tab("Fractured category")
step("RIGHT");tab("Boss health multiplier")
step("DOWN");step("RIGHT");expect(stored.settings_v1.frHealth==11,"Fractured slider persisted")
step("LEFT");step("UP");step("LEFT");expect(stored.settings_v1.frHealth==10 and stored.settings_v1.frCategory==1,"Fractured category restored")
step("Q");tab("Custom soundtrack");loadingPreview("MUSIC")
step("DOWN");step("RIGHT");expect(stored.settings_v1.musicVolume==45,"music slider persisted")
step("UP");step("UP");step("ENTER")
expect(stored.settings_v1.musicVolume==40 and stored.settings_v1.musicLoop,"music reset")
step("ESCAPE");step();noPage()
print("PASS F6 soundtrack page, volume slider and restore defaults")
step("C");tab("LIVE CHARACTER PROFILE");loadingPreview("CHARACTER")
step("TAB");tab("FIELDKIT / MEDICAL");step("TAB");tab("FIELDKIT / TALENT TREE");loadingPreview("TALENTS")
expect(has("TALENT POINTS") and has("CURRENT RANK") and has("BRANCHES"),"modern talent inspector and sidebar visible")
print("PASS modern talent tree rendered through main UI")
step("TAB");tab("LIVE INVENTORY");loadingPreview("INVENTORY")
step("TAB");tab("FIELDKIT / SHOP")
step("TAB");tab("FIELDKIT / FINANCE")
step("TAB");tab("YOUR PARTY")
step("TAB");tab("FIELDKIT / PETS")
step("TAB");tab("FIELDKIT / GARAGE")
step("TAB");tab("FIELDKIT / CODEX");tab("UNTIL DEATH, AND BEYOND")
step("E");tab("Thorns")
step("E");tab("Gunslinger")
step("E");tab("FIRST UNLOCK")
step("E");tab("BODY ARMOR")
step("E");tab("FRACTURE HUNTS");step("E");tab("LEONIDA WILDS");step("E");tab("ARTIFACTS OF LAZARUS");step("E");tab("BIOLOGICAL MATERIALS");step("E");tab("MEDICAL FIELD MANUAL");step("E");tab("IMPLANT CATALOG");step("E");tab("CONTRACTS OF LEONIDA");step("E");tab("RADIATION / DUST EXPOSURE");step("E");tab("BASE OF OPERATIONS / EXPEDITION");step("E");tab("FACTION WARFARE / FIELD MANUAL");step("E");tab("INDUSTRIAL PRODUCTION / BLUEPRINTS");step("E");tab("UNTIL DEATH, AND BEYOND");step("E");tab("Thorns")
step("TAB");tab("FIELDKIT / WEAPON UPGRADES")
step("TAB");tab("FIELDKIT / CLOTHING UPGRADES")
step("TAB");tab("FIELDKIT / BASE OF OPERATIONS")
extra.buildEntryWatch=0
step("TAB");tab("FIELDKIT / BUILDING")
for i=1,8 do step();tab("FIELDKIT / BUILDING") end
expect(extra.buildEntryWatch==0,"Building navigation and idle must not touch the object pool")
extra.buildEntryWatch=nil
print("PASS actual Building tab navigation and idle without object pool access")
step("TAB");tab("FIELDKIT / FACTIONS");tab("The Infected");tab("LOCKED ENEMY");step("DOWN");tab("Raider crews and armed criminals.");step(nil,"DPAD_UP");tab("Military remnants and law enforcement.")
step("TAB");tab("FIELDKIT / OUTBREAK INTELLIGENCE");step();tab("EST. POPULATION");step("TAB");tab("FIELDKIT / CONTRACTS");step("TAB");tab("FIELDKIT / LAZARUS RESEARCH");step("TAB");tab("FIELDKIT / LAZARUS IMPLANTS");step("TAB");tab("CONTROL CENTER")
for i=1,3 do step() end
step("TAB");tab("LIVE CHARACTER PROFILE")
step(nil,"LB");tab("CONTROL CENTER")
for i=1,3 do step() end
step(nil,"LB");tab("FIELDKIT / LAZARUS IMPLANTS");step(nil,"LB");tab("FIELDKIT / LAZARUS RESEARCH");step(nil,"LB");tab("FIELDKIT / CONTRACTS");step(nil,"LB");tab("FIELDKIT / OUTBREAK INTELLIGENCE");step(nil,"LB");tab("FIELDKIT / FACTIONS");step(nil,"LB");tab("FIELDKIT / BUILDING")
step(nil,"LB");tab("FIELDKIT / BASE OF OPERATIONS")
step(nil,"LB");tab("FIELDKIT / CLOTHING UPGRADES")
step(nil,"LB");tab("FIELDKIT / WEAPON UPGRADES")
step(nil,"LB");tab("FIELDKIT / CODEX")
step(nil,"LB");tab("FIELDKIT / GARAGE")
step(nil,"LB");tab("FIELDKIT / PETS")
step(nil,"LB");tab("YOUR PARTY")
step(nil,"LB");tab("FIELDKIT / FINANCE")
step(nil,"LB");tab("FIELDKIT / SHOP")
step(nil,"LB");tab("LIVE INVENTORY")
step(nil,"LB");tab("FIELDKIT / TALENT TREE")
step(nil,"LB");tab("FIELDKIT / MEDICAL");step(nil,"LB");tab("LIVE CHARACTER PROFILE")
step("ESCAPE");noPage()
step(nil,"LS");tab("LIVE CHARACTER PROFILE")
step(nil,{"LB","DPAD_LEFT"});tab("CONTROL CENTER")
for i=1,3 do step() end
step(nil,{"LB","DPAD_LEFT"});noPage()
-- New Party shortcut: both chord orders, held debounce, direct switch, and
-- existing menu navigation still functions when using a plain shoulder.
step(nil,"RB");noPage()
step(nil,{"RB","DPAD_DOWN"});tab("YOUR PARTY")
for i=1,6 do step(nil,{"RB","DPAD_DOWN"});tab("YOUR PARTY") end
step();step(nil,{"RB","DPAD_DOWN"});noPage()
step(nil,"DPAD_DOWN");noPage()
step(nil,{"RB","DPAD_DOWN"});tab("YOUR PARTY")
step("C");tab("LIVE CHARACTER PROFILE")
step("P");tab("YOUR PARTY")
step();step("P");noPage()
-- From Settings, the chord is a direct tab transition, not a row movement.
step("F6");tab("CONTROL CENTER");for i=1,3 do step() end
step(nil,{"RB","DPAD_DOWN"});tab("YOUR PARTY")
step("ESCAPE");noPage()
print("PASS Party keyboard/controller shortcut, both chord orders, held debounce, direct tab switching")
-- Direct shortcuts switch rather than creating another window.
step("I");tab("LIVE INVENTORY")
step("C");tab("LIVE CHARACTER PROFILE")
step(nil,{"LB","Y"});tab("LIVE INVENTORY")
step("F6");tab("CONTROL CENTER")
for i=1,3 do step() end
step("E");tab("Replace weapon wheel")
step(nil,"RT");tab("XP gain multiplier")
step("I");tab("LIVE INVENTORY")
-- Shop entry reproducer: visit each filter before testing other local inputs.
local sawUnnamed=false
for i=1,11 do step("E");tab("LIVE INVENTORY");expect(stored.settings_v1.enabled==true,"filter never disables FieldKit");if has("12AA9988") then sawUnnamed=true end end
step("TAB");step("/");for c in ("12AA9988"):gmatch(".") do step(c:byte()) end;step("ENTER");sawUnnamed=has("12AA9988");step(nil,"LB")
expect(sawUnnamed,"unnamed dynamic throwable displays fallback name in Shop")
print("PASS shop crash regression: unnamed catalog throwable displays fallback name; all 11 filters keep FieldKit enabled")
-- Local filters and search do not switch primary page.
step(nil,"LT");tab("LIVE INVENTORY")
step(nil,"RT");tab("LIVE INVENTORY")
step("/");tab("SEARCH:")
step(67);tab("SEARCH: C")
step("TAB");tab("SEARCH: C")
step("ESCAPE");tab("LIVE INVENTORY")
-- Context stays on inventory; Back dismisses context before the shell.
step("RMB");tab("LIVE INVENTORY")
step("ESCAPE");tab("LIVE INVENTORY")
step("ESCAPE");noPage()
-- The obsolete native pause bridge is absent; normal Settings still works.
for _,event in ipairs({"open","closed","registered","edit"}) do
    expect(eventCallbacks["fieldkit.pause."..event]==nil,"retired pause callback "..event)
end
expect(not table.find(eventsEmitted,"fieldkit.pause.ready") and not table.find(eventsEmitted,"fieldkit.pause.snapshot"),"no retired native bridge traffic")
step("F6");for i=1,3 do step() end;tab("CONTROL CENTER")
step("ESCAPE");step();noPage()
-- A failed attempted settings-to-inventory transition retains Settings.
step("F6");for i=1,3 do step() end
inVehicle=true
step("I");tab("CONTROL CENTER")
inVehicle=false;step();step("I");tab("LIVE INVENTORY")
hp-=1;step();tab("LIVE INVENTORY");hp+=1;step("ESCAPE");noPage()
-- Safety and master toggle. Settings remains reachable with the mod off.
step("F6");for i=1,3 do step() end
step("ENTER");tab("CONTROL CENTER")
expect(stored.settings_v1.enabled==false,"disable from settings persisted")
step("TAB");tab("CONTROL CENTER")
step("ENTER");tab("CONTROL CENTER")
expect(stored.settings_v1.enabled==true,"re-enable from settings persisted")
for i=1,45 do step() end
step("TAB");tab("LIVE CHARACTER PROFILE")
for i=1,45 do step() end
-- Real HUD coordinates for all five tabs at 720p, 1080p, ultrawide.
for _,size in ipairs({{1280,720},{1920,1080},{3440,1440}}) do
    viewportW,viewportH=size[1],size[2]
    for _,body in ipairs({"LIVE CHARACTER PROFILE","FIELDKIT / MEDICAL","FIELDKIT / TALENT TREE","LIVE INVENTORY","FIELDKIT / SHOP","FIELDKIT / FINANCE","YOUR PARTY","FIELDKIT / PETS","FIELDKIT / GARAGE","FIELDKIT / CODEX","FIELDKIT / WEAPON UPGRADES","FIELDKIT / CLOTHING UPGRADES","FIELDKIT / BASE OF OPERATIONS","FIELDKIT / BUILDING","FIELDKIT / FACTIONS","FIELDKIT / OUTBREAK INTELLIGENCE","FIELDKIT / CONTRACTS","FIELDKIT / LAZARUS RESEARCH","FIELDKIT / LAZARUS IMPLANTS","CONTROL CENTER"}) do
        drawOps={};captureDraws=true;step();captureDraws=false;tab(body)
        local sc=math.min(viewportW/1600,viewportH/900)
        local ox=(viewportW-1600*sc)/2;local oy=(viewportH-900*sc)/2
        local count=0
        for _,op in ipairs(drawOps) do
            if op[1]=="R" and math.abs(op[3]-(oy+16*sc))<.01 and math.abs(op[5]-34*sc)<.01 then
                count+=1
                expect(op[2]>=ox+195*sc-.01 and op[2]+op[4]<=ox+1437*sc+.01,"primary tab fits header")
            end
        end
        expect(count==20,"exactly twenty primary tabs rendered")
        if body=="LIVE INVENTORY" then
            local sc2=sc*.94;local ox2=ox+48*sc;local oy2=oy+42*sc
            local filtersSeen=0
            for _,op in ipairs(drawOps) do
                if op[1]=="T" and math.abs(op[3]-(oy2+110*sc2))<.01 then
                    filtersSeen+=1
                    expect(op[2]>=ox2+60*sc2-.01 and op[2]<=ox2+1536*sc2+.01,"inventory filter inside panel")
                end
            end
            expect(filtersSeen==11,"all inventory filters including Trade fit the shared content space")
        end
        if body=="CONTROL CENTER" then for i=1,3 do step() end end
        step("TAB")
    end
end
step("ESCAPE");noPage()
-- Binding capture owns input; a captured B must not open Inventory.
step("F6");for i=1,3 do step() end
for i=1,4 do step("E") end
tab("Inventory")
step("ENTER");for i=1,3 do step() end
step("I");tab("CONTROL CENTER")
expect(stored.settings_v1.bindKeys.inventory=="I","keyboard capture persists from unified settings")
for i=1,3 do step() end
step("I");tab("LIVE INVENTORY")
step();step("I");noPage()
-- No delayed native acknowledgement may close a later ordinary tab.
step("C");tab("LIVE CHARACTER PROFILE")
expect(eventCallbacks["fieldkit.pause.closed"]==nil,"no obsolete close handler");step();tab("LIVE CHARACTER PROFILE")
step("C");noPage()
for _,line in ipairs(log) do expect(not line:find("Runtime error;") and not line:find("HUD failed:"),"no runtime or render errors: "..line) end
print("PASS unified host: legacy shortcuts, sixteen actual page renderers, keyboard/controller cycling, local filters/settings, search/context, retired pause entry, unsafe transition, combat damage access, master toggle and 48 viewport/page combinations")

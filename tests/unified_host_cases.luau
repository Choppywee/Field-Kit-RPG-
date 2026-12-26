-- Appended to the existing mock host setup by run_unified_tests.py.
charId=0x072B3FF4
for i=1,25 do step() end
rowByName["Enable FieldKit inventory"](true)
for i=1,45 do step() end
local lastStep="startup"
local runStep=step
step=function(k,p) lastStep=tostring(k or p or "idle");runStep(k,p) end
local function tab(body)
    expect(has(body),"expected current page: "..body.." after "..lastStep.." | "..table.concat(drawn," / "):sub(1,250))
    for _,name in ipairs({"CHARACTER SHEET","TALENTS","INVENTORY","PARTY","PETS","GARAGE","CODEX","WEAPON UPGRADES","CLOTHING UPGRADES","SETTINGS"}) do
        expect(has(name),"shared tab label missing: "..name)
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
-- Every legacy entry point opens the same shell; six body markers are distinct.
step("F6");for i=1,15 do step() end
step("Q");tab("Fractured category")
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
step("TAB");tab("FIELDKIT / TALENT TREE");loadingPreview("TALENTS")
step("TAB");tab("LIVE INVENTORY");loadingPreview("INVENTORY")
step("TAB");tab("FIELDKIT / SHOP")
step("TAB");tab("FIELDKIT / FINANCE")
step("TAB");tab("YOUR PARTY")
step("TAB");tab("FIELDKIT / PETS")
step("TAB");tab("FIELDKIT / GARAGE")
step("TAB");tab("FIELDKIT / CODEX")
step("E");tab("Gunslinger")
step("E");tab("FIRST UNLOCK")
step("E");tab("BODY ARMOR")
step("E");tab("FRACTURE HUNTS");step("E");tab("Thorns")
step("TAB");tab("FIELDKIT / WEAPON UPGRADES")
step("TAB");tab("FIELDKIT / CLOTHING UPGRADES")
step("TAB");tab("CONTROL CENTER")
for i=1,3 do step() end
step("TAB");tab("LIVE CHARACTER PROFILE")
step(nil,"LB");tab("CONTROL CENTER")
for i=1,3 do step() end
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
step(nil,"LB");tab("LIVE CHARACTER PROFILE")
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
step("B");tab("LIVE INVENTORY")
step("C");tab("LIVE CHARACTER PROFILE")
step(nil,{"LB","Y"});tab("LIVE INVENTORY")
step("F6");tab("CONTROL CENTER")
for i=1,3 do step() end
step("E");tab("Replace weapon wheel")
step(nil,"RT");tab("XP gain multiplier")
step("B");tab("LIVE INVENTORY")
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
-- Native pause ownership is retained and non-settings pages are not mutable.
eventCallbacks["fieldkit.pause.open"]();step()
for i=1,3 do step() end
tab("Native pause entry")
step("TAB");tab("Native pause entry")
step("B");tab("Native pause entry")
step("ESCAPE");step();noPage()
expect(table.find(eventsEmitted,"fieldkit.pause.close"),"native pause return emitted")
-- A failed attempted settings-to-inventory transition retains Settings.
step("F6");for i=1,3 do step() end
inVehicle=true
step("B");tab("CONTROL CENTER")
inVehicle=false;step();step("B");tab("LIVE INVENTORY")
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
    for _,body in ipairs({"LIVE CHARACTER PROFILE","FIELDKIT / TALENT TREE","LIVE INVENTORY","FIELDKIT / SHOP","FIELDKIT / FINANCE","YOUR PARTY","FIELDKIT / PETS","FIELDKIT / GARAGE","FIELDKIT / CODEX","FIELDKIT / WEAPON UPGRADES","FIELDKIT / CLOTHING UPGRADES","CONTROL CENTER"}) do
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
        expect(count==12,"exactly twelve primary tabs rendered")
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
eventCallbacks["fieldkit.pause.closed"]();step();tab("LIVE CHARACTER PROFILE")
step("C");noPage()
for _,line in ipairs(log) do expect(not line:find("Runtime error;") and not line:find("HUD failed:"),"no runtime or render errors: "..line) end
print("PASS unified host: legacy shortcuts, eleven actual page renderers, keyboard/controller cycling, local filters/settings, search/context, native pause, unsafe transition, combat damage access, master toggle and 33 viewport/page combinations")

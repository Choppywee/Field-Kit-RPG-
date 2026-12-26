-- Run against the actual FieldKit main tick/render with the shared mock host.
-- Use the migrated keyboard inventory bind selected by unified_host_cases.
local inventoryKey=stored.settings_v1.bindKeys.inventory
local function since(n,needle)
    for i=n+1,#log do if log[i]:find(needle,1,true) then return true end end
    return false
end
local function idle(frames,display)
    for i=1,frames do
        step()
        if display then expect(has("LIVE INVENTORY"),"the inventory must remain visible during equip") end
    end
end
local function openInventoryForEquip()
    step(inventoryKey);expect(has("LIVE INVENTORY"),"open inventory")
    expect(has(cat.weapons[1].name or cat.weapons[1].label or "WEAPONS"),"inventory loaded")
end
local function closeInventoryAfterEquip()
    step(inventoryKey);noPage()
end
local before=#log
local attempts=nativeEquip
equipped=0
idle(12,false)
openInventoryForEquip()
step("ENTER")
expect(has("LIVE INVENTORY") and has("Equipping ") and equipped==0 and nativeEquip==attempts,"enqueue without closing or drawing in the selection frame")
local blocks=controlCalls
step(nil,"A")
expect(has("LIVE INVENTORY") and nativeEquip==attempts+1 and equipped~=W,"single deferred draw; repeated confirm is consumed")
step("TAB")
expect(has("LIVE INVENTORY"),"pending draw owns the input, not tab switching")
idle(8,true)
expect(controlCalls>blocks,"native menu input protection remains active during equip")
expect(equipped==W and nativeEquip==attempts+1 and since(before,"Equipped "),"carried native weapon confirmed in hand once")
expect(not has("EQUIPPING  |"),"pending indicator clears when in-hand draw is confirmed")
closeInventoryAfterEquip()

-- Native locker path: a stored weapon is materialized by one stock transaction,
-- returns a different live weapon type, and is then actually drawn.
storedGUIDHash=W;storedWeapons[W]=true;owned[W]=nil;equipped=0
actualSlot=0x7A78C04D;bridgeMode="accept";bridgeAliasOnly=true;drawnAlias=0x92D62A42
refuseInventoryEquip=true
idle(45,false)
local priorTakes,priorGeneric=bridgeTakes,inventoryEquip
before=#log
step(nil,{"LB","Y"});expect(has("LIVE INVENTORY") and has("STORED"),"controller opens inventory with stored weapon")
step(nil,"A");expect(has("LIVE INVENTORY") and has("Equipping "),"controller confirms locker equip without closing")
idle(55,true)
expect(equipped==drawnAlias and bridgeTakes==priorTakes+1 and inventoryEquip==priorGeneric and not storedWeapons[W],"one trunk transfer and actual alias draw while menu stays open")
expect(since(before,"Equipped "),"confirmed locker equip")
closeInventoryAfterEquip()

-- Refusal, then absent acknowledgment: one request, no duplicate mutation.
storedWeapons[W]=true;owned[W]=nil;equipped=0;bridgeMode="refuse";drawnAlias=nil;bridgeAliasOnly=false
idle(45,false)
openInventoryForEquip()
priorTakes=bridgeTakes;before=#log
step("ENTER");idle(40,true)
expect(bridgeTakes==priorTakes+1 and storedWeapons[W] and equipped==0 and not since(before,"Equipped "),"stock bridge refusal preserves original gun and keeps UI visible")
expect(since(before,"Equip not confirmed:"),"refusal reported")
closeInventoryAfterEquip()
storedWeapons[W]=true;owned[W]=nil;equipped=0;bridgeMode=nil
idle(12,false)
openInventoryForEquip();priorTakes=bridgeTakes;before=#log
step("ENTER");idle(65,true)
expect(bridgeTakes==priorTakes+1 and storedWeapons[W] and equipped==0 and since(before,"Equip not confirmed:") and not since(before,"Equipped "),"lost native acknowledgment times out with no second transfer")
closeInventoryAfterEquip()
-- Resume carried cases.
storedGUIDHash=nil;storedWeapons[W]=nil;owned[W]=true;equipped=0;refuseInventoryEquip=false
idle(45,false)
openInventoryForEquip();attempts=nativeEquip
step("ENTER");step(inventoryKey);noPage();idle(12,false)
expect(equipped==W and nativeEquip==attempts+1,"intentional inventory close does not cancel pending draw")
equipped=0;idle(12,false);openInventoryForEquip();attempts=nativeEquip
step("ENTER");step(inventoryKey);noPage()
step();step(inventoryKey);expect(has("LIVE INVENTORY"),"inventory can reopen mid-draw")
idle(12,true)
expect(equipped==W and nativeEquip==attempts+1,"reopening inventory never cancels or duplicates pending draw")
closeInventoryAfterEquip()
equipped=0;idle(12,false);openInventoryForEquip();attempts=nativeEquip;before=#log
step("ENTER");step("ESCAPE");idle(6,true)
expect(equipped==0 and nativeEquip==attempts and since(before,"Equip cancelled: by player"),"Escape cancels before submission and keeps screen")
step("ESCAPE");noPage()
-- Default combat access now holds inventory open on damage. Opt out to
-- exercise the original damage cancellation policy in the remaining cases.
step("F6");idle(3,false)
for i=1,7 do step("DOWN") end
step("ENTER");expect(stored.settings_v1.combatInventory==false,"combat inventory safety toggle persisted")
step("ESCAPE");noPage();step()
-- A new unsafe game state must still cancel a queued draw.
for _,reason in ipairs({"damage","vehicle","swimming","pause","character","phone","input protection"}) do
    equipped=0;idle(15,false);openInventoryForEquip();attempts=nativeEquip;before=#log
    step("ENTER")
    if reason=="damage" then hp-=1
    elseif reason=="vehicle" then inVehicle=true
    elseif reason=="swimming" then swimming=true
    elseif reason=="pause" then eventCallbacks["fieldkit.pause.open"]()
    elseif reason=="character" then charId=0xF9F016D4
    elseif reason=="phone" then phoneOpen=true
    elseif reason=="input protection" then
        local oldNative=native.call
        native.call=function(name,sig,...)
            if name=="PAD::DISABLE_CONTROL_ACTION" then error("mock input unavailable") end
            return oldNative(name,sig,...)
        end
        step();native.call=oldNative
    end
    if reason~="input protection" then step() end
    expect(nativeEquip==attempts and equipped==0 and not since(before,"Equipped "),"queued draw cancelled on "..reason)
    if reason=="damage" then hp+=1
    elseif reason=="vehicle" then inVehicle=false
    elseif reason=="swimming" then swimming=false
    elseif reason=="pause" then for i=1,3 do step() end;step("ESCAPE")
    elseif reason=="character" then charId=0x072B3FF4
    elseif reason=="phone" then phoneOpen=false end
    idle(25,false);noPage()
end
for _,line in ipairs(log) do
    expect(not line:find("Equip cancelled: FieldKit menu opened",1,true),"old menu-open cancellation must not occur")
    expect(not line:find("Runtime error;",1,true) and not line:find("HUD failed:",1,true),"no runtime or HUD failures")
end
print("PASS open-menu equip: carried and actual stock-trunk alias, repeated confirm suppression, input protection, bridge refusal/lost acknowledgment, intentional close/reopen, explicit cancellation and unsafe state cancellation")

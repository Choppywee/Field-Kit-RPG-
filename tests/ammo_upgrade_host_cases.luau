-- Exercise actual inventory and main-tab inputs, persistence, and shared Lab charges.
do
    local function ledger() return assert(B.decode(storyBlobs[string.format("fieldkit.pack.%08X",charId)])) end
    local function waitFrames(n) for i=1,n do step() end end
    local function searchItem(name)
        step("/")
        for i=1,#name do local ch=name:sub(i,i):upper();if ch==" " then step("SPACE") else step(ch:byte()) end end
        step("ENTER")
    end
    local function openFilter(n,query)
        step(inventoryKey);expect(has("LIVE INVENTORY"),"inventory open")
        if n==5 then step("TAB") elseif n==6 then step("Q");step("Q") else for i=1,n do step("E") end end
        if query then searchItem(query) end
    end
    local function exitInventory() step("ESCAPE");if has("VENDORS / SELECT A SPECIALIST") then step("ESCAPE") end;noPage();step() end
    owned[W]=true;storedWeapons[W]=nil;equipped=W;nativeAmmo=32
    step("F6");waitFrames(3);step("E");step("UP");step("ENTER");expect(stored.settings_v1.payBuckMe==true and stored.settings_v1.autoAmmo==true,"BUCK ME selected; auto ammo default on");step("UP");step("ENTER");expect(stored.settings_v1.autoAmmo==false,"manual mode retains reserve controls");step("ESCAPE");noPage();step()
    bank=1000000;wallet=1000000
    waitFrames(25)
    local originalBank,originalWallet=bank,wallet
    local originalReserve=ledger().ammo[999] or 0
    openFilter(5,"AMMO")
    expect(has("Pack reserve"),"shop ammo has reserve guidance")
    step("ENTER");step("ENTER")
    local bought=(ledger().ammo[999] or 0)-originalReserve
    expect(bought>0 and bank<originalBank and wallet==originalWallet,"shop ammo uses BUCK ME and saves exact reserve")
    exitInventory()
    extra.ammoByTypeUnavailable=true;extra.ammoWeaponUnavailable=true
    openFilter(4,"AMMO")
    local writes=ammoWrites
    local reserve=ledger().ammo[999]
    step("ENTER");expect(ammoWrites==writes and ledger().ammo[999]==reserve and has("Game ammunition capacity unavailable"),"both capacity natives refuse without debiting reserve")
    extra.ammoWeaponUnavailable=false
    step("ENTER")
    expect(ledger().pending and ammoWrites==writes+1,"withdrawal journals once")
    waitFrames(9)
    expect(not ledger().pending and nativeAmmo==47 and ledger().ammo[999]==reserve-15 and extra.ammoCapacityFallback>0,"weapon-specific fallback transfers purchased ammo")
    step("RMB");expect(has("Withdraw available rounds") and has("Drop all stored rounds"),"ammo context")
    step("DOWN");step("ENTER");waitFrames(9)
    expect(nativeAmmo==32+bought+originalReserve and not ledger().ammo[999],"withdraw available rounds transfers reserve")
    step("RMB");step("DOWN");step("DOWN");step("ENTER");waitFrames(9)
    expect(nativeAmmo==32+bought+originalReserve-15 and ledger().ammo[999]==15,"explicit live-round deposit via context")
    step("DELETE")
    expect(not ledger().ammo[999] and #ledger().ground>0,"Delete drops only stored ammo")
    local g=ledger().ground[#ledger().ground]
    expect(g.ammo==999 and g.count==15 and nativeAmmo==32+bought+originalReserve-15,"cash-purchased ammo cache preserves exact hash and count")
    exitInventory()
    openFilter(6,"AMMO")
    expect(has("Persistent virtual ground cache"),"Nearby displays ammo cache")
    step("ENTER");expect(ledger().ammo[999]==15,"recover same ammo without mutation to live count")
    exitInventory()
    openFilter(4,"AMMO")
    local beforeLive=nativeAmmo;local beforeReserve=ledger().ammo[999]
    extra.partialAmmo=true;step("ENTER");waitFrames(95);extra.partialAmmo=false
    expect(not ledger().pending and nativeAmmo>beforeLive and (ledger().ammo[999] or 0)+nativeAmmo==beforeReserve+beforeLive,"stable partial readback reconciles exact observed amount")
    exitInventory()
    -- ordinary supply discard also survives cache round trip
    openFilter(4,"BANDAGE")
    local beforeBandage=ledger().supplies.bandage or 0
    expect(beforeBandage>0,"starter bandage owned")
    step("DELETE");expect(ledger().supplies.bandage==beforeBandage-1,"pack supply drops")
    exitInventory()
    openFilter(6,"BANDAGE");step("ENTER")
    expect(ledger().supplies.bandage==beforeBandage,"supply recovery")
    exitInventory()
    -- Capacity rank paid in the selected account; save refusal refunds exactly.
    openFilter(5,"BACKPACK CAPACITY")
    local rank=ledger().packLevel;local price=2500*(rank+1)
    local funds=bank
    rejectBankPackSave=true;step("ENTER");step("ENTER")
    expect(bank==funds and ledger().packLevel==rank,"capacity save refusal refunds BUCK ME")
    rejectBankPackSave=false;step("ENTER");step("ENTER")
    expect(ledger().packLevel==rank+1 and bank==funds-price,"shop capacity purchase persists")
    exitInventory()
    -- Actual main pages. Character -> backwards Settings -> Clothing -> Weapon.
    step("C");step(nil,"LB");waitFrames(3);step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");tab("FIELDKIT / CLOTHING UPGRADES")
    local shoes
    for h,k in pairs(cat.clothing) do if k=="feet" then shoes=h;break end end
    expect(shoes~=nil,"footwear catalog")
    step("ESCAPE");noPage()
    wardrobe={shoes};worn={string.format("0x%08X%08X",0x44E21C90,shoes)};waitFrames(15)
    step("C");step(nil,"LB");waitFrames(3);step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");tab("FIELDKIT / CLOTHING UPGRADES")
    expect(has("CAPACITY RANK "..(rank+1)),"clothing page reflects purchased pack rank")
    local funds=bank;step("RIGHT")
    expect(ledger().upgrades[shoes] and ledger().upgrades[shoes].level==1 and bank==funds-B.price("feet",0,1),"clothing tab buys actual worn shoe kit")
    step("ENTER");expect(ledger().upgrades[shoes].flight,"same flight unlock in main tab")
    -- last row is backpack; up wraps directly from first footwear row.
    step("UP");local funds=bank;step("RIGHT")
    expect(ledger().packLevel==rank+2 and bank==funds-2500*(rank+2),"clothing tab pack upgrade shares rank and escalating price")
    step(nil,"LB");tab("FIELDKIT / WEAPON UPGRADES")
    local funds=bank;local r=B.rank(ledger(),W)[1]
    expect(has(cat.weapons[1].label),"main Workshop locks exact firearm")
    step("RIGHT");expect(B.rank(ledger(),W)[1]==r+1 and bank==funds-(250+250*(r+1)),"main Workshop buys native damage rank")
    step("DOWN");local lockedFunds=bank;step("RIGHT");expect(bank==lockedFunds and B.rank(ledger(),W)[2]==0,"unsupported fire rate cannot charge")
    step(nil,"RT");expect(has("AMMO & PERKS"),"trigger switches weapon subsection")
    local perk=ledger().weaponPrefs.explosive;step("ENTER")
    expect(ledger().weaponPrefs.explosive==perk,"neutral karma locks global power")
    for i=1,80 do local k,v=debug.getupvalue(tickfn,i);if k=="X" then v.progress:adjustKarma(300);break end end
    step("ENTER")
    expect(ledger().weaponPrefs.explosive~=perk,"main perk uses shared Lab prefs")
    step("ESCAPE");noPage();step()
    step("F8");expect(has("MODIFY OWNED CLOTHING") and has("LV 1"),"phone Lab reflects same garment")
    step("E");expect(has("WEAPON UPGRADES & PERKS"),"phone Lab perks page")
    local funds=bank;step("ENTER")
    expect(ledger().weaponPrefs.explosive==perk and bank==funds,"phone toggle shares paid unlock without duplicate charge")
    step("E");step("E");expect(has("WEAPON WORKSHOP"),"phone workshop reachable")
    expect(has("+"..(r+1)),"phone Workshop reflects same rank")
    step("ESCAPE");noPage()
    -- Confirm live ledger persists across reload, including capacity and paid unlocks.
    local saved=B.encode(ledger())
    unloadfn("removed");reload();waitFrames(45)
    expect(B.encode(ledger())==saved,"same-save reload preserves all upgrade and reserve records")
    for _,l in ipairs(log) do expect(not l:find("Runtime error;",1,true) and not l:find("HUD failed:",1,true) and not l:find("Main Lab error:",1,true) and not l:find("Inventory filter temporarily unavailable",1,true),"no errors: "..l) end
    print("PASS purchased ammo fallback, reserve-safe failure, deposit/withdraw, ammo and supply drop/recovery, BUCK ME capacity upgrades and refund, shared main/phone clothing and weapon unlocks, persistence")
end

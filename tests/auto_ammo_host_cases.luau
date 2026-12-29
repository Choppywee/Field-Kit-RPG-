-- Reproduce the user-reported Kozlov Hind purchase at zero live ammo.
do
    local function ledger() return assert(B.decode(storyBlobs[string.format("fieldkit.pack.%08X",charId)])) end
    local function frames(n) for i=1,n do step() end end
    local function search(name)
        step("/")
        for i=1,#name do local ch=name:sub(i,i):upper();if ch==" " then step("SPACE") else step(ch:byte()) end end
        step("ENTER")
    end
    local function openShop(name)
        step(inventoryKey);frames(20);expect(has("LIVE INVENTORY"),"auto ammo inventory open")
        step("TAB")
        search(name)
        expect(has("Pack reserve"),"shop explains automatic transfer for "..name.." | "..table.concat(drawn," / "):sub(-800))
    end
    local function closeInventory() frames(12);step("ESCAPE");if has("VENDORS / SELECT A SPECIALIST") then step("ESCAPE") end;noPage();step() end
    local K,H,storedGun,shared=0x01B42DD9,0x1CDD313E,nil,0x77080F3E
    for _,item in ipairs(cat.weapons) do
        if item.kind=="long" and item.label and item.label:match("^[%w ]+$") and item.hash~=K and item.hash~=H and item.hash~=W then storedGun=item;break end
    end
    expect(storedGun~=nil,"stored rifle fixture")
    -- Preserve progression/unlocks, isolate ammunition and ownership fixtures.
    local p=ledger();p.ammo={};p.pending=nil
    storyBlobs[string.format("fieldkit.pack.%08X",charId)]=B.encode(p)
    owned={[K]=true,[H]=true,[shared]=true};storedWeapons={[storedGun.hash]=true};storedGUIDHash=storedGun.hash;equipped=K
    extra.ammoFamilies={[K]=1001,[H]=1002,[storedGun.hash]=1003,[shared]=1001}
    extra.nativeAmmoTypes={[1001]=0,[1002]=0,[1003]=0}
    extra.ammoCaps={[1001]=40,[1002]=100,[1003]=100}
    extra.ammoRequests={};extra.ammoByTypeUnavailable=false;extra.ammoWeaponUnavailable=false
    unloadfn("removed");reload();frames(55)
    step("F6");frames(3);step("E");step("UP");step("UP");step("ENTER")
    expect(stored.settings_v1.autoAmmo==true,"new automatic ammo switch persists")
    step("ESCAPE");noPage();step()
    openShop("KOZLOV HIND AMMO")
    local money=bank;local writes=ammoWrites
    step("ENTER");step("ENTER");frames(12)
    expect(extra.nativeAmmoTypes[1001]==30 and not ledger().ammo[1001] and not ledger().pending and ammoWrites==writes+1 and bank<money,"zero OH Kozlov purchase grants 30 actual rounds exactly once")
    expect(extra.nativeAmmoTypes[1002]==0 and extra.nativeAmmoTypes[1003]==0,"unrelated ammo remains unchanged")
    expect(has("30 OH"),"equipment HUD displays confirmed on-hand ammo")
    step("ENTER");step("ENTER");frames(12)
    expect(extra.nativeAmmoTypes[1001]==40 and ledger().ammo[1001]==20 and ammoWrites==writes+2 and not ledger().pending,"capacity overflow remains exact in pack: live="..tostring(extra.nativeAmmoTypes[1001]).." pack="..tostring(ledger().ammo[1001]).." writes="..(ammoWrites-writes).." pending="..tostring(ledger().pending).." | "..table.concat(log," / ",math.max(1,#log-9)))
    loadingPreview("AUTO_AMMO")
    closeInventory()
    extra.vise100={["VISE::_WEAPON_INFO_GET_U32"]=true}
    extra.ammoFamilies[H]=0;extra.metadataAmmo={[H]=1002};frames(30)
    openShop("HILLINGER HEATHEN AMMO");step("ENTER");step("ENTER");frames(12)
    expect(extra.nativeAmmoTypes[1002]==30 and extra.nativeAmmoTypes[1001]==40 and ledger().ammo[1001]==20 and not ledger().ammo[1002],"other carried rifle loads its own ammo without drawing it")
    closeInventory()
    extra.ammoFamilies[H]=1002;extra.vise100=nil;extra.metadataAmmo=nil
    -- Previously purchased overflow is transferred when the next protected
    -- inventory visit finds available capacity.
    extra.nativeAmmoTypes[1001]=5;writes=ammoWrites
    step(inventoryKey);frames(18)
    expect(extra.nativeAmmoTypes[1001]==25 and not ledger().ammo[1001] and ammoWrites==writes+1,"old pack ammo auto-loads on next inventory visit")
    closeInventory()
    -- Locker stock only stays saved until the game actually carries it.
    openShop(storedGun.label.." AMMO");writes=ammoWrites;step("ENTER");step("ENTER");frames(12)
    expect(extra.nativeAmmoTypes[1003]==0 and ledger().ammo[1003]==30 and ammoWrites==writes,"locker-only weapon cannot receive native ammo")
    closeInventory()
    owned[storedGun.hash]=true;storedWeapons[storedGun.hash]=nil;drawnAlias=0x92D62A42;equipped=drawnAlias;extra.guidAmmoType=1003;extra.ammoFamilies[storedGun.hash]=1999;frames(30)
    step(inventoryKey);frames(18)
    expect(extra.nativeAmmoTypes[1003]==30 and not ledger().ammo[1003] and ammoWrites==writes+1,"stock locker reserve loads once now carried")
    closeInventory()
    drawnAlias=nil;storedGUIDHash=nil;extra.guidAmmoType=nil
    -- Both reserve-capacity queries unavailable: use a real magazine
    -- capacity as a conservative target, not an invented reserve limit.
    equipped=K;extra.nativeAmmoTypes[1001]=0;extra.ammoByTypeUnavailable=true;extra.ammoWeaponUnavailable=true;extra.clipCaps={[K]=12}
    frames(30);openShop("KOZLOV HIND AMMO")
    writes=ammoWrites;step("ENTER");step("ENTER");frames(12)
    expect(extra.nativeAmmoTypes[1001]==12 and ledger().ammo[1001]==18 and ammoWrites==writes+1,"verified magazine fallback loads empty gun; overflow stays in pack")
    closeInventory()
    extra.clipCaps=nil;extra.nativeAmmoTypes[1001]=0
    step(inventoryKey);frames(18);writes=ammoWrites
    expect(extra.nativeAmmoTypes[1001]==0 and ledger().ammo[1001]==18,"no verified capacity leaves paid reserve untouched")
    frames(40);expect(ammoWrites==writes,"no continuous retries after refusal")
    closeInventory()
    extra.ammoByTypeUnavailable=false;extra.ammoWeaponUnavailable=false
    step(inventoryKey);frames(15);expect(extra.nativeAmmoTypes[1001]==18 and not ledger().ammo[1001],"old reserve restores after capacity available")
    -- Manual deposit stays put during this inventory visit.
    for i=1,4 do step("E") end
    search("KOZLOV HIND AMMO")
    step("RMB");step("DOWN");step("DOWN");step("ENTER");frames(25)
    expect(extra.nativeAmmoTypes[1001]==3 and ledger().ammo[1001]==15,"explicit deposit does not auto-withdraw immediately")
    step("DELETE");expect(not ledger().ammo[1001],"drop remains available in auto mode")
    closeInventory()
    -- Large legacy reserves first prove a small transfer before moving
    -- the rest; no repeated blind write. An already confirmed native
    -- amount is never counted in the pack a second time.
    p=ledger();p.ammo[1001]=100
    storyBlobs[string.format("fieldkit.pack.%08X",charId)]=B.encode(p)
    extra.nativeAmmoTypes[1001]=0;extra.ammoCaps[1001]=100
    unloadfn("removed");reload();frames(55);writes=ammoWrites
    step(inventoryKey);frames(35)
    expect(extra.nativeAmmoTypes[1001]==100 and not ledger().ammo[1001] and ammoWrites==writes+2,"large existing reserve probes 30 then fills remaining verified capacity")
    local reqs=extra.ammoRequests;expect(reqs[#reqs-1].target==30 and reqs[#reqs].target==100,"verified probe precedes bulk transfer")
    closeInventory()
    for _,l in ipairs(log) do expect(not l:find("Runtime error;",1,true) and not l:find("HUD failed:",1,true),"no runtime errors: "..l) end
    print("PASS auto ammo: Kozlov OH purchase, shared native inventory readback, separate rifle family, full cap overflow, existing reserve, locker wait, magazine fallback, missing capacity, no replay, manual deposit/drop")
end

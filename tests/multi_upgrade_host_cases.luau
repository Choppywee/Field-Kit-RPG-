-- Actual tick/render + keyboard and controller regression for multiple owned targets.
do
    local function ledger() return assert(B.decode(storyBlobs[string.format("fieldkit.pack.%08X",charId)])) end
    local function waitFrames(n) for i=1,n do step() end end
    local function stateX()
        for i=1,80 do local name,value=debug.getupvalue(tickfn,i);if name=="X" then return value end;if not name then break end end
        error("main state not found")
    end
    local x=stateX()
    local function choose(picker,hash,padControl,isKit)
        expect(picker and picker.selecting,"selector is focused")
        local n=#picker.rows
        local index
        for i,w in ipairs(picker.rows) do if (isKit and w.kit or w.hash)==hash then index=i;break end end
        expect(index~=nil,"requested owned item is in selector: "..tostring(hash))
        for j=1,n do
            if picker.cursorHash==hash then break end
            if padControl then step(nil,"DPAD_DOWN") else step("DOWN") end
        end
        expect(picker.cursorHash==hash,"cursor reached target")
        if padControl then step(nil,"A") else step("ENTER") end
    end
    -- Multiple owned guns with a verified locker-only rifle and irrelevant utility.
    local pistol=cat.weapons[2]
    local carry,locker
    for _,e in ipairs(cat.weapons) do
        if e.category=="rifles" then if not carry then carry=e elseif not locker then locker=e;break end end
    end
    expect(carry and locker,"rifle catalog")
    for i=1,12 do owned[cat.weapons[i].hash]=true end
    owned[carry.hash]=true;owned[locker.hash]=nil;storedWeapons[locker.hash]=true;storedGUIDHash=locker.hash
    owned[utilityHash]=true;equipped=W;bank=1000000
    waitFrames(55)
    step("C");step(nil,"LB");waitFrames(3);step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");tab("FIELDKIT / WEAPON UPGRADES")
    expect(x.upgradeWeapon.hash==W and #x.upgradePicker.rows>=14 and has("OWNED FIREARMS"),"all owned guns, initially target actual firearm")
    for _,it in ipairs(x.upgradePicker.rows) do expect(it.hash~=utilityHash and (it.kind=="side" or it.kind=="long"),"no utility or non-gun rows") end
    local money=bank;local equipCount=nativeEquip;local original=B.rank(ledger(),W)[1]
    step("RMB");choose(x.upgradePicker,pistol.hash,false,false)
    expect(bank==money and nativeEquip==equipCount and equipped==W and x.upgradeWeapon.hash==pistol.hash,"browse and choose do not spend or equip")
    step("RIGHT");expect(B.rank(ledger(),pistol.hash)[1]==1 and B.rank(ledger(),W)[1]==original and bank==money-500,"different sidearm has separate paid rank")
    step(nil,"Y");choose(x.upgradePicker,locker.hash,true,false)
    expect(x.upgradeWeapon.hash==locker.hash and nativeEquip==equipCount and storedWeapons[locker.hash] and has("LOCKER"),"select locker rifle without materializing it")
    local funds=bank;step(nil,"DPAD_RIGHT");step(nil,"DPAD_RIGHT")
    expect(B.rank(ledger(),locker.hash)[1]==2 and B.rank(ledger(),pistol.hash)[1]==1 and bank==funds-1250,"two ranks apply to exact locker firearm")
    step("RMB")
    expect(x.upgradePicker.selecting,"selection mode visible")
    local last=x.upgradePicker.rows[#x.upgradePicker.rows].hash
    local n=#x.upgradePicker.rows
    for i=1,n do if x.upgradePicker.cursorHash==last then break end;step("DOWN") end
    expect(x.upgradePicker.index==n and has(x.upgradePicker.rows[n].label:sub(1,15)),"scroll into later rows")
    previewCompanion("WEAPON")
    step("RMB");expect(x.upgradeWeapon.hash==locker.hash,"cancel browse preserves previous target")
    step("RMB");choose(x.upgradePicker,carry.hash,false,false)
    owned[carry.hash]=nil;local funds=bank;step("RIGHT")
    expect(bank==funds and B.rank(ledger(),carry.hash)[1]==0,"removed weapon cannot charge or fall back to previous target")
    owned[carry.hash]=true;waitFrames(35)
    step("RMB");choose(x.upgradePicker,carry.hash,false,false)
    step("RIGHT");expect(B.rank(ledger(),carry.hash)[1]==1,"carried rifle separately upgradeable")
    step("DOWN");step("DOWN");step("RIGHT");expect(B.rank(ledger(),carry.hash)[3]==1,"accuracy upgrades correct rifle")
    step("ESCAPE");noPage()
    -- Application follows actual equipped firearm rather than chosen UI target.
    equipped=carry.hash;waitFrames(12)
    expect((damageMods[carry.hash] or 1)>1 and shotSpread<1,"carried rifle receives its damage and accuracy ranks")
    equipped=W;waitFrames(12)
    expect(damageMods[carry.hash]==1,"switching restores previous weapon modifier")
    step("F8");for i=1,3 do step("E") end
    expect(has("WEAPON WORKSHOP"),"standalone phone Lab")
    step(nil,"Y");choose(x.labPicker,locker.hash,true,false)
    expect(x.labWeapon.hash==locker.hash,"phone picker targets same locker gun")
    local funds=bank;step("LEFT");step("RIGHT")
    expect(B.rank(ledger(),locker.hash)[1]==2 and bank==funds,"phone reuses paid ranks for exact weapon")
    step("ESCAPE");noPage();step()
    -- Stock locker items can expose a different wielded type hash. Verify
    -- current GUID + item record; read rank from locker identity and write
    -- modifier to the actual runtime weapon rather than the inventory hash.
    local alias=0x92D62A42
    drawnAlias=alias;owned[locker.hash]=true;storedWeapons[locker.hash]=nil
    equipped=alias;waitFrames(16)
    expect(x.workshopLiveItem and x.workshopLiveItem.hash==locker.hash and x.workshopLiveWeapon.hash==alias,"verified current GUID resolves exact original locker item")
    expect((damageMods[alias] or 1)>1 and not ledger().weaponRanks[alias],"actual live alias gets the owned item's paid rank without extra ledger")
    step("C");step(nil,"LB");waitFrames(3);step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");tab("FIELDKIT / WEAPON UPGRADES")
    expect(x.upgradeWeapon.hash==locker.hash,"opening Workshop with native alias defaults to canonical owned firearm")
    step("ESCAPE");noPage()
    equipped=W;drawnAlias=nil;storedGUIDHash=nil;waitFrames(15)
    expect(damageMods[alias]==1 and not x.workshopLiveItem,"switching away clears alias identity and native modifier")

    -- Category-specific wardrobe list. Several unworn garments and two
    -- variants mapped by ITEMDATABASE to a single base kit.
    local feet,legs,top={},{},{}
    local paid=ledger().paidKits
    for h,k in pairs(cat.clothing) do
        if k=="feet" and #feet<10 and not paid[h] then feet[#feet+1]=h
        elseif k=="legs" and #legs<2 then legs[#legs+1]=h
        elseif k=="top" and #top<2 then top[#top+1]=h end
        if #feet==10 and #legs==2 and #top==2 then break end
    end
    expect(#feet==10 and #legs==2 and #top==2,"wardrobe fixture")
    extra.garmentKits={[feet[10]]=feet[9]}
    wardrobe={};for _,list in ipairs({feet,legs,top}) do for _,h in ipairs(list) do wardrobe[#wardrobe+1]=h end end
    worn={string.format("0x%08X%08X",0x44E21C90,feet[1])}
    waitFrames(55)
    step("C");step(nil,"LB");waitFrames(3);step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");tab("FIELDKIT / CLOTHING UPGRADES")
    expect(#x.upgradeClothingPicker.rows==9 and has("OWNED SHOES"),"one selectable entry per owned base kit, not per color")
    local beforePack=ledger().packLevel;local money=bank;local outfits=applyCount
    step(nil,"Y");choose(x.upgradeClothingPicker,feet[2],true,true)
    expect(x.upgradeClothingTargets.feet.kit==feet[2] and bank==money and applyCount==outfits and #worn==1,"clothing selection does not charge or change outfit")
    step("RIGHT");expect(ledger().upgrades[feet[2]].level==1 and not ledger().upgrades[feet[1]] and bank==money-B.price("feet",0,1),"unworn shoe kit gets its own rank")
    step("ENTER");expect(ledger().upgrades[feet[2]].flight and applyCount==outfits,"selected unworn shoes get independent flight unlock")
    step("RMB")
    for i=1,9 do if x.upgradeClothingPicker.index==9 then break end;step("DOWN") end
    previewCompanion("CLOTHING")
    step("RMB")
    step("DOWN");expect(x.upgradeClothingPicker.kind=="legs" and #x.upgradeClothingPicker.rows==2,"pants have own wardrobe selector")
    step("ENTER");choose(x.upgradeClothingPicker,legs[1],false,true)
    step("RIGHT");expect(ledger().upgrades[legs[1]].level==1 and not ledger().upgrades[legs[2]],"unworn pants independently upgradeable")
    step("DOWN");step("RMB");choose(x.upgradeClothingPicker,top[1],false,true)
    for i,h in ipairs(wardrobe) do if h==top[1] then table.remove(wardrobe,i);break end end
    local funds=bank;step("RIGHT");expect(bank==funds and not ledger().upgrades[top[1]],"stale wardrobe item refused without cash or fallback")
    step("DOWN");step("DOWN");step("DOWN");step("DOWN");step("DOWN")
    expect(x.upgradeClothingPicker==nil and has("BACKPACK") and has("CAPACITY RANK"),"backpack remains fixed and outside garment selector")
    step("RMB");expect(x.upgradeClothingPicker==nil and ledger().packLevel==beforePack,"backpack context not a clothing picker")
    step("ESCAPE");noPage();step()
    step("F8");expect(has("MODIFY OWNED CLOTHING"),"phone clothing Lab")
    step(nil,"Y");choose(x.labClothingPicker,feet[2],true,true)
    expect(x.labClothingTargets.feet.kit==feet[2] and has("FLIGHT ON"),"phone shows same upgraded unworn shoe")
    local funds=bank;step("LEFT");step("RIGHT");expect(bank==funds and ledger().upgrades[feet[2]].level==1,"phone and main share paid clothing tiers")
    step("ESCAPE");noPage();step()
    local saved=B.encode(ledger())
    unloadfn("removed");reload();waitFrames(45)
    expect(B.encode(ledger())==saved and B.rank(ledger(),locker.hash)[1]==2 and ledger().upgrades[feet[2]].flight,"both sets of per-item upgrades survive reload")
    for _,l in ipairs(log) do expect(not l:find("Runtime error;",1,true) and not l:find("HUD failed:",1,true) and not l:find("Main Lab error:",1,true),"no unexpected error: "..l) end
    print("PASS multi-weapon and wardrobe selection: owned carried/locker guns, scroll/controller, exact ranks and effects, stale ownership refusal, unworn base-kit selection, variant deduplication, fixed backpack, shared Lab purchases and reload")
end

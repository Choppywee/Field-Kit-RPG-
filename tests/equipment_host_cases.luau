do
    local T=mod("fieldkit_equipment_talents")
    local S=mod("fieldkit_upgrade_sheet")
    local function frames(n)for i=1,n do step() end end
    local function ledger()return assert(B.decode(storyBlobs[string.format("fieldkit.pack.%08X",charId)])) end
    local function stateX()for i=1,80 do local name,value=debug.getupvalue(tickfn,i);if name=="X" then return value end;if not name then break end end end
    local function navigate(tabName,n)
        step("C");for i=1,n+7 do frames(2);step(nil,"LB") end
        expect(has(tabName),"open equipment page "..tabName)
    end
    expect( #T.weapon==300 and #T.armor==270,"300 weapon talents, 270 clothing talents")
    local seen={}
    for _,list in ipairs({T.weapon,T.armor}) do for _,v in ipairs(list) do expect(not seen[v.name] and v.value>0 and T.conditions[v.when]~=nil,"distinct actionable talent");seen[v.name]=true end end
    expect(T.stacks(9,1,50)==0 and T.stacks(10,1,50)==1 and T.stacks(500,50,50)==1 and T.stacks(510,1,50)==2,"talents unlock every ten and repeat as stacks")
    expect(T.stacks(10000,1,50)==20 and T.stacks(10000,1,20)==50,"1000 milestone stack cycle")
    for _,kind in ipairs({"weapon","armor"}) do
        local list=T[kind];local base=#list-250;local signatures={}
        for i=1,base do expect(T.stacks(10000,i,#list)==T.stacks(10000,i,base),"legacy stack preserved") end
        for j=1,250 do
            local v=list[base+j];local key=v.when..v.stat..v.stat2
            expect(not signatures[key] and v.value2>0,"distinct effect combination");signatures[key]=true
            expect(T.stacks(j*10-1,base+j,#list)==0 and T.stacks(j*10,base+j,#list)==1 and T.stacks(10000,base+j,#list)==4,"bonus milestones")
            local flags={};for k in v.when:gmatch("[^_]+") do flags[k]=true end
            expect(T.active(v,flags) and (v.when=="always" or not T.active(v,{})),"trigger")
            local a=T.modifiers(kind,j*10,flags)
            expect(a[v.stat]>0 and a[v.stat2]>0,"both bonuses applied")
        end
    end
    local eq=T.modifiers("weapon",10000,{healthy=true,outbreak=true,night=true,highAmmo=true,wanted=true})
    expect(eq.damage>1 and eq.accuracy>.5 and eq.xp>1,"game-changing bounded endgame weapon effects")
    local p=B.new();local armor
    for h,k in pairs(cat.clothing) do if k=="armor" then armor=h;break end end
    expect(armor~=nil,"owned armor fixture")
    p=assert(B.setUpgrade(p,armor,"armor",10000,false));expect(B.decode(B.encode(p)).upgrades[armor].level==10000,"max armor rank persisted")
    expect(not B.setUpgrade(p,armor,"armor",10001,false) and not B.setUpgrade(p,armor,"top",4,false),"armor cap only")
    expect(B.armorRarity(49)=="STOCK" and B.armorRarity(50)=="ENHANCED" and B.armorRarity(100)=="SPECIAL" and B.armorRarity(150)=="ELITE" and B.armorRarity(200)=="ASCENDANT" and B.armorRarity(250)=="LEGENDARY +1" and B.armorRarity(10000)=="LEGENDARY +196","every fifty ranks rarity milestone")
    expect(B.price("armor",9999,10000)>5000000 and B.price("armor",50,25)==0,"escalating cost and no charge on downgrade")
    local a=Powers.armorBonus(10000);expect(a.maxHealth==1 and a.resist==.5 and a.xp==2,"base armor cap stats")
    Progress.configure(1000,1);local _,base=Progress.award(Progress.new(),1,100,nil,{});local _,boost=Progress.award(Progress.new(),1,100,nil,{armorXP=2,equipmentXP=2})
    expect(boost==base*5,"real XP grant multiplier")
    local gun=cat.weapons[1];local pack=B.new()
    local next,price=B.setWeaponLevel(pack,gun.hash,50)
    expect(price==B.price("armor",0,50) and B.weaponLevel(next,gun.hash).level==50 and B.weaponLevel(next,cat.weapons[2].hash).level==0,"weapon levels independent")
    next=assert(B.decode(B.encode(next)));expect(B.rarity(next,gun.hash)=="ENHANCED","weapon rank rarity and persistence")
    local sheet=S.weapon(B,T,next,gun,"weaponlevel")
    expect(sheet.stats[1].future>sheet.stats[1].now and sheet.stats[2].future>sheet.stats[2].now and sheet.stats[3].text:find("LOCKED"),"honest next level delta and raw stat lock")
    local cs=S.clothing(B,Powers,T,p,{kind="armor",item={type="clothing",kind="armor",kit=armor,hash=armor,label="Armor"},level=9999})
    expect(cs.stats[1].future>=cs.stats[1].now and cs.stats[4].future==2000,"armor comparison sheet previews final milestone")
    -- Actual UI purchase, page, Codex and native readbacks.
    unloadfn("removed")
    local saved=ledger();saved.upgrades={};saved.paidKits={};saved.weaponLevels={};saved.weaponRanks={};saved.weaponLoot={};saved.weaponPrefs.damage=0;saved.weaponPrefs.explosive=false;saved.weaponPrefs.fire=false;saved.weaponPrefs.lightning=false;saved.weaponPrefs.rocket=0
    storyBlobs[string.format("fieldkit.pack.%08X",charId)]=B.encode(saved)
    bank=2000000000;stored.settings_v1.payBuckMe=true;stored.settings_v1.powers=true;stored.settings_v1.armor=true;stored.settings_v1.workshop=true;stored.settings_v1.combat=true;stored.settings_v1.xp=false
    owned={[gun.hash]=true};storedWeapons={};equipped=gun.hash;wardrobe={armor};worn={};extra.garmentKits={};xpActive=false;extra.lootEnemy=false
    reload();frames(50)
    navigate("FIELDKIT / CLOTHING UPGRADES",2)
    for _=1,5 do step("DOWN") end
    local x=stateX();expect(x.upgradeRows[x.upgradeIndex].kind=="armor","dedicated armor row")
    step("RMB");step("ENTER");expect(x.upgradeClothingTargets.armor and x.upgradeClothingTargets.armor.kit==armor,"armor target selected")
    local money=bank;step("PAGEUP");expect(ledger().upgrades[armor].level==50 and money-bank==B.price("armor",0,50),"exact 50-rank armor debit")
    expect(has("STAT SHEET") and has("Maximum health bonus") and has("Armor mitigation") and has("XP bonus"),"armor live projection rendered")
    previewCompanion("ARMOR_SHEET")
    step("DELETE");expect(has("CLOTHING TALENTS CODEX") and has("Vital Plate") and has("STACK 1"),"armor codex lists unlocked stacks")
    previewCompanion("CLOTHING_CODEX")
    step("DELETE");money=bank;step("PAGEDOWN");step("PAGEUP");expect(bank==money and ledger().upgrades[armor].level==50,"paid armor rank restoration free")
    step("ESCAPE");frames(3)
    local hpBase=maxHpLive;worn={string.format("0x%08X%08X",0x44E21C90,armor)};frames(25)
    expect(maxHpLive>hpBase and incoming<1,"actual worn armor changes native max HP and incoming damage")
    worn={};frames(25);expect(maxHpLive==hpBase and math.abs(incoming-1)<.001,"unworn armor effects restore baseline")
    navigate("FIELDKIT / WEAPON UPGRADES",3)
    x=stateX();step("UP");expect(x.upgradeRows[x.upgradeIndex].kind=="weaponlevel","weapon level row")
    money=bank;step("PAGEUP");expect(B.weaponLevel(ledger(),gun.hash).level==50 and money-bank==B.price("armor",0,50),"exact weapon level purchase")
    expect(has("STAT SHEET") and has("Damage multiplier") and has("Fire rate") and has("Ballistic range"),"weapon detailed sheet rendered")
    previewCompanion("WEAPON_SHEET")
    step(nil,"X");expect(has("WEAPON TALENTS CODEX") and has("Sharpened Edge"),"controller opens weapon codex")
    previewCompanion("WEAPON_CODEX")
    step("RIGHT");expect(has("Range Sight Picture"),"bonus jump");step("LEFT");expect(has("Sharpened Edge"),"original jump")
    step("PAGEDOWN");expect(has("Last Resort"),"scroll all talent definitions")
    step(nil,"X");step("ESCAPE");frames(30)
    expect((damageMods[gun.hash] or 0)>1 and shotSpread<1,"real held weapon damage and accuracy modifiers")
    print("PASS equipment: armor/weapon level 10000, 50-rank rarity, 270/300 talents, 2000 milestone stacks, exact debit, free restoration, isolated ledgers, native HP/resistance/damage/accuracy, XP scaling, comparison sheets and both Codex views")
end

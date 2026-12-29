do
    local function frames(n)for i=1,n do step() end end
    local function ledger()return assert(B.decode(storyBlobs[string.format("fieldkit.pack.%08X",charId)])) end
    local function stateX()for i=1,80 do local name,value=debug.getupvalue(tickfn,i);if name=="X" then return value end;if not name then break end end end
    local gun=cat.weapons[1];local h=gun.hash
    local p=B.new();expect(p.blessings==0 and B.decode(B.encode(p)).blessings==0,"old balances")
    local fakeId=0x11119871
    local function add(p,id,level)
        p.weaponLoot[id]={state="s",base=h,x=1,y=1,z=1}
        p.weaponRanks[id]={2,0,3,0,2,0,3,0};p.weaponLevels[id]={level=level,paid=level}
    end
    add(p,fakeId,250);p.blessings=40
    p=assert(B.decode(B.encode(p)))
    expect(not B.ascend(p,h),"insufficient")
    local q=B.exchangeGun(p,fakeId,"Demonic");expect(q.blessings==50 and not q.weaponLoot[fakeId] and not B.exchangeGun(q,fakeId,"Demonic"),"one sacrifice")
    p.weaponLoot[fakeId].state="o";expect(not B.exchangeGun(p,fakeId,"Demonic"),"native gun protected")
    add(q,fakeId,200);local n=B.ascend(q,fakeId,"Demonic")
    expect(n.blessings==0 and n.weaponLevels[fakeId].level==200 and n.weaponRanks[fakeId][1]==2 and B.exchange(n,fakeId)==25,"permanent demonic")
    n=assert(B.decode(B.encode(n)));n.blessings=100
    expect(not B.ascend(n,fakeId,"Demonic") and B.rarity(n,fakeId)=="DEMONIC" and B.setWeaponLevel(n,fakeId,1).demonic[fakeId],"repeat and upgrade")
    local L=mod("fieldkit_weapon_loot");local OB=mod("fieldkit_outbreak")
    local deaths,bonus,cards,artifacts=0,0,0,0
    local o=OB.new({native={handle_valid=function()return true end}},function(name)
        if name=="ENTITY::IS_ENTITY_DEAD" then return true,true end
        if name=="ENTITY::GET_ENTITY_COORDS" and deaths%2==0 then return true,0,0,0 end
        return false
    end,function() end,{new=function()return {} end})
    o.loot=50;o.onEnemyDeath=function(id,pos)expect(pos.x==2,"fallback location");deaths=deaths+1 end
    o.onLoot=function()bonus=bonus+1 end
    o.onArtifactDeath=function(pos,kind)expect(pos.x==2,"artifact fallback location");artifacts=artifacts+1 end
    o.onCardDeath=function(h,pos,kind)expect(pos.x==2,"card fallback location");cards=cards+1 end
    for i=1,20 do local rec={h=string.rep(string.char(i),16),role="zombie",roll=i*5,pos={x=2,y=1,z=0}};o:checkLoot(rec,{});o:checkLoot(rec,{}) end
    expect(deaths==20 and bonus==10 and cards==20 and artifacts==20,"simultaneous deaths and original probability")
    n.weaponLoot[fakeId].state="g"
    n=assert(B.dropAmmo(n,999,14,8,0,0,true))
    local function project(_,sig,x,y,z,a,b)buffer.writef32(a,0,.5);buffer.writef32(b,0,.5);return true,true end
    local refused=true;local native=false;local trace={}
    local testLoot=L.new({},B,{get=function()return n end,owned=function()return native end,notice=function()end,commit=function(v)if refused then return false end;n=v;return true end,debug=function()return true end,log=function(msg)table.insert(trace,msg) end})
    testLoot:stash(fakeId,1,1,1);expect(n.weaponLoot[fakeId].state=="g","failed stash retains drop")
    refused=false;native=true;testLoot:stash(fakeId,1,1,1);expect(n.weaponLoot[fakeId].state=="g","owned weapon protected")
    native=false;testLoot:stash(fakeId,40,40,40);expect(n.weaponLoot[fakeId].state=="g","range protection")
    for i=1,100 do testLoot:trace("limited") end;expect(#trace==16,"log bound")
    local function marks()return L.markers(B,n,0,0,0,project,function()return gun end) end
    local m=marks();expect(#m==2 and m[1].tier=="DEMONIC" and m[1].near and m[2].count==14 and not m[2].level,"marker categories")
    testLoot:stash(fakeId,1,1,1);expect(n.weaponLoot[fakeId].state=="s" and #marks()==1,"trade pickup clears one marker")
    n.weaponLoot[fakeId]=nil;n.ground={};expect(#marks()==0,"collection removes markers")
    unloadfn("removed")
    local save=B.new();save.blessings=40;add(save,fakeId,250);add(save,fakeId+1,100)
    storyBlobs[string.format("fieldkit.pack.%08X",charId)]=B.encode(save)
    local h2,h3=cat.weapons[2].hash,cat.weapons[3].hash
    owned={[h]=true,[h2]=true,[h3]=true};storedWeapons={};equipped=h
    extra.ammoFamilies={[h]=445,[h2]=445,[h3]=446};extra.ammoCaps={[445]=100,[446]=80}
    extra.nativeAmmoTypes={[445]=10,[446]=15};extra.partialAmmo=false;extra.guidAmmoType=nil
    bank=100000;wallet=1000;stored.settings_v1.payBuckMe=true
    reload();frames(55);local baseDamage=damageMods[h] or 1
    step(inventoryKey);step("TAB");tab("FIELDKIT / SHOP")
    local x=stateX();x.progress:adjustKarma(300-(x.progress.data.karma or 0));step("Q");expect(x.store.section==4 and has("LEGENDARY"),"sacrifice preview")
    step("ENTER");expect(ledger().blessings==40,"confirmation")
    step("ENTER");expect(ledger().blessings==50 and not ledger().weaponLoot[fakeId],"actual sacrifice")
    step("Q");step("Q");local funds=wallet;step("ENTER");step("ENTER");expect(wallet==funds+750 and not ledger().weaponLoot[fakeId+1],"cash sale")
    step("E");expect(x.store.section==3 and #x.store.rows==2,"distinct shared pools")
    local id=x.store.rows[1].hash;local before=extra.nativeAmmoTypes[id];local cost=x.store.quote.total;funds=bank
    step("ENTER");step("ENTER");frames(14)
    expect(extra.nativeAmmoTypes[id]==before+30 and bank==funds-cost and not x.store.job,"confirmed debit")
    step("RIGHT");step("RIGHT");step("RMB");expect(x.store.mode==4 and x.store.custom==2,"custom quantity")
    step("ENTER");step("ENTER");frames(14);expect(extra.nativeAmmoTypes[id]==before+32,"custom delivery")
    step("RIGHT");expect(x.store.mode==5 and #x.store.quote.lines==1,"weapon refill")
    step("RIGHT");expect(x.store.mode==6 and #x.store.quote.lines==1,"type refill")
    step("RIGHT")
    expect(x.store.mode==7 and #x.store.quote.lines==2,"refill all itemized")
    funds=bank;cost=x.store.quote.total;local writes=ammoWrites
    bank=0;step("ENTER");expect(not x.store.preview and ammoWrites==writes,"insufficient funds");bank=funds
    step("ENTER");previewCompanion("STORE");step("ENTER");frames(30)
    expect(bank==funds-cost and ammoWrites==writes+2 and extra.nativeAmmoTypes[445]==100 and extra.nativeAmmoTypes[446]==80,"two verified writes and one debit")
    extra.nativeAmmoTypes[id]=0;extra.ignoreStoreWrite=true;frames(40);funds=bank
    step("ENTER");step("ENTER");frames(240);extra.ignoreStoreWrite=false
    expect(bank==funds and extra.nativeAmmoTypes[id]==0 and not x.store.job,"refusal does not charge")
    step("ESCAPE");if has("VENDORS / SELECT A SPECIALIST") then step("ESCAPE") end;frames(3);step("C");step(nil,"LB");frames(4);step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB")
    step(nil,"LB");step("UP");step("UP");expect(has("Demonic ascension") and x.upgradeWeapon.hash==h,"ascension target")
    step("RIGHT");expect(ledger().blessings==50,"ascension confirmation");previewCompanion("ASCEND")
    step("RIGHT");expect(ledger().blessings==0 and ledger().demonic[h],"exact 50 debit")
    step("ESCAPE");frames(30);expect(math.abs((damageMods[h] or 1)-baseDamage*B.factor(ledger(),h)*1.15)<.001,"actual modifier matches "..tostring(damageMods[h]).." base "..baseDamage.." pet "..tostring(x.pets.damage))
    print("PASS store: death fallback, probability, markers, trade, sale, shared pools, direct delivery, custom, refusal, refill all, ascension and persistence")
    unloadfn("removed")
    local key=string.format("fieldkit.pack.%08X",charId)
    local full=B.new()
    for i=1,200 do
        full.weaponRanks[i]={1,1,1,1,1,1,1,1}
        if #B.encode(full)>4095 then full.weaponRanks[i]=nil;break end
    end
    local raw=B.encode(full)
    expect(#raw>4065 and B.decode(raw),"near full baseline")
    storyBlobs[key]=raw
    reload();frames(55)
    local function read(s)return storyBlobs[key..s] end
    local function write(s,v)assert(#v<=4096);storyBlobs[key..s]=v;return true end
    local function recover()return assert(B.decode((B.restore(read(""),read)))) end
    stateX().enemyLootDeath(string.rep("k",16),{x=1723.95,y=1480.79,z=5.09},{zombie=true})
    expect(read(""):match("^FKP1") and #recover().ground>=1,"real pack overflow loot")
    unloadfn("removed");reload();frames(55)
    stateX().enemyLootDeath(string.rep("l",16),{x=1734.22,y=1516.97,z=5.03},{zombie=true})
    expect(#recover().ground>=2 and recover().weaponRanks[1][1]==1,"reload and second drop")
    local before,active=B.restore(read(""),read)
    local big=string.rep("x",B.maxBytes)
    expect(not B.publish(big,active,function(s,v)if s=="" then return false end;return write(s,v) end) and B.restore(read(""),read)==before,"root refusal")
    expect(not B.publish(big,active,function(s,v)if s:sub(-1)=="2" then return false end;return write(s,v) end) and B.restore(read(""),read)==before,"page refusal")
    expect(B.publish(big,active,write) and B.restore(read(""),read)==big,"max")
    expect(not B.restore(read(""),function()return nil end),"missing pages")
    print("PASS paged pack: full legacy migration, actual loot callback, reload, interrupted writes and missing pages")
    unloadfn("removed")
    local angel=B.new();angel.grace=40;angel.blessings=51;add(angel,fakeId,250)
    storyBlobs[key]=B.encode(angel)
    extra.profileCondition=0;extra.profileLevel=2
    reload();frames(55)
    local progress=stateX().progress;progress:adjustKarma(-(progress.data.karma or 0))
    step(inventoryKey);step("TAB");step("Q");step("ENTER");step("ENTER")
    expect(ledger().weaponLoot[fakeId] and ledger().grace==40,"locked extraction")
    progress:adjustKarma(-300);step("ENTER");progress:adjustKarma(600);step("ENTER")
    expect(ledger().weaponLoot[fakeId] and ledger().grace==40,"changed profile cannot confirm")
    progress:adjustKarma(-600);step("ENTER");step("ENTER")
    expect(ledger().grace==50 and ledger().blessings==51 and not ledger().weaponLoot[fakeId],"good karma extraction")
    step("ESCAPE");if has("VENDORS / SELECT A SPECIALIST") then step("ESCAPE") end;frames(3);step("C");step(nil,"LB");frames(4);step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB");step(nil,"LB")
    step(nil,"LB");step("UP");step("UP");tab("Angelic ascension")
    step("RIGHT");step("RIGHT")
    local a=ledger()
    expect(a.grace==0 and a.blessings==51 and a.angelic[h] and not B.ascend(a,h,"Demonic") and B.factor(a,h)==1.15,"angelic persistence and exclusive path")
    focusActive=true;focusUnlocked=true;focusMeter=12
    step("ESCAPE");frames(45)
    expect(focusMeter==100 and staminaUse==0,"active focus and stamina")
    focusActive=false
    print("PASS Good karma extraction, alignment change refusal, Angelic ascension, active Focus and stamina")
    local C=mod("fieldkit_combat")
    local health={hero=100,bad=100};local burning=false;local aura={}
    local function native(name,sig,id,value)
        if name=="ENTITY::GET_ENTITY_HEALTH" then return true,health[id] end
        if name=="ENTITY::SET_ENTITY_HEALTH" then health[id]=value;return true end
        if name=="ENTITY::GET_LAST_ENTITY_TO_DAMAGE_ENTITY" then return true,"bad" end
        if name=="ENTITY::GET_ENTITY_COORDS" then return true,1,1,1 end
        if name=="FIRE::START_ENTITY_FIRE" then burning=id;return true end
        if name=="PED::GET_PED_MAX_HEALTH" then return true,100 end
        return false
    end
    for j=1,2 do
        health.hero=j==1 and 100 or 74
        C.aura(aura,native,"hero","Demonic",.55,{bad={},ally={}},{},function(id)return id=="bad" end)
    end
    expect(health.bad==87 and burning=="bad","thorns and hostile ignition")
    C.aura(aura,native,"hero","Angelic",.5)
    expect(health.hero==77,"regen")
    local glow=L.new({native={handle_valid=function()return true end}},B,{})
    local on,color
    local function draw(name,sig,id,flag,r)
        if name=="ENTITY::IS_ENTITY_DEAD" then return true,true end
        on=flag;color=r;return true
    end
    local g={bodies={"corpse"}}
    local ammo={priority=1,g=g,color={.2,.7,1}}
    local gunRow={priority=5,g={bodies={"corpse"}},color={.9,0,0}}
    glow:glow(draw,{ammo,gunRow});expect(on and color==.9,"weapon priority")
    glow:glow(draw,{ammo});expect(on and color==.2,"remaining ammo glow")
    glow:glow(draw,{});expect(not on,"cleanup glow")
    print("PASS aura, thorns, regen, corpse glow priority and cleanup")
    local X=stateX()
    local count=0
    local function skip()end
    for j,list in ipairs({X.Talent.definitions,X.Equipment.weapon,X.Equipment.armor}) do
        X.Book.page=j+2
        for i=1,#list do
            X.Book.index=i
            X.Book.draw(X,B,a,skip,skip,{},skip)
            count=count+1
        end
    end
    print("PASS Codex detail renders "..count)
    X.Book.page=2;X.Book.index=1
    step("C");frames(2)
    for j=1,11 do step(nil,"LB");frames(3) end
    tab("FIELDKIT / CODEX");previewCompanion("CODEX_PATHS")
    step("E");previewCompanion("CODEX_CHARACTER")
    step("E");previewCompanion("CODEX_EQUIPMENT")
end

-- Read-only lore reader regression: includes all user chapters, bounded scroll,
-- keyboard/controller section navigation and exact paragraph coverage.
do
    local X
    for i=1,80 do local n,v=debug.getupvalue(tickfn,i);if n=="X" then X=v;break end;if not n then break end end
    local L=mod("fieldkit_backstory")
    expect(#L.chapters==11,"backstory contains opening, chapters I–IX and epilogue")
    expect(L.text:find("Two souls. One infection. An eternity together.",1,true)~=nil,"complete final line")
    expect(L.scroll(1,-10000)==1 and L.scroll(1,10000)==L.maxScroll(),"scroll clamps")
    expect(L.jump(1,1)==L.chapters[2].row,"next chapter")
    expect(L.jump(L.chapters[2].row+2,-1)==L.chapters[2].row,"jump to current chapter start")
    local reconstructed={}
    for _,r in ipairs(L.rows) do
        table.insert(reconstructed,r.kind=="rule" and "⸻" or r.text)
    end
    expect(table.concat(reconstructed," "):gsub("%s+"," "):gsub(" $","")==L.text:gsub("%s+"," "),"no story text omitted by wrapping")
    local seen={}
    local function skip()end
    local function capture(x,y,v)
        expect(y>=222 and y<=770,"lore body within reading panel")
        seen[v]=true
    end
    for pos=1,L.maxScroll(),L.visible-1 do L.draw(pos,skip,capture,{}) end
    L.draw(L.maxScroll(),skip,capture,{})
    for _,r in ipairs(L.rows) do if r.text~="" then expect(seen[r.text],"every story line drawn") end end
    local B=X.Book
    local button=nil
    local I={bind=function(id)return id==button end,localTabBind=function(id)return id==button end,Talent=X.Talent,Equipment=X.Equipment}
    B.page=1;B.storyScroll=1
    button="down";B.input(I);expect(B.storyScroll==2,"reader line down")
    button="pagedown";B.input(I);expect(B.storyScroll==L.visible+1,"reader page down")
    B.storyScroll=1;button="right";B.input(I);expect(B.storyScroll==L.chapters[2].row,"reader chapter down")
    button="next";B.input(I);expect(B.page==2,"ascension follows backstory")
    button="prev";B.input(I);expect(B.page==1 and B.storyScroll==L.chapters[2].row,"reader keeps position when switching sections")
    B.storyScroll=1
    button=nil;I.bindHeld=function(id)return id=="down" end
    for i=1,12 do B.input(I,0.1) end
    expect(B.storyScroll>1,"held scroll repeats")
    I.bindHeld=nil;B.storyHeld=nil;B.storyScroll=1
    print("PASS Back Story: exact text coverage, all chapters, bounded scrolling, chapter jumps, section order and retained read position")
end

-- Actual power controller receives the shoe bonus, clears it on unequip.
do
 local A=mod("fieldkit_artifacts");local P=mod("fieldkit_powers")
 local rate,cleared=nil,false
 local host={native={available=function()return true end,handle_valid=function()return true end,call=function(n,s,...)
  local h,v=...
  if n=="ENTITY::GET_ENTITY_VELOCITY" then return 4,0,0 end
  if n=="PED::IS_PED_SWIMMING" or n=="PED::IS_PED_RAGDOLL" or n=="PED::IS_PED_CLIMBING" then return false end
  if n=="PED::_GET_PED_STAMINA" then return 100 end
  if n=="PED::SET_PED_MOVE_RATE_OVERRIDE" then rate=v;return end
  if n=="PED::_CLEAR_PED_MOVE_RATE_OVERRIDE" then cleared=true;return end
  error(n)
 end}}
 local power=P.new(host,function()end)
 power:pace("player",.2,true,A.catalog[9].mods.run)
 expect(rate and math.abs(rate-1.45)<.00001,"Tomas shoe applies 1.45 native movement rate")
 power:pace("player",.2,true,0)
 expect(cleared,"unequip restores native movement")
 local Progress=mod("fieldkit_progress")
 local data=Progress.new();local _,base=Progress.award(data,1,5,nil,{})
 local _,boost=Progress.award(data,1,5,nil,{artifactXP=3})
 expect(boost==base*4,"Scholar actual XP calculation")
 local B=mod("fieldkit_backpack");local prior=B.artifactCarry;local cap=B.capacityNow(B.new())
 B.artifactCarry=A.catalog[10].mods.carry
 expect(B.capacityNow(B.new())==cap+500000,"Atlas carry capacity")
 B.artifactCarry=prior
 print("PASS artifact integration: native 1.45 run rate and restore, fourfold XP, +500 kg capacity")
end

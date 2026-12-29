do
    local F=mod("fieldkit_fracture_config")
    local Fr=mod("fieldkit_fractured")
    local Loot=mod("fieldkit_weapon_loot")
    local c=Settings.defaults()
    local function check(v,msg) expect(v,"Fractured: "..msg) end
    check(c.frEnabled and c.frAuto and c.frRepeat and c.frHealth==10 and c.frQty==5 and c.frCooldown==5 and c.frBosses==1,"standard defaults")
    check(not c.frRegen and not c.frResist and not c.frMutate and not c.frHorde and not c.frEnrage and not c.frBonusXP and not c.frBonusDemon,"optional defaults")
    check(c.outbreakMorality and c.outbreakPartner and c.outbreakEnemies,"Outbreak protection preferences")
    for i,preset in ipairs(F.presets) do
        c.frPresetChoice=i;F.applyPreset(c)
        local i2,name=F.preset(c);check(i2==i and name==preset[1] and c.frHealth==preset[2] and c.frDamage==preset[3] and c.frQty==preset[4],"preset values")
    end
    c.frDamage=1.25;check(F.preset(c)==0,"custom preset")
    local cl=Settings.defaults({frHealth=999,frDamage=-12,frQty=0,frSpeed=0/0,frCategory=99,frSites={{id=1,kind="Target",x=5,y=6,z=7},{id=1,kind="Target",x=9,y=9,z=9},{id=2,kind="Target",x=0/0,y=5,z=5}}})
    check(cl.frHealth==100 and cl.frDamage==1 and cl.frQty==1 and cl.frSpeed==1 and cl.frCategory==10 and #cl.frSites==1,"validated settings and site migration")
    c=Settings.defaults();c.frProgressive=true;c.frMutChance=0
    local s=F.snapshot(c,100000,function(a,b)return a end)
    check(s.frHealth==100 and s.frDamage==10 and s.frQty==25,"bounded progressive difficulty")
    c.frHealth=1;check(s.frHealth==100,"immutable snapshot")
    c=Settings.defaults();c.frMutate=true;c.frMutChance=100
    for i=1,8 do c["frMut"..i]=i==1 end
    s=F.snapshot(c,0,function(a,b)return a end)
    check(s.frHealth==15 and s.mutations[1]=="Titan","enabled mutation pool")
    print("PASS Fractured config, presets, corruption bounds, snapshot and mutations")
    -- Actual existing weapon loot registry, pack transaction, collection and reloading.
    local p=B.new()
    local id=100000
    local host={joaat=function()id=id+1;return id end,native={handle_valid=function()return true end}}
    local e={hash=9155,label="Verified test firearm",kind="long"}
    local loot=Loot.new(host,B,{get=function()return p end,commit=function(n)p=n;return true end,pool=function()return {e} end,
        lookup=function(h)return h==e.hash and e or nil end,registered=function()return false end,owned=function()return false end,
        exists=function()return true end,notice=function()end,log=function()end})
    local cfg=Settings.defaults();local snap=F.snapshot(cfg,0)
    local nextPack,ids=loot:huntRewards(p,{x=100,y=101,z=20},snap,"corpse")
    check(nextPack and #ids==5 and nextPack.frStats.legendaryGenerated==5,"exact five rewards")
    for _,h in ipairs(ids) do check(B.rarity(nextPack,h)=="LEGENDARY" and nextPack.weaponLoot[h].protected,"exact rarity and protected tag") end
    nextPack.frState.serial=1;p=assert(B.decode(B.encode(nextPack)))
    check(p.weaponLoot[ids[1]].hunt and p.weaponLoot[ids[1]].protected,"persistent loot tags")
    loot:stash(ids[1],100,101,20)
    check(p.frStats.legendaryCollected==1 and p.weaponLoot[ids[1]].state=="s","trade pickup counts once")
    loot:stash(ids[1],100,101,20);check(p.frStats.legendaryCollected==1,"duplicate pickup suppressed")
    local traded=B.exchangeGun(p,ids[1],"Demonic")
    check(traded~=nil,"existing sacrifice accepts hunt weapons")
    p=traded
    cfg.frBonusDemon=true;cfg.frDemonChance=100;snap=F.snapshot(cfg,0)
    nextPack,ids=loot:huntRewards(p,{x=100,y=101,z=20},snap)
    check(#ids==6 and B.rarity(nextPack,ids[6])=="DEMONIC","bonus separate from guaranteed rarity")
    local prior=nextPack.frStats.demonicCollected;p=nextPack;loot:stash(ids[6],100,101,20)
    check(p.frStats.demonicCollected==prior+1,"Demonic collection count")
    print("PASS Fractured exact loot, rarity, persistent protection, count-once, trade integration")
    -- Coordinator simulation with native HP/readbacks and real loot generator.
    local playerH=string.rep("P",16);local bossH=string.rep("Z",16)
    local actors={[playerH]={hp=200,max=200,x=100,y=101,z=20},[bossH]={hp=1000,max=1000,x=135,y=101,z=20}}
    host.native.handle_valid=function(h)return actors[h]~=nil end
    local nativeMarks=0
    host.native.resolve=function(n)return n~="MAP::BLIP_ADD_FOR_COORDS" end
    local function nc(n,s,h,...)
        if n=="MAP::BLIP_ADD_FOR_ENTITY" then
            check((...)==bossH,"only boss tagged")
            nativeMarks+=1
            return true,73
        end
        if n=="MAP::DOES_BLIP_EXIST" then return true,cfg.frBossBlip and actors[bossH].hp>0 end
        if n=="PATH::GET_APPROX_HEIGHT_FOR_POINT" then return true,20 end
        if n=="PATH::_FIND_CLOSEST_NAVMESH_POINT" then local y,z=...;return true,h,y,z end
        local a=actors[h]
        if n=="ENTITY::GET_ENTITY_COORDS" then return true,a.x,a.y,a.z end
        if n=="ENTITY::GET_ENTITY_HEALTH" then return true,a.hp end
        if n=="ENTITY::GET_ENTITY_MAX_HEALTH" then return true,a.max end
        if n=="ENTITY::IS_ENTITY_DEAD" then return true,a.hp==0 end
        if n=="INTERIOR::GET_INTERIOR_FROM_ENTITY" then return true,0 end
        if n=="INTERIOR::IS_VALID_INTERIOR" then return true,false end
        if n=="ENTITY::SET_ENTITY_HEALTH" then a.hp=(...);return true end
        return false
    end
    local failSave=false;local clearCount=0;local awardID
    p=B.new()
    local r=Fr.new(host,B,nc,{get=function()return p end,commit=function(n)if failSave then return false end;p=n;return true end,
        rewards=function(a,b,c,d)return loot:huntRewards(a,b,c,d) end,
        clear=function()clearCount+=1 end,log=function()end,notice=function()end,xpAward=function(i,n) awardID=i;return true,n end})
    cfg=Settings.defaults();cfg.outbreak=true;cfg.frAuto=true;cfg.frBonusXP=true;cfg.frBonusBless=true;cfg.frBlessQty=3;cfg.frXP=2
    check(r:mark(cfg,playerH,"Target"):find("registered")~=nil,"mark outdoor site")
    local outbreak={active=true,records={},level=1}
    local function tick(dt,allowed,dead)r:tick(dt,playerH,cfg,"character",allowed~=false,true,dead==true,outbreak)end
    tick(.3);check(r.mission and r.request and r.request.health==10 and r.request.role=="boss","request exact standard health")
    local req=r.request
    check(r.banner and r.banner.title:find("STARTED"),"start banner")
    cfg.frHealth=100;cfg.frQty=25;cfg.frDemonChance=100
    check(r:spawned(bossH,req),"registered exact actor")
    outbreak.records[bossH]={hunt=req,healthTried=true,huntHealthOK=true}
    tick(.3);check(r.actors[bossH].ready and r:suppress(bossH),"verified actor and ordinary reward suppressed")
    check(nativeMarks==1,"boss marked by default")
    local support=string.rep("S",16)
    actors[support]=actors[bossH]
    r.actors[support]={role="support",request=req,seen=r.clock,ready=true}
    outbreak.records[support]=outbreak.records[bossH]
    cfg.frBossBlip=false;tick(.3);check(nativeMarks==1,"disabled boss marker")
    cfg.frBossBlip=true;tick(.3);check(nativeMarks==2,"restored boss marker without support")
    r.actors[support]=nil;outbreak.records[support]=nil
    host.native.resolve=nil
    print("PASS native hunt boss toggle and support exclusion")
    actors[bossH].hp=0;check(r:dead(bossH,{x=135,y=101,z=20}),"confirmed death")
    check(not r:dead(bossH,{x=135,y=101,z=20}),"duplicate callback")
    failSave=true;tick(.3);check(p.frStats.completed==0 and r.mission~=nil,"failed reward save retains encounter")
    failSave=false;tick(.3);check(p.frStats.completed==1 and p.frStats.bosses==1 and p.frStats.legendaryGenerated==5 and p.blessings==3 and r.cooldown==300,"completion snapshot exact reward and cooldown")
    check(p.frState.xpAmount==1500,"snapshot XP reward")
    tick(1.1);check(awardID and p.frStats.xp==1500 and p.frState.xpId==0,"XP receipt confirmed")
    check(r.banner and r.banner.details:find("1500 bonus XP"),"confirmed XP banner")
    local saved=assert(B.decode(B.encode(p)))
    p=saved;r:reset();tick(.3);check(not r.mission and r.cooldown>0 and p.frStats.completed==1,"reload no duplicate")
    check(r:resetStats() and p.frStats.completed==0 and p.frState.progression==1 and p.blessings==3,"reset preserves earned progression and funds")
    print("PASS Fractured coordinator confirmed death, failed save retry, frozen rewards, cooldown, XP and reload")
    p=B.new();r:reset();cfg=Settings.defaults();cfg.outbreak=true
    tick(.4);check(r.mission and r.mission.site.kind=="Wild Rift" and not r.mission.activated,"auto hunt without marks")
    local site=r.mission.site
    actors[playerH].x=site.x+80;actors[playerH].y=site.y
    tick(.4);check(r.banner and r.banner.title:find("APPROACHING"),"approach banner")
    local calls=0
    mod("fieldkit_frontier").draw(r.banner,r.clock+.3,function()calls+=1 end,function()calls+=1 end)
    check(calls>4,"banner draw calls")
    actors[playerH].x=site.x
    tick(.4);check(r.mission.activated and r.request and r.banner.title:find("STARTED"),"auto activation")
    -- Relationship-group and story-partner flag ownership is reversible.
    local A=mod("fieldkit_outbreak_allies")
    local friendly=string.rep("F",16);local data={[playerH]={group=111},[friendly]={group=222,flag=false},[bossH]={group=333}}
    local edges={};local createCalls=0;local createMode="success"
    local ah={joaat=function()return 777 end,native={handle_valid=function(h)return data[h]~=nil end}}
    local function ac(n,s,h,...)
        local a,b,c=...
        if n=="PED::ADD_RELATIONSHIP_GROUP" then
            createCalls+=1
            check(s=="u32,buf->b" and h==777,"relationship group requires writable output pointer")
            check(buffer.readu32(a,0)==0,"fresh initialized output buffer")
            if createMode=="refused" then return false,nil end
            if createMode=="false" then return true,false end
            if createMode=="no-write" then return true,true end
            buffer.writeu32(a,0,createMode=="mismatch" and 999 or h)
            return true,true
        end
        if n=="PED::GET_PED_RELATIONSHIP_GROUP_HASH" then return true,data[h].group end
        if n=="PED::SET_PED_RELATIONSHIP_GROUP_HASH" then data[h].group=a;return true end
        if n=="PED::SET_RELATIONSHIP_BETWEEN_GROUPS" then edges[tostring(a)..":"..tostring(b)]=h;return true end
        if n=="PLAYER::_GET_PARTNER_PED" then return true,friendly end
        if n=="PED::IS_PED_IN_GROUP" then return true,true end
        if n=="PED::GET_PED_CONFIG_FLAG" then return true,data[h].flag end
        if n=="PED::SET_PED_CONFIG_FLAG" then data[h].flag=b;return true end
        return false
    end
    local al=A.new(ah,ac,function()end);local rec={h=bossH}
    al:tick(1,{outbreakEnemies=true,outbreakPartner=true},playerH,{[bossH]=rec})
    al:infect(rec)
    check(data[bossH].group==777 and edges["777:222"]==5 and edges["222:777"]==5 and data[friendly].flag,"hostile membership and partner flag readback")
    al:reset({[bossH]=rec});check(data[bossH].group==333 and not data[friendly].flag,"restore owned state")
    check(createCalls==1,"one group registration only")
    for _,mode in ipairs({"refused","false","no-write","mismatch"}) do
        createMode=mode;edges={};local failed=A.new(ah,ac,function()end)
        local item={h=bossH};local before=createCalls
        failed:tick(1,{outbreakEnemies=false,outbreakPartner=false},playerH,{[bossH]=item})
        check(createCalls==before,"disabled must not call group native")
        failed:tick(2,{outbreakEnemies=true,outbreakPartner=true},playerH,{[bossH]=item})
        failed:infect(item)
        failed:tick(3,{outbreakEnemies=true,outbreakPartner=true},playerH,{[bossH]=item})
        check(not failed.created and createCalls==before+1 and data[bossH].group==333 and next(edges)==nil,"refusal or unverified output cannot assign groups or retry")
        check(data[friendly].flag,"partner retention remains independent of failed group")
        failed:reset({[bossH]=item})
        check(not data[friendly].flag,"partner retention still restores")
    end
    print("PASS Outbreak enemy relationship, writable output buffer, verified group hash, failure guard and reversible story partner flag")
end

do
    local L=mod("fieldkit_outbreak_profile")
    local j,l=0x257E5BAC,0x2FE5AF54
    local live={[j]={score=-4.25,condition=0},[l]={score=-88.5,condition=3}}
    local writes,refuse,invalid=0,false,false
    local function call(n,s,k,v)
        local p=live[k]
        if n=="PLAYER::_GET_STORY_CHARACTER_TEMPERAMENT_VALUE" then return not invalid,p.score end
        if n=="PLAYER::_GET_STORY_CHARACTER_TEMPERAMENT_CONDITION" then return not invalid,p.condition end
        if n=="PLAYER::_SET_STORY_CHARACTER_TEMPERAMENT_VALUE" then writes+=1;if not refuse then p.score=v end;return true end
        if n=="PLAYER::_SET_STORY_CHARACTER_TEMPERAMENT_CONDITION" then writes+=1;if not refuse then p.condition=v end;return true end
        return false
    end
    local a=L.new(call,function()end)
    local function tick(on,allowed,gen) a:tick(.25,on,allowed,gen or "save1") end
    expect(Settings.defaults().outbreakMorality and not Settings.defaults({outbreakMorality=false}).outbreakMorality,"lock defaults and persisted opt-out")
    tick(true,true);expect(writes==0,"capture only, no forced tier")
    live[j].score=-95;live[j].condition=3;live[l].score=1;live[l].condition=0
    tick(true,true);expect(live[j].score==-4.25 and live[j].condition==0 and live[l].score==-88.5 and live[l].condition==3 and writes==4,"restore exact independent score and condition")
    tick(false,true);live[j].score=-21;tick(false,true);expect(live[j].score==-21 and writes==4,"disabled means no writes")
    tick(true,true,"save2");live[j].score=-60;tick(true,false,"save2");expect(live[j].score==-60,"suspend in inactive gameplay")
    refuse=true;tick(true,true,"save2");expect(live[j].score==-60 and a.failures[j],"setter refusal detected by readback")
    refuse=false;tick(true,true,"save2");expect(live[j].score==-21 and not a.failures[j],"verify retry without changing baseline")
    tick(true,true,"save3");live[j].score=0;invalid=true;local old=writes;tick(true,true,"save3");expect(writes==old,"invalid reads do not write")
    print("PASS Outbreak profile lock exact character score/condition, opt-out, save scope, readback")
end
do
    local M=mod("fieldkit_frontier")
    local function nav(n,s,x,y,z)
        if n=="PATH::GET_APPROX_HEIGHT_FOR_POINT" then return true,10 end
        return true,x,y,z
    end
    local c=Settings.defaults()
    expect(c.frExplore and c.frBanner,"automatic sites and difficulty banners default on")
    local p={x=42,y=50,z=10}
    expect(M.find(nav,p,c,1).z==10 and not M.find(nav,p,c,1,function()return true end),"valid auto site, shelter excluded")
    local h=string.rep("A",16)
    local deleted=false
    local function native(n,s,...)
        if n=="CAMERA::GET_GAMEPLAY_CAM_ROT" then return true,0,0,0 end
        if n=="CAMERA::GET_GAMEPLAY_CAM_COORD" or n=="ENTITY::GET_ENTITY_COORDS" then return true,42,50,10 end
        if n=="VISE::_CREATE_OBJECT_TRACKED" then return true,2 end
        if n=="VISE::_CREATE_RESULT" then return true,2,h end
        if n=="ENTITY::GET_ENTITY_MODEL" then return true,"0x00000000000000AB" end
        if n=="OBJECT::DELETE_OBJECT" then deleted=true end
        return true,true
    end
    local b=mod("fieldkit_build").new({native={handle_valid=function(v)return v==h end},input={is_down=function()return false end},mm3_64=function()return "0x00000000000000AB" end},native,function()end)
    local function press(k)b:tick(.01,h,true,function(q)return k==q end)end
    press("F4");press("ENTER");expect(#b.placed==1,"place tracked prop")
    press("M");expect(b:inside(p) and not b:inside({x=42,y=50,z=17}),"bounded shelter")
    press("M");press("BACKSPACE");expect(not b:inside(p) and deleted,"undo")
    print("PASS build placement, undo, shelter boundaries and procedural navigation")
end
do
    local player=string.rep("p",16);local guard=string.rep("g",16)
    local x=0;local gx=0;local frozen=false;local target=nil;local released=0
    local function call(n,s,h,v,...)
        if n=="ENTITY::GET_ENTITY_COORDS" then return true,h==player and x or gx,0,1 end
        if n=="ENTITY::GET_ENTITY_HEADING" then return true,90 end
        if n=="ENTITY::IS_ENTITY_DEAD" then return true,false end
        if n=="VISE::_CREATE_PED_TRACKED" then return true,11 end
        if n=="VISE::_CREATE_RESULT" then return true,2,guard end
        if n=="ENTITY::GET_ENTITY_MODEL" then return true,"0x1234" end
        if n=="ENTITY::FREEZE_ENTITY_POSITION" then frozen=v end
        if n=="ENTITY::SET_ENTITY_COORDS_NO_OFFSET" then gx=v end
        if n=="TASK::TASK_COMBAT_PED" then target=v end
        if n=="ENTITY::SET_PED_AS_NO_LONGER_NEEDED" then released+=1 end
        return true,true
    end
    local host={native={resolve=function()return true end,handle_valid=function(h)return h==guard end},mm3_64=function()return "0x1234" end}
    local r=mod("fieldkit_guards").new(host,call,function()end,mod("fieldkit_recruit_catalog"),mod("fieldkit_party_store"),{partyThreat=function()return "infected" end})
    local zone={x=0,y=0,z=1};local b={active=true,zones={zone}}
    local function step(k)r:tick(.6,player,b,function(q)return q==k end,true)end
    x=15;step("L");expect(not r.job,"outside refused")
    x=0;step("O");step("L");expect(r.tier==3 and r.job and not r.job.request,"military wait until clear")
    x=3;step();step();expect(frozen and target=="infected" and r.owned[guard],"stationary defense")
    b.active=false;gx=16;step();expect(gx==0,"post correction after exit")
    r:clear(zone);expect(not frozen and released==1 and not r.owned[guard],"release shelter")
    b.active=true;x=0;step("L");x=4;step();step("U");expect(#r.posts==0 and released==2,"cancel pending guard")
    print("PASS shelter guard deployment, containment, target, dismissal and cancellation")
end
do
 local F=mod("fieldkit_finance")
 local raw,bank,day,fail=nil,5000,10,false
 local api={read=function()return "save",raw end,save=function(id,s)raw=s;return true end,
 balance=function()return 50,bank end,move=function(n)if fail then return nil end;bank=bank+n;return bank end,
 day=function()return day end,ready=function()return true end}
 local f=F.new(api);f:refresh()
 f:trade();expect(bank==5000,"review");f:trade();expect(bank==4654 and f.p[1]==1e8,"buy via BUCK ME")
 f.index=2;f:trade();f:trade()
 f.index=15;f.size=2;f:trade();f:trade();expect(f.p[15]==100000,"fractional crypto")
 f.index=1;f.action=4;local prior=bank;f:trade();f:trade()
 expect(bank==prior+812 and not f.p[1] and not f.p[2] and f.p[15]==100000,"sell equities only")
 f=F.new(api);day=11;f:refresh();expect(f.day==1 and f.p[15]==100000,"reload and day change")
 fail=true;prior=raw;f.index=15;f.action=3;f:trade();f:trade();expect(raw==prior,"refused payout restored")
 fail=false;f:trade();f:trade();expect(not f.p[15],"sell all crypto units")
 f.index=15;f.action=1;f:trade();expect(not f.preview,"insufficient funds")
 f.index=1;f.size=6;f:trade();f:trade();local before=bank
 f.action=2;f.size=5;f:trade();f:trade();expect(f.p[1]==4e8 and bank==before+math.floor(F.quote(1,1)),"partial sale")
 before=bank;api.save=function()error("storage failure")end
 f:trade();f:trade();expect(bank==before and f.p[1]==4e8,"failed save")
 local count=0;local function draw()count+=1 end
 f:draw(draw,draw,{});expect(count>200,"graph rendered")
 print("PASS Finance BUCK ME orders, fractional crypto, liquidation, rollback, chart and day")
end

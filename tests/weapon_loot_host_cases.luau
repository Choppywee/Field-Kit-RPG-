do
    local L=mod("fieldkit_weapon_loot")
    local p=B.new()
    local id=0x30200000;local grants=0;local registry={};local possessions={};local entries={[123]={hash=123,label="Test Rifle",kind="long"}}
    local accepted=true;local ready=true
    local mock={joaat=function() id=id+1;return id end,weapon={can_register=function() return ready end,
        register=function(o)
            expect(o.name==o.spec and o.template==123 and o.droppable,"separate native key, verified template")
            registry[o.name]=true
            return true,{weapon_hash=o.name,item_hash=o.name}
        end}}
    local r=L.new(mock,B,{get=function()return p end,commit=function(q)if #B.encode(q)>4096 then return false end;p=assert(B.decode(B.encode(q)));return true end,
        lookup=function(h)return entries[h] end,art=function()return "long" end,registered=function(h)return registry[h]==true end,
        add=function(h,e,label)entries[h]={hash=h,label=label,kind=e.kind}end,pool=function()return {entries[123]}end,ammo=function()return 999 end,
        exists=function()return true end,owned=function(h)return possessions[h] end,give=function(h)grants=grants+1;if not accepted then return true,0 end;possessions[h]=true;return true,1 end,
        notice=function()end,log=function()end})
    r:bind("Jason")
    local function count()local n=0;for _ in pairs(p.weaponLoot) do n=n+1 end;return n end
    local target=r.interval
    for i=1,target do
        r:death("z"..i,{x=i*10,y=0,z=0},true,nil,true,100)
        expect(#p.ground==i and p.ground[i].ammo==999 and p.ground[i].count>=12,"every observed zombie creates real compatible ammo")
        expect(count()==(i==target and 1 or 0),"weapon drop occurs on randomized 2–3 kill interval")
    end
    r:death("z"..target,{x=target*10,y=0,z=0},true,nil,true,100)
    expect(count()==1 and #p.ground==target,"duplicate death ignored")
    r:death("cop",{x=100,y=0,z=0},false,nil,true,100)
    expect(count()==2,"normal hostile roll independent of zombie quota")
    expect(#r:rows(p,100,0,0)==1 and #r:rows(p,150,0,0)==0,"nearby range")
    local h=r:rows(p,100,0,0)[1].hash
    local before=B.encode(p);expect(before:match("FIELDKIT_BACKPACK_9"),"new loot schema")
    expect(B.decode(before).weaponLoot[h].base==123 and B.decode(before).weaponRanks[h]~=nil,"unique definition and ranks persist")
    local config={autoGuns=1,gunReach=3,gunTier=1,gunLegend=true,gunNotice=true,gunDuplicates=true}
    r:auto(config,100,0,0)
    expect(p.weaponLoot[h].state=="s" and grants==0 and r.toast,"trade only and notification")
    local C=mod("fieldkit_colony");local kept=p;local hidden=assert(C.stashMove(B,p,"gun",h,1,true));p=assert(B.decode(B.encode(hidden)));assert(p.stashGuns[h] and #r:rows(p)==0 and not B.exchangeGun(p,h,false) and not r:drop(h,100,0,0));p=assert(C.stashMove(B,p,"gun",h,1,false));assert(p.weaponRanks[h] and B.encode(p)==B.encode(kept))
    print("PASS 1.8 stash: unique firearm metadata retained and sale/drop blocked until withdrawal")
    expect(r:drop(h,100,0,0) and not r:drop(h,100,0,0),"trade drop once")
    r.autoAt=nil;r:auto(config,100,0,0)
    expect(p.weaponLoot[h].manual and p.weaponLoot[h].state=="g","manual cache survives reload without reloot")
    p=assert(B.decode(before))
    print("PASS automatic trade, no grant, manual drop exclusion after save")
    r:pickup(h,150,0,0);expect(grants==0,"out of range cannot grant")
    ready=false;r:pickup(h,100,0,0);expect(p.weaponLoot[h].state=="g" and grants==0,"registration unavailable retains drop")
    ready=true;accepted=false;r:pickup(h,100,0,0);expect(p.weaponLoot[h].state=="g" and grants==1,"explicit native refusal retains drop")
    accepted=true;r:pickup(h,100,0,0);expect(p.weaponLoot[h].state=="p" and grants==2,"pending save before native grant")
    r:pickup(h,100,0,0);expect(grants==2,"no duplicate grant while pending")
    r:tick(1);expect(p.weaponLoot[h].state=="o" and #r:rows(p,100,0,0)==0,"ownership readback finalizes")
    registry={};r:bind("reloaded Jason");r:tick(2)
    expect(registry[h] and grants==2 and p.weaponLoot[h].state=="o","restore registration without duplicate grant")
    expect(B.rarity(p,h)~=nil and B.rank(p,123)[1]==0,"stock weapon unaffected")
    local lo=L.roll(function(a,b)return a end,nil);expect(lo[1]+lo[3]==0,"stock threshold")
    local hi=L.roll(function(a,b)return b end,"boss");expect(hi[1]+hi[3]==40 and hi[2]==0 and hi[4]==0,"legendary ranks only supported stats")
    -- Capacity rotation only recycles generated ammunition, never user caches.
    local start=B.new()
    for i=1,47 do start=assert(B.groundLoot(start,"ration",1,i*10,0,0,true)) end
    start=assert(B.dropAmmo(start,999,15,500,0,0,true))
    start=assert(B.dropAmmo(start,999,20,600,0,0,true))
    expect(#start.ground==48 and start.ground[48].x==600 and start.ground[1].id=="ration","recycle generated ammo only")
    print("PASS loot: 2–3 zombie cadence, guaranteed ammo, dedup, ordinary hostile, radius, save schema, rank isolation, native refusal, exact ownership, no duplicate grant, registration restore, cache rotation")
end
do
    -- Actual main-script observer, native grant, Nearby rendering and persisted rank.
    local function frames(n)for i=1,n do step() end end
    local function ledger() return assert(B.decode(storyBlobs[string.format("fieldkit.pack.%08X",charId)])) end
    local p=ledger();p.ground={};p.cashDrops={};p.weaponLoot={};p.pending=nil
    storyBlobs[string.format("fieldkit.pack.%08X",charId)]=B.encode(p)
    stored.settings_v1.autoGuns=0;stored.settings_v1.xp=false;stored.settings_v1.weaponDrops=true;stored.settings_v1.weaponDropChance=100;stored.settings_v1.outbreak=false
    extra.lootRegistry={};extra.lootGrants=0;extra.lootEnemy=true
    fake.weapon.can_register=function()return true end
    fake.weapon.is_registered=function(h)return extra.lootRegistry[h]~=nil end
    fake.weapon.register=function(o)extra.lootRegistry[o.name]=o;return true,{weapon_hash=o.name,item_hash=o.name}end
    xpActive=true;xpDead=false;xpHP=100;xpSource=P
    unloadfn("removed");reload();frames(35)
    local function hex(h)return (h:gsub(".",function(c)return string.format("%02X",string.byte(c))end)) end
    local function observe()eventCallbacks["fieldkit.progress.peds"]({player=hex(P),peds={hex(xpTarget)}});frames(4) end
    observe();xpDead=true;xpHP=0;observe();frames(3)
    local h
    for k,v in pairs(ledger().weaponLoot) do if v.state=="g" then h=k end end
    expect(h~=nil,"actual main observes hostile death with XP disabled")
    step(inventoryKey);frames(14)
    step("Q");step("Q")
    expect(has("Pick up unique weapon"),"actual Nearby detail renders rolled weapon")
    step("ENTER");frames(18)
    expect(extra.lootGrants==1 and ledger().weaponLoot[h].state=="o" and owned[h],"actual native inventory pickup settles once")
    step("ESCAPE");frames(2)
    print("PASS actual main: hostile death independent of XP, Nearby weapon tile, native registration/grant, owned readback")
end

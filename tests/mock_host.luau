-- Offline VISE host simulation. The Python runner prepends compiled source strings.
-- This tests actual script tick/render wiring without a game process.
local function expect(x,message)
    if not x then error(message,2) end
end
local modules={}
local function mod(name)
    if not modules[name] then
        local f=assert(loadstring(SOURCES[name],name))
        setfenv(f,setmetatable({require=mod},{__index=getfenv()}))
        modules[name]=f()
    end
    return modules[name]
end
local cat=mod("fieldkit_catalog")
local M=mod("fieldkit_model")
local B=mod("fieldkit_backpack")
local Powers=mod("fieldkit_powers")
local Combat=mod("fieldkit_combat")
local Progress=mod("fieldkit_progress")
local Settings=mod("fieldkit_settings")
local pack=B.new()
local encoded=B.encode(pack)
expect(B.encode(assert(B.decode(encoded)))==encoded,"backpack serialization round trip")
expect(B.decode("bad") == nil,"reject corrupt blob")
expect(B.decode(encoded.."\nA,00000000,1")==nil,"reject invalid ammo hash")
expect(not B.add(pack,"supply","medkit",100),"reject stack overflow")
for h=1,48 do
    local n=math.min(B.room(pack,"ammo",h),B.ammoLimit)
    if n>0 then expect(B.add(pack,"ammo",h,n),"capacity add") end
end
expect(B.weight(pack)<=B.capacity,"capacity invariant")
local seed=B.new()
local journal=assert(B.beginTransfer(seed,"deposit",999,32,17))
expect(journal.ammo[999]==nil and journal.pending.qty==15,"deposit not prematurely credited")
journal=assert(B.decode(B.encode(journal)))
local done,why=B.finishTransfer(journal,17)
expect(why=="success" and done.ammo[999]==15 and not done.pending,"exact deposit confirmation")
local withdraw=assert(B.beginTransfer(done,"withdraw",999,17,32))
expect(withdraw.ammo[999]==nil and withdraw.pending.qty==15,"withdraw reserves before native")
local ambiguous,why=B.finishTransfer(withdraw,18)
expect(why=="unconfirmed_reserved" and not ambiguous.ammo[999],"ambiguous withdrawal cannot duplicate")
local stacking=B.new()
expect(B.add(stacking,"supply","bandage",11),"multiple stacks accepted")
expect(B.count(stacking)==6,"12 bandages split into 10 and 2")
local dropped=assert(B.drop(stacking,"bandage",10,100,200,30))
expect(dropped.supplies.bandage==2 and dropped.ground[1].count==10,"drop preserves quantity")
expect(B.drop(stacking,"bandage",11,100,200,30)==nil,"drop stack max 10")
expect(B.pickup(dropped,1,110,200,30)==nil,"cannot pick up distant cache")
dropped=assert(B.decode(B.encode(dropped)))
local recovered,n=B.pickup(dropped,1,100,200,30)
expect(n==10 and recovered.supplies.bandage==12 and #recovered.ground==0,"ground persists and recovers without duplication")
for version=2,4 do
    local old=string.gsub(string.gsub(encoded:gsub("\nP,0",""),"FIELDKIT_BACKPACK_8","FIELDKIT_BACKPACK_"..version),"\nW,[^\n]+","")
    local migrated=assert(B.decode(old))
    expect(migrated.weaponPrefs.damage==0 and not migrated.weaponPrefs.explosive,"legacy save migrates with stock combat")
end
local legacy5=encoded:gsub("\nP,0",""):gsub("FIELDKIT_BACKPACK_8","FIELDKIT_BACKPACK_5"):gsub("\nW,[^\n]+","\nW,1,2,1").."\nU,0000006F,feet,2,1"
local old5=assert(B.decode(legacy5))
expect(old5.paid.explosive and old5.paid.damage==2 and old5.paid.rocket==1 and old5.paidKits[111].level==2 and old5.paidKits[111].flight,"old paid unlocks grandfathered")
local fullyOff=assert(B.setUpgrade(old5,111,"feet",0,false))
fullyOff=assert(B.decode(B.encode(fullyOff)))
expect(not fullyOff.upgrades[111] and fullyOff.paidKits[111].level==2 and fullyOff.paidKits[111].flight,"paid tiers persist even disabled")
local upgradedWeapons=assert(B.setWeaponPrefs(B.new(),true,2,3))
local wp=assert(B.decode(B.encode(upgradedWeapons))).weaponPrefs
expect(wp.explosive and wp.damage==2 and wp.rocket==3,"combat prefs roundtrip")
expect(B.setWeaponPrefs(B.new(),true,4,0)==nil,"reject invalid damage level")
expect(B.decode(encoded.."\nW,1,1,1")==nil,"reject duplicate combat record")
local upgradedSeed=assert(B.setUpgrade(B.new(),111,"feet",3,true))
expect(B.decode(B.encode(upgradedSeed)).upgrades[111].flight,"upgrade schema roundtrip")
expect(B.setUpgrade(upgradedSeed,222,"hands",1,true)==nil,"flight only for footwear")
expect(B.setUpgrade(upgradedSeed,111,"feet",4,false)==nil,"reject invalid upgrade level")
expect(B.decode(B.encode(upgradedSeed).."\nU,000000DE,hands,1,1")==nil,"reject invalid saved flight")

do
local capacitySeed=B.new()
local v7=B.encode(capacitySeed):gsub("FIELDKIT_BACKPACK_8","FIELDKIT_BACKPACK_7"):gsub("\nP,0","")
expect(B.decode(v7).packLevel==0,"v7 migration retains stock capacity")
for i=1,10 do
    local nextRank,price=B.packUpgrade(capacitySeed)
    expect(nextRank and nextRank.packLevel==i and price==i*2500,"escalating rank cost")
    capacitySeed=assert(B.decode(B.encode(nextRank)))
    expect(B.capacityNow(capacitySeed)==15000+i*5000,"capacity rank persisted and enforced")
end
expect(not B.packUpgrade(capacitySeed),"capacity max prevents further purchase")
B.setTalentModifiers({carry=8000,ammoReserve=200})
expect(B.capacityNow(capacitySeed)==73000,"talents stack with purchased capacity")
expect(B.add(capacitySeed,"ammo",999,500) and B.add(capacitySeed,"ammo",999,200),"talent reserve persists")
local cache=assert(B.dropAmmo(capacitySeed,999,700,100,200,30))
expect(not cache.ammo[999] and cache.ground[1].ammo==999 and cache.ground[1].count==700,"drop all rounds including talent reserve")
cache=assert(B.decode(B.encode(cache)))
expect(not B.pickup(cache,1,110,200,30),"ammo caches enforce proximity")
local recovered,count=B.pickup(cache,1,100,200,30)
expect(count==500 and recovered.ammo[999]==500 and recovered.ground[1].count==200,"recover full-sized batch without duplication")
recovered,count=B.pickup(recovered,1,100,200,30)
expect(count==200 and recovered.ammo[999]==700 and #recovered.ground==0,"recover remainder")
B.setTalentModifiers({})
local partial,result,actual=B.finishTransfer(withdraw,22,true)
expect(result=="partial" and actual==5 and partial.ammo[999]==10,"verified partial withdrawal preserves unused reserve")
end
print("PASS backpack model: serialization, validation, capacity, exact transfer, reservation")
local m=M.new()
m.weapons[11]={hash=11,type="weapon",kind="long",label="Rifle"}
m.weapons[12]={hash=12,type="weapon",kind="long",label="Shotgun"}
m.weapons[13]={hash=13,type="weapon",kind="side",label="Pistol"}
M.reconcile(m)
expect(m.assigned.primary==11 and m.assigned.secondary==12 and m.assigned.sidearm==13,"initial slot assignment")
expect(M.assign(m,13,"primary")==nil,"incompatible assignment must be rejected")
expect(M.assign(m,12,"primary")=="primary" and m.assigned.secondary==nil,"swap does not duplicate")
expect(M.clearSlot(m,"primary"),"clear slot")
M.reconcile(m)
expect(M.isAssigned(m,12)==nil,"cleared slot stays cleared")
m.weapons[13]=nil
M.reconcile(m)
expect(m.assigned.sidearm==nil,"lost weapon removed from slot")
print("PASS state model: assignment, compatibility, swapping, clearing, loss")

local W=cat.weapons[1].hash
local G=nil
for h,k in pairs(cat.clothing) do if k=="armor" then G=h; break end end
expect(G~=nil,"armor catalog")
local P=string.rep("P",16)
local R=string.rep("R",16)
local owned={[W]=true}
local equipped=0
local utilityHash=0xAABB784F
local uniqueHash=0xDDEE1245
local wieldedOverride=nil
local selectedOverride=nil
local storedWeapons={}
local weaponGuid="0123456789ABCDEF"
local rootGuid=string.rep("R",16)
local lockerGuid=string.rep("L",16)
local directGuidMode="missing"
local directDrawMode=nil
local directToggleUnlock=false
local actualSlot=0x1D2757A5
local bridgeMode=nil
local bridgeTakes=0
local bridgeCancels=0
local bridgeAliasOnly=false
local requireInventorySlot=false
local slotRequests={}
local drawnAlias=nil
local forceToggleOnly=false
local spaceAvailable=true
local toggleCount=0
local treeReads=0
local storedGUIDHash=nil
local expectMode=nil
local equipRefused=false
local refuseInventoryEquip=false
local nativeGuidEquip=0
local inventoryEquip=0
local equipDelay=0
local requestedEquip=nil
local pendingInventory=0
local pendingWeaponHash=nil
local wardrobe={G}
local worn={string.format("0x%08X%08X",0x44E21C90,G)}
local current={}
local nextCollection=100
local expectedCollection=nil
local tickfn,hudfn,menufn,unloadfn
local options={}
local rowByName={}
local stored={settings_06_migrated=true,settings_v1={enabled=false,bindPads={inventory="RB+Y"},physicalWheel=true}}
local log={}
local drawn={}
local keys={}
local pads={}
local mission=false
local swimming=false
local falling=false
local climbing=false
local gridGen=1
local foreignOverlay=false
local noIcon=false
local tileMissing=false
local eventCallbacks={}
local eventsEmitted={}
local drawnImages=0
local captureDraws=false
local drawOps={}
local viewportW,viewportH=1920,1080
local inVehicle=false
local controlCalls=0
local nativeEquip=0
local applyCount=0
local releases=0
local allowLoad=true
local nativeAmmo=32
local ammoWrites=0
local pendingAmmo=nil
local pendingAmmoHash=nil
local ammoDelay=0
local hp=50
local timeScale=1
local alpha=255
local npcIgnore=false
local explosive=false
local damageMods={}
local projectile=nil
local projectileAlive=false
local projectileShot=false
local confirmedDetonation=false
local extraBlasts=0
local Rocket=string.rep("Q",16)
local gravity=true
local collision=true
local sweepBlocked=false
local sweepPending=false
local sweepCount=0
local frozen=false
local ragdoll=true
local shotImpact=nil
local strikes,fires,shocks=0,0,0
local trunkStored=false
local Trunk=string.rep("T",16)
local incoming=1.0
local meleeMod=1.0
local vx,vy,vz=0,0,0
local jumping=false
local airborne=false
local height=0
local phoneOpen=false
local tile=0
local pendingApp=false
local overlay=false
local tileRemovals=0
local pictureCount=0
local medOwned=0
local nativeInventoryAvailable=true
local wx,wy,wz=100,200,30
local wallet=100
local bank=10000
local rejectBankPackSave=false
local rejectUpgradeSave=false
local rejectProgressSave=false
local storyGen=0
local storyBlobs={}
local storyAvailable=true
local charId=101
local xpTarget=string.rep("J",16)
local tradePed=string.rep("N",16)
local tradeActive,tradeCop=false,false
local otherTarget=string.rep("K",16)
local xpHP=100
local xpDead=false
local xpSource=nil
local xpActive=false
local simulatedTimer=1000
local flowNodes={111}
local acceptChange=true
local function j(s)
    if s=="WEAPON_UNARMED" then return 0x12345678 end
    local n=0
    for i=1,#s do n=(n*33+string.byte(s,i))%4294967296 end
    return n
end
local attrLive={[14]=40,[29]=40,[30]=100,[31]=100}
local maxHpLive=100
local staminaUse=1.0
local shotSpread,noiseMult,driveTorque=1.0,1.0,1.0
local focusMeter,focusUnlocked,focusActive=20,true,false
local driven=nil
local refuseRanks=false
local native={}
local extra={wanted=0,animals={},serial=0,models={},recruitModels={},spawnCount=0,releaseCount=0,followCount=0,
    car=string.rep("V",16),carModel="0x0000000000ABCDEF",hasCar=false,driving=false,carHealth=.55,body=.60,tank=.80,dirt=.7,tyres=true,locked=1,running=false}
local function hashModel(name)return string.format("0x00000000%08X",j(name)) end
for _,r in ipairs(mod("fieldkit_pet_catalog").rows) do extra.models[hashModel(r.name)]=true end
local hostAvailable=true
native.available=function() return hostAvailable end
native.handle_valid=function(h) return type(h)=="string" and #h==16 end
native.resolve=function(n) return extra.vise100 and extra.vise100[n] or nil end
native.call=function(name,sig,...)
    if extra.buildEntryWatch and (name=="VISE::_POOL_FIND_NEAREST" or name=="VISE::_POOL_SNAPSHOT" or name=="VISE::_POOL_SNAPSHOT_AT") and (...)==2 then
        extra.buildEntryWatch=extra.buildEntryWatch+1
    end
    if name=="DLC::GET_IS_LOADING_SCREEN_ACTIVE" then return extra.loadingScreen==true end
    if name=="DLC::GET_IS_INITIAL_LOADING_SCREEN_ACTIVE" then return extra.initialLoading==true end
    local args={...}
    if name=="VISE::_WEAPON_INFO_GET_U32" and extra.metadataAmmo then
        local v=extra.metadataAmmo[args[1]];return v~=nil,v or 0
    end
    if name=="WEAPON::_GET_DEFAULT_AMMO_TYPE_FOR_WEAPON" and extra.metadataAmmo and extra.metadataAmmo[args[1]] then return 0 end
    if name=="VISE::_GET_VEHICLE_MOD_KIT_HASH" and extra.vise100 and extra.hasCar then return 0x12345678 end
    if name=="VISE::_GET_VEHICLE_MOD_KIT_GROUP_COUNT" and extra.vise100 then return 6 end
    if name=="VISE::_GET_VEHICLE_PLATE_TEXT" and extra.plate then buffer.writestring(args[2],0,extra.plate);return #extra.plate end
    if name=="VISE::_SET_VEHICLE_PLATE_TEXT" and extra.plate then
        extra.plate=buffer.readstring(args[2],0,8):gsub("%z.*$","");return true
    end
    if name=="PED::ADD_RELATIONSHIP_GROUP" then
        if extra.refuseLoyalty then return false end
        buffer.writeu32(args[2],0,args[1]);extra.partyGroup=args[1];return true
    end
    if name=="PED::SET_RELATIONSHIP_BETWEEN_GROUPS" then if args[2]==extra.partyGroup or args[3]==extra.partyGroup then expect(args[1]==2,"owned party uses SDK LIKE relationship, not NONE") end;return end
    if name=="PED::GET_PED_RELATIONSHIP_GROUP_HASH" and args[1]==P then return 0x6F0783F5 end
    local animal=extra.animals[args[1]]
    if animal then
        if name=="ENTITY::DOES_ENTITY_EXIST" or name=="ENTITY::IS_ENTITY_A_PED" then return true end
        if name=="ENTITY::GET_IS_ANIMAL" then return not animal.human end
        if name=="PED::IS_PED_HUMAN" then return animal.human==true end
        if name=="PED::IS_PED_A_PLAYER" or name=="ENTITY::IS_ENTITY_IN_WATER" or name=="PED::IS_PED_IN_GROUP" or name=="PED::IS_PED_IN_ANY_VEHICLE" then return false end
        if name=="PED::_IS_PED_A_COP" then return animal.role=="police" end
        if name=="WEAPON::IS_PED_ARMED" then return animal.role=="police" or animal.role=="military" end
        if name=="ENTITY::GET_ENTITY_HEALTH" or name=="ENTITY::GET_ENTITY_MAX_HEALTH" then return 100 end
        if name=="PED::GET_PED_ACCURACY" then return 20 end
        if name=="ENTITY::GET_ENTITY_MODEL" then return animal.model end
        if name=="ENTITY::GET_ENTITY_COORDS" then return animal.x,animal.y,animal.z end
        if name=="ENTITY::IS_ENTITY_DEAD" then return animal.dead==true end
        if name=="ENTITY::IS_ENTITY_A_MISSION_ENTITY" then return animal.claimed==true end
        if name=="ENTITY::SET_ENTITY_AS_MISSION_ENTITY" then animal.claimed=true;return end
        if name=="ENTITY::GET_ENTITY_CAN_BE_DAMAGED" then
            expect(sig=="h->b","damageable native read signature")
            if extra.refuseDamageRead then return nil end
            return animal.damageable~=false
        end
        if name=="ENTITY::SET_ENTITY_CAN_BE_DAMAGED" then
            expect(sig=="h,b->" and type(args[2])=="boolean" and not animal.human,"damage protection only written to animal")
            if not extra.refuseDamageWrite then animal.damageable=args[2] end
            return
        end
        if name=="ENTITY::SET_ENTITY_HEALTH" then if animal.damageable~=false and not extra.refusePetKill then animal.dead=args[2]==0 end;return end
        if name=="PED::GET_PED_RELATIONSHIP_GROUP_HASH" then return animal.group or (animal.role=="police" and 0xA49E591C or animal.role=="military" and 0xAD7B8C13 or 0x12345678) end
        if name=="PED::SET_PED_RELATIONSHIP_GROUP_HASH" then if not extra.refuseLoyalty and animal.claimed and animal.human then animal.group=args[2] end;return end
        if name=="PED::IS_PED_IN_COMBAT" then return animal.hostile==args[2] end
        if name=="TASK::CLEAR_PED_TASKS" then animal.hostile=nil;return end
        if name=="TASK::TASK_COMBAT_PED" then expect(args[2]~=P and not (extra.animals[args[2]] and extra.animals[args[2]].group==extra.partyGroup),"party must not target player or owned party");return end
        if name=="PED::_GET_BLOCKING_OF_NON_TEMPORARY_EVENTS" then return animal.blocked==true end
        if name=="PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS" then animal.blocked=args[2];return end
        if name=="ENTITY::SET_ENTITY_VISIBLE" or name=="ENTITY::SET_ENTITY_ALPHA" or name=="TASK::CLEAR_PED_TASKS" then return end
        if name=="ENTITY::PLACE_ENTITY_ON_GROUND_PROPERLY" then return true end
        if name=="TASK::TASK_FOLLOW_TO_OFFSET_OF_ENTITY" or name=="TASK::TASK_GO_TO_ENTITY" then extra.followCount+=1;return end
    end
    if name=="ENTITY::SET_PED_AS_NO_LONGER_NEEDED" then
        local h=buffer.readstring(args[1],0,16);if extra.animals[h] then extra.animals[h].claimed=false;extra.releaseCount+=1 end;return
    end
    if name=="PLAYER::GET_PLAYER_WANTED_LEVEL" then return extra.wanted end
    if name=="INTERIOR::GET_INTERIOR_FROM_ENTITY" then return 0 end
    if name=="INTERIOR::IS_VALID_INTERIOR" then return false end
    if name=="ENTITY::GET_IS_ANIMAL" then return false end
    if name=="STREAMING::IS_MODEL_VALID" or name=="STREAMING::IS_MODEL_A_PED" or name=="STREAMING::HAS_MODEL_LOADED" then return extra.models[args[1]]==true end
    if name=="STREAMING::REQUEST_MODEL" or name=="STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED" then return end
    if name=="PATH::GET_APPROX_HEIGHT_FOR_POINT" then if extra.requireFarSpawn and ((args[1]-wx)^2+(args[2]-wy)^2)<16^2 then return wz+100 end;return wz end
    if name=="PATH::_FIND_CLOSEST_NAVMESH_POINT" then return args[1],args[2],args[3] end
    if name=="PATH::IS_POINT_ON_ROAD" then return true end
    if name=="VISE::_CREATE_PED" and extra.models[args[1]] then
        if extra.refuseSpawn then return 0 end
        extra.serial+=1;extra.spawnCount+=1
        local h=string.format("PET%013d",extra.serial)
        extra.animals[h]={model=args[1],x=args[2],y=args[3],z=args[4],claimed=extra.spawnClaimed==true or extra.recruitModels[args[1]]~=nil,human=extra.recruitModels[args[1]]~=nil,role=extra.recruitModels[args[1]]};return 1
    end
    if name=="PED::GET_VEHICLE_PED_IS_USING" and extra.hasCar then return extra.driving and extra.car or nil end
    if name=="PLAYER::GET_PLAYERS_LAST_VEHICLE" and extra.hasCar then return extra.car end
    if args[1]==extra.car and extra.hasCar then
        if name=="ENTITY::DOES_ENTITY_EXIST" or name=="ENTITY::IS_ENTITY_A_VEHICLE" then return true end
        if name=="ENTITY::GET_ENTITY_MODEL" then return extra.carModel end
        if name=="ENTITY::GET_ENTITY_COORDS" then return wx+3,wy,wz end
        if name=="ENTITY::GET_ENTITY_SPEED" then return extra.driving and 20 or 0 end
        if name=="VEHICLE::GET_PED_IN_VEHICLE_SEAT" then return extra.driving and P or nil end
        if name=="VEHICLE::GET_VEHICLE_ENGINE_HEALTH" then return extra.carHealth end
        if name=="VEHICLE::GET_VEHICLE_BODY_HEALTH" then return extra.body end
        if name=="VEHICLE::GET_VEHICLE_PETROL_TANK_HEALTH" then return extra.tank end
        if name=="VEHICLE::GET_VEHICLE_DIRT_LEVEL" then return extra.dirt end
        if name=="VEHICLE::GET_VEHICLE_ESTIMATED_MAX_SPEED" then return 50 end
        if name=="VEHICLE::GET_VEHICLE_TYRES_CAN_BURST" then return extra.tyres end
        if name=="VEHICLE::GET_IS_VEHICLE_ENGINE_RUNNING" then return extra.running end
        if name=="VEHICLE::GET_VEHICLE_DOOR_LOCK_STATUS" then return extra.locked end
        if name=="VEHICLE::SET_VEHICLE_FIXED" then extra.carHealth=1;extra.body=1;extra.tank=1;return end
        if name=="VEHICLE::SET_VEHICLE_ENGINE_HEALTH" then extra.carHealth=args[2];return end
        if name=="VEHICLE::SET_VEHICLE_BODY_HEALTH" then extra.body=args[2];return end
        if name=="VEHICLE::SET_VEHICLE_PETROL_TANK_HEALTH" then extra.tank=args[2];return end
        if name=="VEHICLE::SET_VEHICLE_DIRT_LEVEL" then extra.dirt=args[2];return end
        if name=="VEHICLE::SET_VEHICLE_TYRES_CAN_BURST" then extra.tyres=args[2];return end
        if name=="VEHICLE::SET_VEHICLE_DOORS_LOCKED" then extra.locked=args[2];return end
        if name=="VEHICLE::SET_VEHICLE_ENGINE_ON" then extra.running=args[2];return end
    end
    if name=="VEHICLE::IS_THIS_MODEL_A_CAR" then return args[1]==extra.carModel end
    if name=="VEHICLE::_GET_VEHICLE_YEAR_FROM_MODEL" then return 2023 end
    if name=="PLAYER::PLAYER_PED_ID" then return P end
    if name=="PLAYER::GET_ENTITY_PLAYER_IS_FREE_AIMING_AT" and tradeActive then buffer.writestring(args[2],0,tradePed); return true end
    if name=="ENTITY::IS_ENTITY_A_PED" then return args[1]==tradePed or args[1]==xpTarget end
    if name=="PED::_IS_PED_A_COP" then return tradeCop end
    if name=="PED::IS_PED_HUMAN" then return true end
    if name=="PED::IS_PED_IN_COMBAT" then return extra.lootEnemy==true and args[1]==xpTarget and args[2]==P end
    if name=="PED::GET_RELATIONSHIP_BETWEEN_PEDS" then local a,b=extra.animals[args[1]],extra.animals[args[2]];if extra.partyGroup and ((a and a.group==extra.partyGroup) or (b and b.group==extra.partyGroup)) then return 2 end;return 0 end
    if name=="VISE::_GIVE_ITEM_TO_PED" and extra.shopGrant then
        expect(args[3]==1 and args[4]==2,"shop uses verified loot delivery mode")
        extra.shopGrants=(extra.shopGrants or 0)+1
        if extra.shopGrant=="refuse" then return 0 end
        if extra.shopGrant=="deliver" then owned[args[2]]=true;return 1 end
        return 1
    end
    if name=="FIRE::IS_ENTITY_ON_FIRE" then return false end
    if name=="VISE::_GIVE_ITEM_TO_PED" and extra.lootRegistry and extra.lootRegistry[args[2]] then owned[args[2]]=true;extra.lootGrants=(extra.lootGrants or 0)+1;return 1 end
    if name=="PED::IS_PED_A_PLAYER" then return args[1]==P end
    if name=="PLAYER::PLAYER_ID" then return "0x0000000000000000" end
    if name=="PLAYER::_SET_EXPLOSIVE_AMMO_CHEAT" then expect(args[1]==0,"player ID correct"); explosive=args[2]; return end
    if name=="PED::_SET_DAMAGE_MODIFIER_FOR_WEAPON" then damageMods[args[2]]=args[3]; return end
    if name=="MISC::_GET_SCRIPT_TIME_SCALE" then return timeScale end
    if name=="MISC::SET_TIME_SCALE" then timeScale=args[1]; return end
    if name=="ENTITY::GET_ENTITY_ALPHA" then return alpha end
    if name=="ENTITY::SET_ENTITY_ALPHA" then alpha=args[2]; return end
    if name=="PLAYER::SET_EVERYONE_IGNORE_PLAYER" then npcIgnore=args[2]; return end
    if name=="WEAPON::_GET_PROJECTILE_LAUNCHED_BY_PED" then return projectile end
    if name=="PED::IS_PED_SHOOTING" then return projectileShot end
    if name=="ENTITY::DOES_ENTITY_EXIST" then return args[1]==P or (xpActive and args[1]==xpTarget) or (args[1]==Trunk and trunkStored) or (args[1]==projectile and projectileAlive) end
    if name=="FIRE::ADD_EXPLOSION" then if args[4]==2 then fires+=1 else extraBlasts+=1 end; return end
    if name=="FIRE::START_SCRIPT_FIRE" then shocks+=1; return 1 end
    if name=="MISC::FORCE_LIGHTNING_FLASH" then return end
    if name=="CAMERA::GET_GAMEPLAY_CAM_COORD" then return wx,wy,wz+1 end
    if name=="FIRE::IS_EXPLOSION_IN_SPHERE" then return confirmedDetonation end
    if name=="FIRE::ADD_OWNED_EXPLOSION" then
        if args[5]==33 then shocks+=1; return elseif args[5]==2 then fires+=1; return end
        expect(args[1]==P and confirmedDetonation,"only confirmed player rocket amplified")
        extraBlasts+=1; return
    end
    if name=="PLAYER::_GET_PLAYER_CHARACTER_HASH" then return charId end
    if name=="ENTITY::IS_ENTITY_DEAD" then return args[1]==xpTarget and xpDead or false end
    if name=="PED::IS_PED_IN_ANY_VEHICLE" then return inVehicle end
    if name=="CAMERA::IS_SCREEN_FADED_IN" then return true end
    if name=="ANIMSCENE::_IS_CUTSCENE_PLAYING" then return extra.cutscene==true end
    if name=="WEAPON::HAS_PED_GOT_WEAPON" then return owned[args[2]]==true end
    if name=="WEAPON::IS_PED_CARRYING_WEAPON" then return owned[args[2]]==true and not storedWeapons[args[2]] end
    if name=="WEAPON::GET_CURRENT_PED_WEAPON" then buffer.writeu32(args[2],0,equipped); return true end
    if name=="WEAPON::_GET_WIELDED_PED_WEAPON" then return wieldedOverride or equipped end
    if name=="WEAPON::GET_SELECTED_PED_WEAPON" then return selectedOverride or equipped end
    if name=="WEAPON::IS_WEAPON_VALID" then return true end
    if name=="WEAPON::GET_WEAPONTYPE_GROUP" then
        if args[1]==uniqueHash then local h=j("GROUP_RIFLE"); return h>=2147483648 and h-4294967296 or h end
        return 0
    end
    if name=="WEAPON::GET_PED_AMMO_TYPE_FROM_WEAPON" then return extra.ammoFamilies and extra.ammoFamilies[args[2]] or 999 end
    if name=="WEAPON::_GET_CURRENT_AMMO_TYPE_FROM_GUID" then return extra.guidAmmoType or 0 end
    if name=="WEAPON::GET_PED_AMMO_BY_TYPE" then
        if extra.nativeAmmoTypes then return extra.nativeAmmoTypes[args[2]] or 0 end
        return nativeAmmo
    end
    if name=="WEAPON::GET_MAX_AMMO_BY_TYPE" then
        if extra.ammoByTypeUnavailable then return false end
        buffer.writei32(args[2],0,extra.ammoCaps and extra.ammoCaps[args[3]] or 100);return true
    end
    if name=="WEAPON::GET_MAX_AMMO" then
        extra.ammoCapacityFallback=(extra.ammoCapacityFallback or 0)+1
        expect((owned[args[3]] and not storedWeapons[args[3]]) or (args[3]==drawnAlias and equipped==drawnAlias),"weapon capacity requires a carried owned weapon")
        if extra.ammoWeaponUnavailable then return false end
        buffer.writei32(args[2],0,extra.ammoWeaponCaps and extra.ammoWeaponCaps[args[3]] or 100);return true
    end
    if name=="WEAPON::GET_MAX_AMMO_IN_CLIP" then return extra.clipCaps and extra.clipCaps[args[2]] or 0 end
    if name=="WEAPON::SET_PED_AMMO_BY_TYPE" then
        if extra.ignoreStoreWrite then return end
        ammoWrites+=1;pendingAmmoHash=args[2]
        local old=extra.nativeAmmoTypes and (extra.nativeAmmoTypes[args[2]] or 0) or nativeAmmo
        pendingAmmo=extra.partialAmmo and math.floor((old+args[3])/2) or args[3];ammoDelay=3
        extra.ammoRequests=extra.ammoRequests or {};table.insert(extra.ammoRequests,{hash=args[2],target=args[3]})
        return
    end
    if name=="MISC::_FORCE_LIGHTNING_STRIKE_AT_COORDS" then strikes+=1; return end
    if name=="WEAPON::GET_PED_LAST_WEAPON_IMPACT_COORD" then
        if not shotImpact then return false end
        for i=1,3 do buffer.writef32(args[2],(i-1)*4,shotImpact[i]) end; return true
    end
    if name=="PLAYER::GET_PLAYERS_LAST_VEHICLE" then return trunkStored and Trunk or nil end
    if name=="INVENTORY::_INVENTORY_GET_INVENTORY_ID_FROM_VEHICLE" then return 2 end
    if name=="ENTITY::GET_ENTITY_COLLISION_DISABLED" then return not collision end
    if name=="ENTITY::SET_ENTITY_COLLISION" then collision=args[2]; return end
    if name=="ENTITY::FREEZE_ENTITY_POSITION" then frozen=args[2]; return end
    if name=="PED::SET_PED_CAN_RAGDOLL" then ragdoll=args[2]; return end
    if name=="SHAPETEST::START_SHAPE_TEST_CAPSULE" then expect((args[7]==0.5 or args[7]==0.08 or args[7]==0.3) and args[9]==P,"collision probe ignores own ped"); sweepCount+=1; return sweepCount end
    if name=="SHAPETEST::GET_SHAPE_TEST_RESULT" then
        if sweepPending then return 1 end
        if shotImpact then
            buffer.writei32(args[2],0,1)
            for i=1,3 do buffer.writef32(args[3],(i-1)*4,shotImpact[i]) end
        else buffer.writei32(args[2],0,sweepBlocked and 1 or 0) end
        return 2
    end
    if name=="ENTITY::SET_ENTITY_COORDS_NO_OFFSET" then wx,wy,wz=args[2],args[3],args[4]; return end
    if name=="STREAMING::REQUEST_COLLISION_AT_COORD" then return end
    if name=="MISC::GET_GROUND_Z_AND_NORMAL_FOR_3D_COORD" then buffer.writef32(args[4],0,wz-height); return true end
    if name=="ENTITY::SET_ENTITY_HAS_GRAVITY" then gravity=args[2]; return end
    if name=="ENTITY::SET_ENTITY_VELOCITY" then vx,vy,vz=args[2],args[3],args[4]; return end
    if name=="ENTITY::GET_ENTITY_VELOCITY" then return vx,vy,vz end
    if name=="ENTITY::GET_ENTITY_HEIGHT_ABOVE_GROUND" then return height end
    if name=="ENTITY::IS_ENTITY_IN_AIR" then return airborne end
    if name=="PED::IS_PED_ON_FOOT" then return true end
    if name=="PED::IS_PED_SWIMMING" then return swimming end
    if name=="PED::IS_PED_FALLING" then return falling end
    if name=="PED::IS_PED_CLIMBING" then return climbing end
    if name=="PED::IS_PED_RAGDOLL" then return false end
    if name=="PED::IS_PED_JUMPING" then return jumping end
    if name=="CAMERA::GET_GAMEPLAY_CAM_ROT" then return 0,0,0 end
    if name=="PED::_SET_TOTAL_PED_DAMAGE_MODIFIER" then incoming=args[2]; return end
    if name=="PED::_GET_DAMAGE_MODIFIER_FOR_DAMAGE_TYPE" then expect(args[2]==2,"melee type only"); return meleeMod end
    if name=="PED::_SET_DAMAGE_MODIFIER_FOR_DAMAGE_TYPE" then expect(args[2]==2,"melee type only"); meleeMod=args[3]; return end
    if name=="ENTITY::GET_ENTITY_COORDS" then if args[1]==tradePed then return wx,wy+2,wz end; if args[1]==projectile then return wx+20,wy,wz end; return wx,wy,wz end
    if name=="INVENTORY::_INVENTORY_GET_INVENTORY_ID_FROM_PED" then return nativeInventoryAvailable and -1073741822 or -1 end
    if name=="INVENTORY::_INVENTORY_GET_INVENTORY_OF_CHARACTER" then return -1073741822 end
    if name=="INVENTORY::_INVENTORY_FIND_GUID_FROM_ITEMID" then
        expect(sig=="i32,i32->h" and args[1]==-1073741822,"GUID lookup uses verified signed native ABI")
        local h=args[2]%4294967296
        if h==storedGUIDHash then
            if directGuidMode=="script" then return weaponGuid end
            if directGuidMode=="raw" then return "45670123CDEF89AB" end
        end
        return string.rep(string.char(0),16)
    end
    if name=="INVENTORY::INVENTORY_GET_INVENTORY_ITEM" then
        if args[1]~=-1073741822 or not storedGUIDHash then return false end
        local g=buffer.readstring(args[2],0,16)
        if g==weaponGuid then
            buffer.writestring(args[3],0,weaponGuid); buffer.writeu32(args[3],0x10,storedGUIDHash); buffer.writestring(args[3],0x14,lockerGuid); buffer.writeu32(args[3],0x24,actualSlot); return true
        elseif g==rootGuid then
            buffer.writestring(args[3],0,rootGuid); buffer.writeu32(args[3],0x10,123); buffer.writeu32(args[3],0x38,1); return true
        elseif g==lockerGuid then
            buffer.writestring(args[3],0,lockerGuid); buffer.writeu32(args[3],0x10,actualSlot==0x7A78C04D and 0x7A2BBA25 or 456); buffer.writeu32(args[3],0x38,1); return true
        end
        return false
    end
    if name=="INVENTORY::_INVENTORY_FIND_GUID_AT_SLOT" then
        expect(sig=="i32,i32,buf->b" and args[2]>=0 and args[2]<=12,"root slot read ABI and bounds")
        if storedGUIDHash and args[2]==4 then buffer.writestring(args[3],0,rootGuid); return true end
        return false
    end
    if name=="INVENTORY::_INVENTORY_GET_INVENTORY_ITEM_CHILD" then
        treeReads+=1; expect(args[3]==0,"read actual child index")
        local g=buffer.readstring(args[2],0,16)
        if g==rootGuid then
            buffer.writestring(args[4],0,lockerGuid); buffer.writeu32(args[4],0x10,actualSlot==0x7A78C04D and 0x7A2BBA25 or 456); buffer.writeu32(args[4],0x38,1); return true
        elseif g==lockerGuid then
            buffer.writestring(args[4],0,weaponGuid); buffer.writeu32(args[4],0x10,storedGUIDHash); buffer.writestring(args[4],0x14,lockerGuid); buffer.writeu32(args[4],0x24,actualSlot); return true
        end
        return false
    end
    if name=="WEAPON::_GET_PED_HAS_SPACE_FOR_WEAPON_GUID" then return spaceAvailable end
    if name=="WEAPON::_CAN_PED_EQUIP_WEAPON_GUID" then return true end
    if name=="WEAPON::_HAS_WEAPON_OBJECT_FOR_GUID" then return storedGUIDHash~=nil and owned[storedGUIDHash]==true end
    if name=="WEAPON::_GET_WEAPONTYPE_OF_PED_WEAPON_GUID" then local h=drawnAlias or storedGUIDHash or 0; return h>=2147483648 and h-4294967296 or h end
    if name=="WEAPON::_GET_CURRENT_PED_WEAPON_GUID" then
        if equipped~=0 and (equipped==storedGUIDHash or equipped==drawnAlias) then buffer.writestring(args[2],0,weaponGuid); return true end
        return false
    end
    if name=="WEAPON::_IS_PED_HOLDING_WEAPON_AT_ATTACH_POINT" then return equipped~=0 end
    if name=="WEAPON::_TOGGLE_PED_WEAPON_BY_GUID" then
        expect(buffer.readstring(args[2],0,16)==weaponGuid,"toggle verified GUID only")
        toggleCount+=1
        if directToggleUnlock and storedWeapons[storedGUIDHash] and not equipRefused then
            storedWeapons[storedGUIDHash]=nil; owned[storedGUIDHash]=true
        end
        if owned[storedGUIDHash] and not storedWeapons[storedGUIDHash] and not equipRefused then requestedEquip=drawnAlias or storedGUIDHash; equipDelay=3 end
        return
    end
    if name=="INVENTORY::_INVENTORY_EQUIP_ITEM_WITH_GUID" then
        expect(args[1]==-1073741822 and buffer.readstring(args[2],0,16)==weaponGuid and args[3]==true and (args[4]==0 or args[4]==actualSlot),"equip only actual owned GUID and actual source slot")
        inventoryEquip+=1; table.insert(slotRequests,args[4])
        if refuseInventoryEquip or (requireInventorySlot and args[4]~=actualSlot) then return 0x2E0000 end
        pendingInventory=4; pendingWeaponHash=storedGUIDHash
        return 1
    end
    if name=="WEAPON::SET_CURRENT_PED_WEAPON_BY_GUID" then
        expect(buffer.readstring(args[2],0,16)==weaponGuid and (args[7]==0 or args[7]==4),"GUID request preserves existing instance")
        nativeGuidEquip+=1
        if directDrawMode==args[7] and storedWeapons[storedGUIDHash] and not equipRefused then
            storedWeapons[storedGUIDHash]=nil; owned[storedGUIDHash]=true
        end
        if owned[storedGUIDHash] and not storedWeapons[storedGUIDHash] and not equipRefused and not forceToggleOnly then requestedEquip=drawnAlias or storedGUIDHash; equipDelay=3 end
        return
    end
    if name=="INVENTORY::_INVENTORY_GET_ITEM_QUANTITY_WITH_ITEMID" then
        if args[1]==-1073741822 and storedGUIDHash==args[2] then return "0x0000000000000001" end
        local n=args[1]==2 and args[2]==W and 1 or args[2]==j("consumable_pocket_pills_001") and medOwned or 0
        return string.format("0x%016X",n)
    end
    if name=="ENTITY::GET_ENTITY_HEALTH" then return args[1]==xpTarget and xpHP or hp end
    if name=="MISC::GET_GAME_TIMER" then return simulatedTimer end
    if name=="PED::GET_PED_TIME_OF_DEATH" then return simulatedTimer end
    if name=="ENTITY::GET_LAST_ENTITY_TO_DAMAGE_ENTITY" or name=="PED::GET_PED_SOURCE_OF_DEATH" then return xpSource end
    if name=="PED::GET_VEHICLE_PED_IS_USING" then return driven end
    if name=="VEHICLE::GET_PED_IN_VEHICLE_SEAT" then return driven and P or nil end
    if name=="PLAYER::_GET_STORY_CHARACTER_TEMPERAMENT_VALUE" then return -85 end
    if name=="PLAYER::_GET_STORY_CHARACTER_TEMPERAMENT_LEVEL" then return extra.profileLevel or 2 end
    if name=="PLAYER::_GET_STORY_CHARACTER_TEMPERAMENT_CONDITION" then return extra.profileCondition or 3 end
    if name=="PED::_GET_PED_HEIGHT" then return 1.86 end
    if name=="ATTRIBUTE::GET_ATTRIBUTE_RANK" then return attrLive[args[2]] end
    if name=="ATTRIBUTE::SET_ATTRIBUTE_BASE_RANK" then
        expect(args[2]==29 or args[2]==31,"only verified muscle/max stamina rank writes")
        expect(args[3]<= (args[2]==29 and 100 or 1000),"native rank bounds")
        if not refuseRanks then attrLive[args[2]]=args[3] end; return
    end
    if name=="PED::GET_PED_MAX_HEALTH" then return maxHpLive end
    if name=="PED::SET_PED_MAX_HEALTH" then expect(args[2]<=1000 and args[2]>0,"native max health cap"); if not refuseRanks then maxHpLive=args[2] end; return end
    if name=="PED::_GET_PED_STAMINA" then return 76.5 end
    if name=="PED::_GET_PED_MAX_STAMINA" then return attrLive[31] end
    if name=="PED::_GET_STAMINA_DEPLETION_MULTIPLIER" then return staminaUse end
    if name=="PED::_SET_STAMINA_DEPLETION_MULTIPLIER" then staminaUse=args[2]; return end
    if name=="PLAYER::_SET_PLAYER_SHOT_INACCURACY_MODIFIER" then expect(args[1]==0,"local player shot ID"); shotSpread=args[2]; return end
    if name=="PLAYER::SET_PLAYER_NOISE_MULTIPLIER" then expect(args[1]==0,"local player noise ID"); noiseMult=args[2]; return end
    if name=="VEHICLE::SET_VEHICLE_CHEAT_POWER_INCREASE" then expect(args[1]==Trunk or (extra.hasCar and args[1]==extra.car),"verified driven vehicle"); driveTorque=args[2]; return end
    if name=="PLAYER::IS_SPECIAL_ABILITY_ENABLED" then return focusUnlocked end
    if name=="PLAYER::IS_SPECIAL_ABILITY_ACTIVE" then return focusActive end
    if name=="PLAYER::_GET_PLAYER_SPECIAL_ABILITY_METER" then return focusMeter end
    if name=="PLAYER::_CHANGE_PED_SPECIAL_ABILITY_METER" then expect(args[2]==0 and args[3]>=0 and args[4]==true and args[5]==false,"verified focus charge ABI"); focusMeter=math.min(100,focusMeter+args[3]); return end
    if name=="STATS::STAT_ID_IS_VALID" then return true end
    if name=="STATS::STAT_ID_GET_INT" then buffer.writei32(args[2],0,1); return true end
    if name=="ENTITY::GET_ENTITY_MAX_HEALTH" then return maxHpLive end
    if name=="ENTITY::SET_ENTITY_HEALTH" then hp=args[2]; return end
    if name=="VISE::_ADD_CASH" then if args[1]==0x545AA73A then bank=math.max(0,bank+args[2]); return bank end; expect(args[1]==0x96F2DE61,"known currency bucket"); wallet=math.max(0,wallet+args[2]); return wallet end
    if name=="PED::_GET_PED_TOTAL_ARMOUR" then return 25 end
    if name=="WEAPON::SET_CURRENT_PED_WEAPON" then
        nativeEquip+=1
        if bridgeAliasOnly and args[2]==storedGUIDHash then return end
        if not equipRefused and not forceToggleOnly and (not expectMode or expectMode==args[7]) and not storedWeapons[args[2]] then
            requestedEquip=args[2]; equipDelay=3
        end
        return
    end
    if name=="PAD::IS_CONTROL_PRESSED" then if args[2]==j("INPUT_PHONE") then return extra.phonePressed==true end;return keys.WHEEL==true end
    if name=="PAD::DISABLE_CONTROL_ACTION" then controlCalls+=1; if extra.observedBlocks then extra.observedBlocks[args[2]]=true end; return end
    if name=="ITEMDATABASE::ITEMDATABASE_FILLOUT_ITEM_INFO" then buffer.writeu32(args[2],0x18,(extra.garmentKits and extra.garmentKits[args[1]]) or args[1]); return true end
    if name=="MISC::_REQUEST_OUTFIT_COLLECTION" then
        nextCollection+=1; current[nextCollection]={}; return nextCollection
    end
    if name=="MISC::_COPY_PED_OUTFIT_TO_COLLECTION" then current[args[2]]=table.clone(worn); return true end
    if name=="VISE::_GET_OUTFIT_COLLECTION_ITEM" then return current[args[1]][args[2]+1] or "0x0000000000000000" end
    if name=="MISC::_REMOVE_OUTFIT_COLLECTION_ITEM" then
        local a=current[args[1]]
        for i,v in ipairs(a) do
            if tonumber(string.sub(v,11),16)==args[2] then table.remove(a,i); return true end
        end
        return false
    end
    if name=="MISC::_INSERT_OUTFIT_COLLECTION_ITEM" then table.insert(current[args[1]],args[2]); return true end
    if name=="VISE::_LOAD_OUTFIT_COLLECTION" then expectedCollection=args[1]; return allowLoad end
    if name=="MISC::_GET_APPEARANCE_OF_OUTFIT_COLLECTION" then return R end
    if name=="MISC::_HAS_OUTFIT_REQUEST_LOADED" then return true end
    if name=="INVENTORY::_APPLY_INVENTORY_ITEM_TO_PED" then
        if acceptChange then worn=table.clone(current[expectedCollection]); applyCount+=1 end
        return acceptChange
    end
    if name=="MISC::_RELEASE_OUTFIT_COLLECTION" then
        expect(current[args[1]]~=nil,"double release or unknown collection")
        current[args[1]]=nil; releases+=1; return
    end
    error("Unexpected native: "..name.." "..sig)
end
local fake={}
fake.time={clock=function() return simulatedTimer/1000 end}
fake.native=native
fake.joaat=j
fake.mm3_64=hashModel
fake.story={is_mission_active=function() return mission end}
fake.weapon={is_available=function() return true end,catalog=function()
    return {available=true,weapons={{hash=utilityHash,group="GROUP_PHONE"},{hash=uniqueHash,group="UNKNOWN"},{hash=0x12AA9988,group="GROUP_THROWN"}}}
end}
fake.wardrobe={
    count=function() return #wardrobe end,
    get=function(_,i) return wardrobe[i+1] end
}
fake.storage={
    get=function(k) return stored[k] end,
    set=function(k,v) if rejectUpgradeSave and type(v)=="string" and v:find("FIELDKIT_BACKPACK_",1,true) then return false end; stored[k]=type(v)=="table" and table.clone(v) or v; return true end
}
fake.input={
    just_pressed=function(k) return keys[k]==true end,
    is_down=function(k) return keys[k]==true end,
    pad_axis=function(k) return 0 end,
    pad_just_pressed=function(k) return pads[k]==true end,
    pad_is_down=function(k) return pads[k]==true end
}
fake.ui={
    available=function() return true end,
    on_hud=function(f) hudfn=f end,
    on_menu=function(f) menufn=f end,
    draw_rect=function(...) if captureDraws then table.insert(drawOps,{"R",...}) end end,
    draw_line=function(...) if captureDraws then table.insert(drawOps,{"L",...}) end end,
    draw_image=function(path,...) if captureDraws then table.insert(drawOps,{"I",path,...}) end; expect(string.find(path,"fieldkit_assets/items/",1,true)~=nil or string.find(path,"fieldkit_assets/talents/",1,true)~=nil or string.find(path,"fieldkit_assets/pets/",1,true)~=nil or string.find(path,"fieldkit_assets/garage/",1,true)~=nil or string.find(path,"fieldkit_assets/loading/",1,true)~=nil or string.find(path,"fieldkit_assets/cards/",1,true)~=nil or string.find(path,"fieldkit_assets/artifacts/",1,true)~=nil or string.find(path,"fieldkit_assets/medical/",1,true)~=nil or string.find(path,"fieldkit_assets/bodycam/",1,true)~=nil or string.find(path,"fieldkit_assets/intel/",1,true)~=nil or string.find(path,"fieldkit_assets/settlement/",1,true)~=nil or path:match("^fieldkit_assets/fonts/locale_ko_%d+%.png$")~=nil or path:match("^fieldkit_assets/fonts/garage230_[2-9]_%d+%.png$")~=nil,"original item/talent/companion art"); drawnImages+=1; return true end,
    draw_text_px=function(x,y,str,...) table.insert(drawn,str); if captureDraws then table.insert(drawOps,{"T",x,y,str,...}) end; return true end,
    viewport_size=function() return viewportW,viewportH end,
    window=function(_,f) f() end,
    text=function(s) table.insert(drawn,s) end,
    separator=function() end,
    checkbox=function(_,v) return v,false end
}
fake.gameui={
    available=function() return true end,
    picture_load=function(path) expect(path=="fieldkit_assets/fieldkit_lab.png","app icon asset"); pictureCount+=1; if noIcon then return false,"not_supported" end; return "0x0000000000000010" end,
    phone={
        is_open=function() return phoneOpen end,
        app_add=function(name,label,icon) expect(name=="fieldkit_lab" and label=="FieldKit Lab" and (noIcon or icon~=nil),"phone tile"); tile=20; return tile end,
        app_remove=function(id) expect(id==20,"remove tile"); tile=0; tileRemovals+=1; return true end,
        app_poll=function(id) if tileMissing then tileMissing=false; tile=0; return false,"not_found" end; if pendingApp then pendingApp=false; return id end return 0 end,
        overlay_set=function(id,active,label) expect(id==20,"phone overlay token"); if active and foreignOverlay then return false,"busy" end; overlay=active; return true end,
        screen_state=function() return {home_active=phoneOpen,home_fill_active=false,native_overlay_busy=overlay or foreignOverlay,overlay_token=foreignOverlay and 77 or overlay and 20 or 0,home_fill_generation=gridGen,home_clear_generation=gridGen} end,
        screen_rect=function() return 0.775,0.445,0.175,0.485 end
    },
    save_get=function(key) if not storyAvailable then return false,"unavailable" end; return storyGen,storyBlobs[key] end,
    save_set=function(key,gen,payload) if not storyAvailable or gen~=storyGen or (rejectProgressSave and key:find("fieldkit.progress.",1,true)) or (rejectBankPackSave and key:find("fieldkit.pack.",1,true)) or (extra.rejectPetSave and key:find("fieldkit.pets.",1,true)) then return false,"not_found" end; storyBlobs[key]=payload; return true end,
    settings={
    section_add=function(name) expect(name=="FieldKit","section name"); return 1 end,
    row_add=function(id,label,kind,value,callback) expect(id==1 and kind=="bool","settings contract")
        table.insert(options,callback); rowByName[label]=callback; return #options+1 end,
    row_remove=function() return true end,
    section_remove=function() return true end,
}}
fake.events={on=function(name,fn) eventCallbacks[name]=fn; return 1 end,emit=function(name,payload)
    table.insert(eventsEmitted,name)
    if name=="fieldkit.pause.snapshot" then extra.pauseSnapshot=payload end
    if name=="fieldkit.progress.scan" and next(extra.animals)~=nil and eventCallbacks["fieldkit.progress.peds"] then
        local function hex(h)return (h:gsub(".",function(c)return string.format("%02X",string.byte(c))end)) end
        local a={};for h in pairs(extra.animals) do a[#a+1]=hex(h) end
        eventCallbacks["fieldkit.progress.peds"]({player=hex(P),peds=a})
    elseif name=="fieldkit.progress.scan" and extra.testAnimals and eventCallbacks["fieldkit.progress.peds"] then
        eventCallbacks["fieldkit.progress.peds"]({player=string.rep("50",16),peds={}})
    elseif name=="fieldkit.response.scan" and extra.testAnimals and eventCallbacks["fieldkit.response.vehicles"] then
        eventCallbacks["fieldkit.response.vehicles"]({player=string.rep("50",16),vehicles={}})
    elseif name=="fieldkit.locker.take" then
        bridgeTakes+=1
        expect(type(payload)=="table" and #payload.data==88 and payload.data:sub(-16)==string.format("%08X%08X",0xC0000002,storedGUIDHash),"bridge token selects exact signed inventory and existing item")
        if bridgeMode=="accept" then
            pendingInventory=4; pendingWeaponHash=storedGUIDHash
            eventCallbacks["fieldkit.locker.result"]({data=payload.data,accepted=true,reason="storage_transaction_accepted"})
        elseif bridgeMode=="refuse" then
            eventCallbacks["fieldkit.locker.result"]({data=payload.data,accepted=false,reason="storage_transaction_refused"})
        end
    elseif name=="fieldkit.locker.cancel" then bridgeCancels+=1 end
    return 0
end}
fake.log=function(s) table.insert(log,s) end
fake.on_tick=function(f) tickfn=f end
fake.on_unload=function(f) unloadfn=f end
local function reload()
    local runner=assert(loadstring(SOURCES.main,"fieldkit_inventory"))
    local env=setmetatable({vise=fake,require=mod},{__index=getfenv()})
    setfenv(runner,env)
    runner()
end
reload()
local function step(key,pad)
    keys={}; pads={}
    if key then keys[key]=true end
    if type(pad)=="table" then for _,button in ipairs(pad) do pads[button]=true end elseif pad then pads[pad]=true end
    if ammoDelay>0 then ammoDelay-=1; if ammoDelay==0 then if extra.nativeAmmoTypes then extra.nativeAmmoTypes[pendingAmmoHash]=pendingAmmo else nativeAmmo=pendingAmmo end;pendingAmmo=nil;pendingAmmoHash=nil end end
    if pendingInventory>0 then
        pendingInventory-=1
        if pendingInventory==0 then storedWeapons[pendingWeaponHash]=nil; owned[pendingWeaponHash]=true; pendingWeaponHash=nil end
    end
    if equipDelay>0 then equipDelay-=1; if equipDelay==0 then equipped=requestedEquip; requestedEquip=nil end end
    simulatedTimer+=100
    tickfn(0.1)
    drawn={}; hudfn()
end
local function has(s)
    for _,v in ipairs(drawn) do if string.find(v,s,1,true) then return true end end
    return false
end
for i=1,25 do step() end
expect(controlCalls==0,"disabled mod must not suppress native wheel")
expect(stored.settings_v1.bindPads.inventory=="LB+Y" and stored.settings_v1.physicalWheel==false,"existing controller shortcut migrates once")
expect(tile==20,"phone tile registered even when disabled")
phoneOpen=true; pendingApp=true; step("ENTER")
expect(overlay and has("FIELDKIT SETTINGS"),"disabled phone tile opens settings")
step("ESCAPE"); phoneOpen=false
expect(not overlay,"disabled phone overlay released")
expect(rowByName["Enable FieldKit inventory"]~=nil,"native settings registration")
rowByName["Enable FieldKit inventory"](true)
for i=1,35 do step() end
expect(controlCalls>0,"enabled replacement suppresses stock action when ready")
step("F6")
for i=1,4 do step() end
expect(has("CONTROL CENTER") and has("Close FieldKit"),"F6 settings fallback")
step("ESCAPE"); step()
for _,event in ipairs({"open","closed","registered","edit"}) do
    expect(eventCallbacks["fieldkit.pause."..event]==nil,"retired pause callback "..event)
end
expect(not table.find(eventsEmitted,"fieldkit.pause.ready") and not table.find(eventsEmitted,"fieldkit.pause.snapshot"),"retired pause bridge emits no events")
phoneOpen=true; foreignOverlay=true; pendingApp=true; step("ENTER")
expect(not overlay,"does not claim another mod's phone overlay")
foreignOverlay=false; pendingApp=true; step("ENTER")
expect(overlay and has("FIELDKIT LAB"),"own tile launches with lifecycle")
gridGen+=1; step()
expect(not overlay and not has("FIELDKIT LAB"),"grid-generation change releases Lab")
phoneOpen=false
tileMissing=true; step(); step(); expect(tile==20,"missing tile re-registers")
step("I")
expect(has("FIELDKIT") and has("LIVE INVENTORY"),"inventory opens")
expect(drawnImages>0,"inventory uses original category thumbnails")
expect(has("25"),"live armor read")
expect(has("32"),"live ammo read")
step("ENTER")
expect(nativeEquip==0 and equipped~=W,"no equip submitted in the blocked menu frame")
expect(has("LIVE INVENTORY"),"weapon selection keeps overlay open")
step()
expect(nativeEquip==1 and equipped~=W,"native equip request deferred; not yet in hand")
for i=1,7 do step() end
expect(equipped==W,"actual equipped weapon confirmed after delay")
expect(nativeEquip==1,"no retries after confirmed in-hand weapon")
step("I"); expect(not has("LIVE INVENTORY"),"close after confirmed draw")
print("PASS host simulation: native settings, disabled registration, pause events, phone lifecycle, B, thumbnails, armor & ammo, deferred weapon equip")
-- 0.9.1d: user reported tree GUID found, space/canEquip=true, but generic
-- INVENTORY equip slot zero returned 0. Direct mode 4 must not be gated on it.
storedGUIDHash=W; storedWeapons[W]=true; owned[W]=nil; equipped=0
refuseInventoryEquip=true; directDrawMode=4
for i=1,20 do step() end
step("I"); expect(has("STORED"),"stored weapon visible in inventory")
step("ENTER"); local callsBefore=controlCalls
for i=1,6 do step() end
expect(treeReads>=2 and inventoryEquip==0 and nativeGuidEquip==1,"nested tree resolves existing GUID and tries native weapon draw first")
expect(controlCalls>callsBefore,"equip transaction keeps overlay controls protected")
for i=1,25 do step() end
expect(equipped==W and inventoryEquip==0 and toggleCount==0 and nativeGuidEquip==1,"locker drawn with direct GUID even when generic inventory rejects")
expect(owned[W] and not storedWeapons[W],"actual game-owned instance becomes carried")
step("I"); expect(not has("LIVE INVENTORY"),"close after locker draw")
print("PASS 0.9.1d: reported zero generic equip is bypassed by direct slot-safe GUID draw")
-- Mode 4 may refuse while a native GUID toggle succeeds; the returned
-- direct GUID is in raw DWORD order and needs correction.
storedWeapons[W]=true; owned[W]=nil; equipped=0; directGuidMode="raw"
directDrawMode=nil; directToggleUnlock=true; forceToggleOnly=true
local oldTree=treeReads
local oldToggle=toggleCount
for i=1,20 do step() end
step("I"); step("ENTER"); for i=1,35 do step() end; expect(has("LIVE INVENTORY"),"equip leaves inventory visible"); step("I")
expect(equipped==W and treeReads==oldTree and inventoryEquip==0 and toggleCount==oldToggle+1,"native return order corrected and direct toggle unlocks without generic request")
print("PASS 0.9.1d: alternate direct GUID toggle and native DWORD order")
-- Another weapon may require mode 0 and return a different live type hash.
storedWeapons[W]=true; owned[W]=nil; equipped=0; directToggleUnlock=false; forceToggleOnly=false; directDrawMode=0; drawnAlias=0xA0DE1122
local logBefore=#log
for i=1,20 do step() end
step("I"); step("ENTER"); for i=1,40 do step() end; expect(has("LIVE INVENTORY"),"equip leaves inventory visible"); step("I")
expect(equipped==drawnAlias and inventoryEquip==0,"alternate mode 0 resolves existing instance")
local aliasConfirmed=false
for i=logBefore+1,#log do if log[i]:find("current GUID matches requested instance",1,true) then aliasConfirmed=true end end
expect(aliasConfirmed,"matching in-hand GUID confirms unique item alias, not selected hash alone")
drawnAlias=nil; directDrawMode=nil
print("PASS 0.9.1d: alternate GUID mode 0 and actual in-hand GUID identity")
-- Existing fallback case: direct weapon paths do not activate storage. The
-- automatic inventory slot refuses, but the actual recorded source slot works.
storedWeapons[W]=true; owned[W]=nil; equipped=0
refuseInventoryEquip=false; requireInventorySlot=true; forceToggleOnly=true
local oldInv=inventoryEquip
for i=1,20 do step() end
step("I"); step("ENTER"); for i=1,75 do step() end; expect(has("LIVE INVENTORY"),"equip leaves inventory visible"); step("I")
expect(equipped==W and inventoryEquip==oldInv+2 and slotRequests[#slotRequests-1]==0 and slotRequests[#slotRequests]==actualSlot,"real slot fallback recovers original instance after generic zero")
print("PASS 0.9.1d: actual recorded slot fallback after automatic slot refusal")
-- Refused requests preserve the original instance and stop on bounded attempts.
storedWeapons[W]=true; owned[W]=nil; equipped=0; refuseInventoryEquip=true
local previousInventoryEquip=inventoryEquip
for i=1,20 do step() end
step("I"); step("ENTER"); for i=1,110 do step() end; expect(has("LIVE INVENTORY"),"equip leaves inventory visible"); step("I")
expect(equipped==0 and inventoryEquip==previousInventoryEquip+2 and storedWeapons[W] and not owned[W],"all locker routes refused; original instance preserved")
refuseInventoryEquip=false; requireInventorySlot=false
spaceAvailable=false
previousInventoryEquip=inventoryEquip; local previousDraw=nativeGuidEquip; oldToggle=toggleCount
step("I"); step("ENTER"); for i=1,20 do step() end; expect(has("LIVE INVENTORY"),"equip leaves inventory visible"); step("I")
expect(inventoryEquip==previousInventoryEquip and nativeGuidEquip==previousDraw and toggleCount==oldToggle and not owned[W],"full carry slots cannot trigger an eviction or grant")
spaceAvailable=true
storedWeapons[W]=nil; owned[W]=true; forceToggleOnly=false
print("PASS 0.9.1d: all-refusal and full slots preserve ownership, no duplicate grants")
-- Real locker path: the weapon is not materialized, all old direct methods
-- and inventory equip are ineffective. Native trunk take is the only transfer.
storedWeapons[W]=true; owned[W]=nil; equipped=0; actualSlot=0x7A78C04D
directGuidMode="missing"; bridgeMode="accept"; bridgeAliasOnly=true; drawnAlias=0x92D62A42
refuseInventoryEquip=true
local priorGeneric=inventoryEquip; local priorToggle=toggleCount; local priorGuidDraw=nativeGuidEquip
for i=1,20 do step() end
step("I"); step("ENTER"); for i=1,55 do step() end; expect(has("LIVE INVENTORY"),"equip leaves inventory visible"); step("I")
expect(equipped==drawnAlias and bridgeTakes==1 and inventoryEquip==priorGeneric and toggleCount==priorToggle and nativeGuidEquip==priorGuidDraw,"one stock trunk take materializes and draws correct unsigned live alias; no generic request")
expect(owned[W] and not storedWeapons[W],"exact original locker instance became carried")
print("PASS 0.9.1e: real locker container path, trunk transaction before draw, signed live type hash, no duplicate mutation")
-- A refusal or missing bridge acknowledgement must never trigger another
-- native storage request or generic equip on the same item.
storedWeapons[W]=true; owned[W]=nil; equipped=0; bridgeMode="refuse"; drawnAlias=nil; bridgeAliasOnly=false
for i=1,20 do step() end
step("I"); step("ENTER"); for i=1,40 do step() end; expect(has("LIVE INVENTORY"),"equip leaves inventory visible"); step("I")
expect(bridgeTakes==2 and equipped==0 and inventoryEquip==priorGeneric and storedWeapons[W],"native trunk refusal safely leaves gun in locker")
bridgeMode=nil
step("I"); step("ENTER"); for i=1,60 do step() end; expect(has("LIVE INVENTORY"),"equip leaves inventory visible"); step("I")
expect(bridgeTakes==3 and equipped==0 and inventoryEquip==priorGeneric and storedWeapons[W] and bridgeCancels>=3,"missing acknowledgement times out without second transaction")
actualSlot=0x1D2757A5; refuseInventoryEquip=false; storedWeapons[W]=nil; owned[W]=true
print("PASS 0.9.1e: refused and lost-ack trunk paths preserve original item and do not retry mutation")
-- A void native can fail silently. Alternate documented mode 4 is tried once.
storedGUIDHash=nil; equipped=0; expectMode=4
local attempt=nativeEquip
step("I"); step("ENTER"); for i=1,25 do step() end; expect(has("LIVE INVENTORY"),"equip leaves inventory visible"); step("I")
expect(equipped==W and nativeEquip==attempt+2,"alternate hash equip mode recovers carried weapon")
expectMode=nil
-- A refused equip must never claim success or run forever.
equipped=0; equipRefused=true
local before=#log; attempt=nativeEquip
step("I"); step("ENTER"); for i=1,45 do step() end; expect(has("LIVE INVENTORY"),"equip leaves inventory visible"); step("I")
expect(equipped==0 and nativeEquip==attempt+2,"refused equip has bounded attempts")
local timedOut=false
for i=before+1,#log do
    expect(not log[i]:find("Equipped ",1,true),"failed request does not claim equip success")
    timedOut=timedOut or log[i]:find("Equip not confirmed:",1,true)~=nil
end
expect(timedOut,"failed equip reports timeout")
equipRefused=false
-- Cancel on hurt before any deferred mutation.
attempt=nativeEquip; step("I"); step("ENTER"); hp-=1; step(); hp+=1
for i=1,8 do step() end
expect(nativeEquip==attempt,"equip cancels on damage before native submission")
equipped=W
print("PASS 0.9.1a: mode fallback, silent refusal timeout, injury cancels queue")
step("WHEEL")
expect(not has("LIVE INVENTORY"),"stock wheel alone does not open inventory")
step(nil,"LB"); expect(not has("LIVE INVENTORY"),"L1 alone does not open inventory")
step(nil,"Y"); expect(not has("LIVE INVENTORY"),"Triangle alone does not open inventory")
step(nil,{"RB","Y"}); expect(not has("LIVE INVENTORY"),"old R1+Triangle shortcut retired")
step(nil,{"LB","Y"})
expect(has("LIVE INVENTORY"),"L1+Triangle opens inventory")
print("PASS 0.9.1c: controller chord, old chord retired, no shoulder-only activation")
-- All 11 filter tabs must fit the right-hand inventory panel, including Trade.
-- Validate the scaled draw calls as well as access through shoulder navigation.
for _,size in ipairs({{1920,1080},{3440,1440},{1280,720}}) do
    viewportW,viewportH=size[1],size[2]
    drawOps={}; captureDraws=true; step(); captureDraws=false
    local sc=math.min(viewportW/1600,viewportH/900)
    local ox=(viewportW-1600*sc)/2+48*sc; local oy=(viewportH-900*sc)/2+42*sc
    sc=sc*.94
    local tabs=0; local trade=false
    for _,op in ipairs(drawOps) do
        if op[1]=="R" and math.abs(op[3]-(oy+135*sc))<0.01 and math.abs(op[5]-25*sc)<0.01 then
            tabs+=1
            expect(op[2]>=ox+548*sc-0.01 and op[2]+op[4]<=ox+1536*sc+0.01,"all filter tabs inside inventory panel")
        elseif op[1]=="T" and op[4]=="TRADE" then
            trade=op[2]<ox+1536*sc and op[2]>ox+548*sc
        end
    end
    expect(tabs==11 and trade,"all 11 tabs render, including Trade, at every viewport")
end
viewportW,viewportH=1920,1080
step(nil,"LT"); expect(has("TRADE"),"left trigger wraps to Trade")
step(nil,"RT")
print("PASS 0.9.1c: all 11 filter tabs stay within panel at 720p, 1080p and ultrawide")
step("E")
step("E")
expect(has("Armor"),"wardrobe item displayed")
step("DELETE")
step()
expect(applyCount==1 and #worn==0,"clothing removed through collection stream")
expect(next(current)==nil,"collection released after apply")
for i=1,15 do step() end
step("ENTER")
step()
expect(applyCount==2 and #worn==1,"clothing re-equipped")
expect(next(current)==nil,"collection released")
print("PASS host simulation: owned wardrobe, armor slot, remove and reapply exact pair")
for i=1,15 do step() end
allowLoad=false
step("DELETE")
expect(applyCount==2 and #worn==1,"refused stream does not edit live outfit")
expect(next(current)==nil,"refused stream releases collection")
allowLoad=true
-- A newly acquired native weapon must appear without any grant operation.
local second=cat.weapons[2].hash
owned[second]=true
for i=1,25 do step() end
local acquired=false
for _,msg in ipairs(log) do if string.find(msg,"new weapon(s) acquired",1,true) then acquired=true end end
expect(acquired,"new game pickup reflected by scan")
print("PASS host simulation: game pickup acquisition detected")
local keyName=string.format("fieldkit.pack.%08X",charId)
local function savedPack()
    return assert(B.decode(storyBlobs[keyName]))
end
expect(savedPack().supplies.ration==1,"one-time starter")
step("I"); step("I")
expect(has("FIELDKIT"),"open fresh inventory")
for i=1,4 do step("E") end
expect(has("Trail ration") and has("PACK"),"pack tab displays supplies")
step("ENTER")
expect(savedPack().supplies.ration==0 and hp==58,"consume food with native health effect")
-- Remaining starter stacks: snack, water, bandage, medkit, ammo.
for i=1,4 do step("RIGHT") end
expect(has("Withdraw up to 15"),"ammo selected")
step("RMB");step("DOWN");step("DOWN");step("ENTER")
expect(savedPack().pending~=nil and not savedPack().ammo[999],"deposit journal persisted before native confirmation")
for i=1,10 do step() end
expect(ammoWrites==1 and nativeAmmo==17 and savedPack().ammo[999]==15 and not savedPack().pending,"confirmed deposit conserves rounds")
step("ENTER")
expect(savedPack().pending and savedPack().ammo[999]==nil,"withdraw reservation persisted")
for i=1,10 do step() end
expect(ammoWrites==2 and nativeAmmo==32 and not savedPack().pending,"withdraw conserves rounds")
step("E")
expect(has("FieldKit virtual supply counter"),"shop tab")
step("ENTER")
expect(wallet==94 and savedPack().supplies.ration==1,"purchase uses in-game wallet and persists")
print("PASS backpack host: food consumption, live ammo deposit/withdraw and shop purchase")
-- Interrupt a deposit after the one native request but before confirmation.
step("Q"); for i=1,5 do step("RIGHT") end
-- With ration restored, five supplies precede ammunition, index 6.
expect(has("Withdraw up to 15"),"ammo selected for interruption")
step("RMB");step("DOWN");step("DOWN");step("ENTER")
local interrupted=ammoWrites
expect(savedPack().pending~=nil,"unfinished transfer journal persisted")
unloadfn("removed"); reload()
for i=1,35 do step() end
expect(ammoWrites==interrupted and nativeAmmo==17 and savedPack().pending~=nil,"reload does not replay the native")
step("I")
for i=1,10 do step() end
expect(savedPack().pending==nil and savedPack().ammo[999]==15 and ammoWrites==interrupted,"pending deposit reconciles after reopening")
print("PASS interrupted ammo transfer: durable journal, exact recovery, no native replay")
-- Simulate reload of this same character/save and prove the starter kit is not duplicated.
unloadfn("removed")
reload()
for i=1,35 do step() end
expect(savedPack().supplies.ration==1 and savedPack().supplies.snack==2 and savedPack().ammo[999]==15,"same-save script reload")
-- A new save generation must yield its own state; previous payload is not overwritten.
storyGen+=1
storyBlobs={}
for i=1,20 do step() end
expect(savedPack().supplies.ration==1 and savedPack().ammo[999]==nil,"new story starts separate backpack")
-- Explicit unavailable bridge falls back to character-keyed local VISE storage.
unloadfn("removed"); storyAvailable=false; reload()
for i=1,35 do step() end
expect(type(stored[keyName])=="string","persistent VISE storage fallback")
local localPack=assert(B.decode(stored[keyName]))
expect(localPack.supplies.ration==1,"fallback seed")
step("I")
for i=1,4 do step("E") end
step("ENTER")
expect(B.decode(stored[keyName]).supplies.ration==0,"local pack mutation persists")
unloadfn("removed"); reload()
for i=1,35 do step() end
expect(B.decode(stored[keyName]).supplies.ration==0,"local persistence across reload")
print("PASS persistent story generation, script reload, local storage fallback")
-- New medical tab, context actions, and authentic native count mirroring.
step("I")
for i=1,6 do step("E") end
expect(has("Bandage") and has("First aid kit"),"Medical tab shows FieldKit supplies")
step("RMB")
expect(has("Consume") and has("Drop one") and has("Drop stack"),"right-click opens selected context menu")
step("DOWN"); step("ENTER")
expect(B.decode(stored[keyName]).supplies.bandage==0,"drop removes one from pack")
expect(#B.decode(stored[keyName]).ground==1,"drop creates saved ground cache")
step("E"); expect(has("GROUND  1/10"),"Nearby tab displays cache")
step("ENTER")
expect(B.decode(stored[keyName]).supplies.bandage==1 and #B.decode(stored[keyName]).ground==0,"pickup conserves supplies")
step("Q")
medOwned=12
for i=1,8 do step() end
expect(has("Zombix") and has("GAME  10/10") and has("GAME  2/10"),"native medicine count split into stacks of 10")
step("RIGHT"); step("RIGHT")
step("RMB")
expect(has("Consume via stock wheel") and has("Drop (unsupported)"),"native actions accurately disclose support")
step("ENTER")
expect(not has("FIELDKIT"),"native consume opens stock-wheel bypass")
local prior=controlCalls
step("WHEEL")
expect(controlCalls==prior and not has("FIELDKIT"),"stock wheel not suppressed during handoff")
medOwned=11
step("I")
for i=1,6 do step("E") end
expect(has("GAME  10/10") and has("GAME  1/10"),"consumption by game updates native quantity")
nativeInventoryAvailable=false
for i=1,8 do step() end
expect(not has("GAME  10/10") and has("Native medicine query unavailable"),"unavailable native query fails closed")
print("PASS medical: live counts, stack split, context, saved ground drop/recover, stock-wheel handoff")
-- Individual garment upgrades persist, follow worn items, and drive real native calls.
local kits={}
for h,k in pairs(cat.clothing) do if B.upgradeKinds[k] and not kits[k] then kits[k]=h end end
worn={}; wardrobe={}
for _,slot in ipairs(Powers.slots) do
    expect(kits[slot.kind]~=nil,"known garment category "..slot.kind)
    table.insert(worn,string.format("0x%08X%08X",0x44E21C90,kits[slot.kind]))
    table.insert(wardrobe,kits[slot.kind])
end
equipped=j("WEAPON_UNARMED")
step("I")
for i=1,10 do step() end
phoneOpen=true; pendingApp=true; step("ENTER")
expect(overlay and has("FIELDKIT LAB") and has("MODIFY OWNED CLOTHING"),"actual phone tile launch and overlay claim")
expect(B.decode(stored[keyName]).upgrades[kits.feet]==nil,"phone launch cannot toggle shoe flight")
step("RIGHT"); expect(B.decode(stored[keyName]).upgrades[kits.feet]==nil,"insufficient cash cannot buy")
wallet=100000
rejectUpgradeSave=true; step("RIGHT"); rejectUpgradeSave=false
expect(wallet==100000 and B.decode(stored[keyName]).upgrades[kits.feet]==nil,"save refusal refunds exact cash")
step("RIGHT"); expect(wallet==99250,"tier one price charged")
step("RIGHT"); expect(wallet==97750,"tier two costs more")
step("LEFT"); step("RIGHT"); expect(wallet==97750,"paid tier reapplies free")
step("ENTER"); expect(wallet==87750,"flight price charged")
step("ENTER"); step("ENTER"); expect(wallet==87750,"flight reactivation free")
expect(has("Jump 12 m/s") and has("FLIGHT ON"),"shoes stats and flight toggle")
step("DOWN"); step("RIGHT"); step("RIGHT"); step("RIGHT")
step("DOWN"); step("RIGHT")
step("DOWN"); step("RIGHT"); step("RIGHT")
step("DOWN"); step("RIGHT"); step("RIGHT")
local upgraded=B.decode(stored[keyName])
expect(upgraded.upgrades[kits.feet].level==2 and upgraded.upgrades[kits.feet].flight,"shoe persistence")
expect(upgraded.upgrades[kits.legs].level==3 and upgraded.upgrades[kits.hands].level==2,"per kit stats persisted")
expect(math.abs(incoming-0.70)<0.0001 and meleeMod==5,"worn clothing applies armor and punch native")
expect(has("ARMOR  30%") and has("PUNCH  x5"),"combined stats display")
step("ESCAPE"); expect(not overlay,"phone overlay releases on back")
phoneOpen=false
step("F8"); expect(has("FIELDKIT LAB"),"fallback phone companion opens")
step("F8"); expect(not has("FIELDKIT LAB"),"fallback closes")
-- Boosted jump is grounded/native jumping only, no repeated midair impulse.
jumping=true; vz=2; step("SPACE")
expect(vz==12,"shoe jump power invokes native velocity")
jumping=false
local startZ=wz
step("F7")
expect(not gravity and collision and frozen and not ragdoll and has("FLIGHT ACTIVE") and wz>startZ and sweepCount>0,"flight acquires locks but keeps physical collision and sweeps path")
local startY=wy
for i=1,5 do step("W") end
expect(wy>startY+3,"camera-relative kinematic flight")
local blockedY=wy; sweepBlocked=true
for i=1,5 do step("W") end
expect(wy==blockedY and collision and has("FLIGHT ACTIVE"),"swept collision blocks movement into wall")
sweepBlocked=false; sweepPending=true
for i=1,3 do step("W") end
expect(wy==blockedY,"pending collision probe cannot teleport")
sweepPending=false
for i=1,4 do step("W") end
expect(wy>blockedY,"clear sweep resumes smooth flight")
for i=1,30 do step() end
local holdY,holdZ=wy,wz
for i=1,10 do step() end
expect(math.abs(wy-holdY)<0.02 and math.abs(wz-holdZ)<0.02,"stable hover no falling")
airborne=true; height=15; local z=wz; step("F7")
expect(wz<z and not gravity and has("LANDING"),"controlled landing")
height=0.5; step()
expect(gravity and collision and not frozen and ragdoll and not has("FLIGHT ACTIVE"),"landing restores locks")
airborne=false
step("F7"); expect(not gravity,"flight restarts")
mission=true; step()
expect(gravity and math.abs(incoming-1)<0.0001 and meleeMod==1,"mission immediately restores gravity and modifiers")
mission=false; step()
expect(math.abs(incoming-0.70)<0.0001 and meleeMod==5,"safe free roam reapplies equipped bonuses")
-- Inventory highlight and detailed tooltip.
step("I"); step("E"); step("E")
expect(has("UPGRADED") and has("CLOTHING UPGRADE"),"upgraded gear highlight and selected tooltip")
step("I")
-- Native wardrobe change outside of FieldKit is detected.
worn={}
for i=1,8 do step() end
expect(math.abs(incoming-1)<0.0001 and meleeMod==1,"unequip restores modifiers")
unloadfn("removed"); reload()
for i=1,30 do step() end
expect(B.decode(stored[keyName]).upgrades[kits.feet].flight,"upgrade persistence after reload")
print("PASS FieldKit Lab: native phone tile, fallback, upgrade persistence, armor/punch, jump, flight, landing, item highlight, unequip")
-- 0.9.1 paid combat powers and shot-based collision effects.
owned[Combat.rocketHash]=true; equipped=W
for i=1,35 do step() end
step("F8"); step("E")
expect(has("WEAPON UPGRADES & PERKS"),"Lab combat tab")
step("ENTER")
step("DOWN"); step("RIGHT"); step("RIGHT")
step("DOWN"); step("RIGHT"); step("RIGHT")
step("DOWN"); step("ENTER")
step("DOWN"); step("ENTER")
step("DOWN"); step("ENTER"); step("DOWN"); step("ENTER")
local newPack=B.decode(stored[keyName]); local prefs=newPack.weaponPrefs
expect(prefs.lightning and prefs.fire and newPack.force,"elemental and force upgrades saved")
expect(prefs.explosive and prefs.damage==2 and prefs.rocket==2,"Lab combat preferences saved")
step("F8"); step()
expect(damageMods[W]==3 and timeScale==1 and alpha==0 and npcIgnore,"combat damage and ghost apply; slow removed")
expect(has("EXP AMMO") and has("GHOST"),"combat HUD")
shotImpact={wx+20,wy,wz}; projectileShot=true; step(); projectileShot=false; step()
expect(strikes==1 and fires==1 and shocks==1 and extraBlasts>=4,"impact requests explosion, bonus blasts, lightning and script fire")
shotImpact=nil; local blasts=extraBlasts
for i=1,10 do step() end
expect(extraBlasts==blasts and strikes==1,"no repeats without shot")
step("I"); step()
expect(timeScale==1 and alpha==255 and not npcIgnore,"inventory temporarily restores ghost")
step("I"); step()
expect(alpha==0,"ghost resumes")
step("F10")
expect(alpha==255 and not npcIgnore,"ghost hotkey toggles")
equipped=Combat.rocketHash; step(); step()
expect(damageMods[W]==1 and damageMods[Combat.rocketHash]==3,"held weapon modifier follows switch")
mission=true; step()
expect(alpha==255 and damageMods[Combat.rocketHash]==1,"mission restores modifiers")
mission=false; step(); step()
unloadfn("removed"); expect(damageMods[Combat.rocketHash]==1,"unload restores damage")
reload(); for i=1,35 do step() end
expect(B.decode(stored[keyName]).weaponPrefs.rocket==2 and alpha==255,"persisted gun prefs; ghost session only")
step("F11"); expect(damageMods[Combat.rocketHash]==1,"F11 clears combat")
print("PASS 0.9.1 combat: explicit raycast impacts, explosion radius requests, fire, lightning, ghost, mission/reload cleanup")
trunkStored=true; step("I"); step("K")
expect(has("LOCKER") and has("TRUNK | STOCK SWAP"),"nearby trunk reads stored native item")
step("ENTER"); expect(not has("LIVE INVENTORY"),"locker hands off to game controls")
step("I"); expect(has("LIVE INVENTORY"),"I returns after stock handoff")
step("I"); trunkStored=false
print("PASS storage handoff: existing native trunk query; no weapon grant or transfer")
step("I"); expect(has("LIVE INVENTORY"),"I opens inventory")
step("V"); for i=1,8 do step("E") end
expect(has("FAVORITES"),"favorites filter")
step("/"); step(90); step(90); step("ENTER")
expect(has("No matching items"),"keyboard search filters results")
step("I")
step("I"); expect(has("LIVE INVENTORY"),"reopen with cleared search")
step("T"); expect(has("Name A-Z"),"sort changes")
falling=true; step(); expect(not has("LIVE INVENTORY"),"falling closes inventory")
step("I"); expect(not has("LIVE INVENTORY"),"falling prevents reopening")
falling=false; step("I"); expect(has("LIVE INVENTORY"),"safe reopen")
hp-=1; step(); expect(not has("LIVE INVENTORY"),"taking damage closes inventory")
expect(next(stored.favorites_06)~=nil,"favorites persisted")
print("PASS new inventory: search, sort, favorites, movement and damage guards")
hostAvailable=false
local noNativeCalls=controlCalls
step()
expect(not has("FIELDKIT") and controlCalls==noNativeCalls,"missing capability fails open")
hostAvailable=true
mission=true
local before=controlCalls
step()
expect(not has("FIELDKIT") and controlCalls==before,"mission disables overlay and wheel suppression")
mission=false
step()
rowByName["Enable FieldKit inventory"](false)
before=controlCalls
step()
expect(controlCalls==before and not has("FIELDKIT"),"toggle off restores controls")
unloadfn("removed")
expect(next(current)==nil,"unload releases collections")
for _,s in ipairs(log) do expect(not string.find(s,"Runtime error",1,true),s) end
print("PASS host simulation: native refusal, mission gate, disable, cleanup")
-- First upgrade from the old default-off release starts enabled once; failed
-- custom icons use the stock-template registration path.
stored.settings_06_migrated=nil; stored.settings_v1={enabled=false,replace=false}
noIcon=true
reload()
for i=1,35 do step() end
expect(stored.settings_v1.enabled==true and stored.settings_v1.replace==false,"one-time migration enables inventory, preserves wheel preference")
expect(tile==20,"stock-icon fallback registers when custom image unavailable")
step("I"); expect(has("LIVE INVENTORY"),"I opens after migration without native wheel replacement")
unloadfn("removed")
print("PASS migration and phone icon fallback")
-- FieldKit 0.8 progression ledger and native event integration.
local maxed=Progress.new(); maxed.xp=Progress.maxXP
expect(Progress.level(maxed.xp)==1000 and Progress.points(maxed)==1998,"level cap, two points every level")
expect(Progress.required(1)==100 and Progress.required(100)==693 and Progress.required(999)==15050,"exact glide path")
for level=1,999 do expect(Progress.required(level+1)==0 or Progress.required(level+1)>Progress.required(level),"monotonic XP requirements") end
for i=1,999 do maxed=assert(Progress.change(maxed,1,1)) end
expect(maxed.attrs[1]==1000 and not Progress.change(maxed,1,1),"individual stat cap")
maxed=assert(Progress.change(maxed,1,-1)); expect(Progress.points(maxed)==1000,"refund restores point")
expect(Progress.decode(Progress.encode(maxed)).attrs[1]==999,"persistent points ledger")
local capAward,gain=Progress.award(maxed,5,500,nil)
expect(capAward.xp==Progress.maxXP and gain==0,"XP capped")
local many=Progress.new()
for i=1,330 do many=assert(Progress.award(many,0,0,i)) end
expect(many.quests==330 and #many.questOrder==320 and Progress.decode(Progress.encode(many)).quests==330,"long quest ledger continues after dedupe window")
local prefs=Settings.defaults({xpRate=2,levelCap=2500,showLab=false,bindKeys={inventory="I"},bindPads={inventory="LB+Y"}})
expect(prefs.xpRate==2 and prefs.levelCap==2500 and not prefs.showLab and prefs.bindKeys.inventory=="I","settings migration and bind persistence")
expect(not Settings.setBind(prefs,"inventory","keyboard","C"),"game bind conflict rejected")
expect(not Settings.setBind(prefs,"inventory","keyboard","F6"),"recovery key reserved")
expect(Settings.setBind(prefs,"inventory","keyboard","I"),"custom keyboard accepted")
expect(Settings.padMatch("LB+Y",function(k) return k=="Y" end,function(k) return k=="LB" end),"controller chord")
Progress.configure(2500,2)
local high=Progress.new(); high.xp=Progress.threshold[1500]; high.attrs[1]=1200
local rewarded,actual=Progress.award(high,1,10,nil)
expect(actual==220 and Progress.level(rewarded.xp)==1500,"higher cap and gain slider")
Progress.configure(1000,1)
local restored=assert(Progress.decode(Progress.encode(high)))
expect(Progress.level(restored.xp)==1500 and restored.attrs[1]==1200,"lower cap never deletes existing ledger")
local frozen,noGain=Progress.award(restored,1,100,nil)
expect(noGain==0 and frozen.xp==restored.xp and Progress.change(restored,1,-1),"cap reduction stops gains and permits refunds")
-- Presentation tests operate on the exact committed XP totals.
local h=Progress.newHud(0)
Progress.hudAward(h,0,25)
local lv,f=Progress.hudFrame(h,25)
expect(lv==1 and f==0 and h.noticeXP==25,"award animates rather than snapping")
h=Progress.hudTick(h,25,0.12)
local _,partial=Progress.hudFrame(h,25)
expect(partial>0 and partial<0.25,"proportional intermediate fill")
h=Progress.hudTick(h,25,1)
lv,f=Progress.hudFrame(h,25)
expect(lv==1 and math.abs(f-0.25)<1e-8,"25 XP fills exactly 25 percent")
Progress.hudAward(h,25,75)
expect(h.noticeXP==75 and h.noticeLevels==0,"rapid awards coalesce without losing XP")
h=Progress.hudTick(h,75,1)
lv,f=Progress.hudFrame(h,75)
expect(lv==1 and f==0.75,"75 XP fills exactly 75 percent")
Progress.hudAward(h,75,200)
expect(h.noticeXP==200 and h.noticeLevels==1 and h.noticeLevel==2,"level notification records exact XP and level")
h=Progress.hudTick(h,200,0.2)
lv,f=Progress.hudFrame(h,200)
expect(lv==1 and f==1,"full frame at crossed threshold")
h=Progress.hudTick(h,200,1)
lv,f=Progress.hudFrame(h,200)
expect(lv==2 and math.abs(f-100/105)<1e-8,"next level uses true remainder and requirement")
Progress.hudAward(h,200,750)
expect(h.noticeXP==750 and h.noticeLevels==6 and h.noticeLevel==7,"multi-level awards count every earned level")
h=Progress.hudTick(h,750,5)
h=Progress.hudTick(h,750,0.1)
expect(h.noticeTime==0,"notification expires")
h=Progress.hudTick(h,15,0.1)
lv,f=Progress.hudFrame(h,15)
expect(lv==1 and f==0.15 and h.noticeTime==0,"load or character change silently resets bar")
h=Progress.newHud(Progress.maxXP-1)
Progress.hudAward(h,Progress.maxXP-1,Progress.maxXP)
h=Progress.hudTick(h,Progress.maxXP,2)
h=Progress.hudTick(h,Progress.maxXP,0.1)
lv,f=Progress.hudFrame(h,Progress.maxXP)
expect(lv==1000 and f==1 and h.noticeXP==1,"cap fills completely, only committed gain shown")
Progress.hudAward(h,Progress.maxXP,Progress.maxXP)
expect(h.noticeXP==1 and h.noticeLevels==1,"no false XP at cap")
-- Native effect math, rounding, live readback and cleanup.
expect(math.abs(Progress.bonus(2)-0.0005)<1e-9 and math.abs(Progress.bonus(1000)-0.4995)<1e-9,"small percentage per point, rank cap")
expect(Progress.rankTarget(999,1000,1000)==1000 and Progress.rankTarget(1000,1000,1000)==1000,"native rank cap cannot overflow")
expect(Progress.rankTarget(1200,1000,1000)==1200,"do not downgrade an existing game health maximum above FieldKit cap")
local eff=Progress.effects(fake,function(n,s,...) return pcall(native.call,n,s,...) end)
local perks=Progress.new()
for i=1,8 do perks.attrs[i]=101 end
driven=Trunk
eff:tick(P,0x072B3FF4,perks,0,true,true)
expect(attrLive[29]==42 and attrLive[31]==105 and maxHpLive==105,"live native muscle, stamina rank and actual max health upgrade")
expect(math.abs(staminaUse-1/1.05)<1e-8 and math.abs(shotSpread-1/1.05)<1e-8 and math.abs(noiseMult-1/1.05)<1e-8,"native depletion, accuracy and noise modifiers")
expect(math.abs(driveTorque-1.05)<1e-8,"driving bonus on verified driver vehicle")
eff:tick(P,0x072B3FF4,perks,0.5,true,true)
expect(focusMeter>20 and eff.status[3]=="LIVE","real focus meter grows and readback confirmed")
expect(attrLive[31]==105 and maxHpLive==105,"repeated tick never compounds")
focusActive=true; local focusBefore=focusMeter
eff:tick(P,0x072B3FF4,perks,0.5,true,true)
expect(focusMeter==focusBefore,"focus does not charge during ability use")
focusActive=false; driven=nil
eff:tick(P,0x072B3FF4,perks,0.3,true,true)
expect(driveTorque==1,"exit vehicle restores stock torque")
local noPerks=Progress.new()
eff:tick(P,0x072B3FF4,noPerks,0,true,false)
expect(attrLive[29]==40 and attrLive[31]==100 and maxHpLive==100 and staminaUse==1 and shotSpread==1 and noiseMult==1,"refund removes exact original modifier without affecting health")
refuseRanks=true
eff:tick(P,0x072B3FF4,perks,0,true,false)
expect(eff.status[2]=="NOT CONFIRMED" and maxHpLive==100,"silent native clamp/refusal cannot show confirmed")
refuseRanks=false
eff:tick(P,0x072B3FF4,perks,0,true,false)
expect(maxHpLive==105,"safe retry confirms actual max health")
eff:tick(P,0xD058819F,noPerks,0,true,false)
expect(attrLive[31]==100 and maxHpLive==100 and noiseMult==1,"character switch restores former live stats")
eff:reset()
focusMeter=20
-- Use the two real protagonist IDs. Existing old test character remains untouched.
charId=0x072B3FF4; reload()
for i=1,35 do step() end
local function prog(char)
    local blob=stored[string.format("fieldkit.progress.%08X",char)]
    return assert(Progress.decode(blob))
end
local function hhex(h) return (h:gsub(".",function(c) return string.format("%02X",string.byte(c)) end)) end
local function scanTarget()
    eventCallbacks["fieldkit.progress.peds"]({player=hhex(P),peds={hhex(xpTarget)}})
    for i=1,3 do step() end
end
expect(has("LV 1"),"top-edge XP HUD on normal gameplay")
xpActive=true; xpSource=P; xpDead=false; xpHP=100
scanTarget(); expect(prog(charId).xp==0,"first scan establishes HP baseline")
xpHP=50; scanTarget()
expect(prog(charId).damage==50 and prog(charId).xp==50,"observed player damage gives XP")
expect(has("+50 XP"),"damage XP notification")
for i=1,7 do step() end
drawOps={}; captureDraws=true; step(); captureDraws=false
local track,fill,notice=drawOps[1],drawOps[2],nil
expect(track[1]=="R" and track[2]<20 and track[3]<10 and track[4]>1700 and track[5]<8,"edge-to-edge thin top track")
expect(fill[1]=="R" and math.abs(fill[4]/track[4]-0.5)<1e-5 and fill[7]>fill[6] and fill[7]>fill[8],"50 XP fills half, in green")
for _,op in ipairs(drawOps) do if op[1]=="T" and op[4]=="+50 XP" then notice=op end end
expect(notice and notice[2]==960 and notice[3]>950,"bottom-center XP notification")
if CAPTURE_PREVIEW then for _,op in ipairs(drawOps) do local fields={}; for i,v in ipairs(op) do fields[i]=tostring(v):gsub("|","/"):gsub("\n"," "); end; print("HUD_GAIN|"..table.concat(fields,"|")) end end
drawOps={}; viewportW,viewportH=3440,1440; captureDraws=true; step(); captureDraws=false
expect(drawOps[1][2]<25 and drawOps[1][4]>3200,"ultrawide bar spans real viewport, not letterboxed menu")
viewportW,viewportH=1920,1080; drawOps={}
xpHP=0; xpDead=true; scanTarget()
local jason=prog(charId)
expect(jason.kills==1 and jason.damage==100 and jason.xp==200 and Progress.level(jason.xp)==2 and Progress.points(jason)==2,"kill plus damage XP, two points")
scanTarget(); expect(prog(charId).xp==200,"dead ped does not award twice")
expect(has("LEVEL UP  /  LEVEL 2") and has("+200 XP") and has("+2 ATTRIBUTE POINTS"),"bottom level-up and points notification uses aggregated committed XP")
for i=1,10 do step() end
drawOps={}; captureDraws=true; step(); captureDraws=false
expect(has("LV 2"),"animated HUD settles on new level")
if CAPTURE_PREVIEW then for _,op in ipairs(drawOps) do local fields={}; for i,v in ipairs(op) do fields[i]=tostring(v):gsub("|","/"):gsub("\n"," "); end; print("HUD_LEVEL|"..table.concat(fields,"|")) end end
drawOps={}
step("C"); drawOps={}
expect(has("JASON DUVAL") and has("AVAILABLE POINTS  2") and has("Karma") and has("186 cm") and has("76.5 / 100.0") and has("20.0 / 100") and has("Not exposed by game API"),"character overlay live morality, health, stamina, focus and unsupported fields")
step("ENTER");captureDraws=CAPTURE_PREVIEW==true; step("RIGHT"); captureDraws=false
expect(prog(charId).attrs[1]==2 and has("AVAILABLE POINTS  1") and attrLive[29]==41 and has("+0.05% MELEE"),"allocate and apply live muscle plus strength effect")
if CAPTURE_PREVIEW then for _,op in ipairs(drawOps) do local fields={}; for i,v in ipairs(op) do fields[i]=tostring(v):gsub("|","/"):gsub("\n"," "); end; print("DRAW|"..table.concat(fields,"|")) end end
drawOps={}
step("LEFT"); expect(prog(charId).attrs[1]==1 and has("AVAILABLE POINTS  2") and attrLive[29]==40,"minus refunds point and restores live muscle")
step("RIGHT"); step("C"); expect(not has("LIVE CHARACTER PROFILE"),"C closes the screen")
equipped=0x12345678
for i=1,5 do step() end
expect(math.abs(meleeMod-1.0005)<1e-8,"strength perk applies actual melee modifier with no gloves")
equipped=W; step()
expect(meleeMod==1,"unarmed-only melee bonus restores on gun equip")
eventCallbacks["fieldkit.quest.completed"]({id="delivery-001",character=charId})
for i=1,4 do step() end
local jXP=prog(charId).xp
expect(jXP==950 and prog(charId).quests==1,"explicit quest completed event awards XP")
eventCallbacks["fieldkit.quest.completed"]({id="delivery-001",character=charId})
for i=1,4 do step() end
expect(prog(charId).xp==jXP,"duplicate quest reward refused")
charId=0xD058819F; xpActive=false
for i=1,8 do step() end
expect(has("LV 1") and not has("LEVEL UP") and not has("+950 XP") and attrLive[29]==40,"character switch clears prior HUD notice and live ranks")
step("C"); expect(has("LUCIA CAMINOS") and has("LEVEL 1") and has("AVAILABLE POINTS  0"),"Lucia has her own level and pool")
step("C")
eventCallbacks["fieldkit.quest.completed"]({id="lucia-job",character=charId})
for i=1,4 do step() end
expect(prog(charId).xp==750,"Lucia separate quest XP")
charId=0x072B3FF4
for i=1,8 do step() end
expect(prog(charId).xp==jXP and prog(charId).attrs[1]==2 and attrLive[29]==41,"Jason retains own progression and rebinds live rank")
unloadfn("removed");reload()
for i=1,20 do step() end
step("C"); expect(has("JASON DUVAL") and prog(charId).xp==jXP,"persisted character reload")
step("C")
-- Ordinary mission flag ending alone never awards automatically.
fake.story.list_missions=function() return {{node=111,title="Test Quest"},{node=222,title="Next Quest"}} end
fake.story.flow_active_count=function() return #flowNodes end
fake.story.flow_active_node=function(i) return flowNodes[i+1] end
for i=1,15 do step() end
mission=true; for i=1,50 do step() end
mission=false; for i=1,45 do step() end
expect(prog(charId).xp==jXP,"failed or unconfirmed mission not awarded automatically")
step("C"); expect(has("Q CONFIRM QUEST"),"manual confirmation fallback available")
step("X"); step("C")
mission=true; for i=1,50 do step() end
flowNodes={222}; mission=false; for i=1,45 do step() end
expect(prog(charId).xp==jXP+750,"observed recognized story advancement earns quest XP")
print("PASS progression: exact level curve, cap, point allocations, per-character persistence, damage/kill attribution, quest dedupe, C screen and story advancement")
unloadfn("removed")
storyAvailable=true; storyGen=44; storyBlobs={}; reload()
for i=1,12 do step() end
local sj="fieldkit.progress.072B3FF4"
expect(Progress.decode(storyBlobs[sj]).xp==0,"story generation starts separately from local ledger")
rejectProgressSave=true
eventCallbacks["fieldkit.quest.completed"]({id="story-slot-44",character=charId})
for i=1,4 do step() end
expect(Progress.decode(storyBlobs[sj]).xp==0 and not has("+750 XP") and not has("LEVEL UP"),"refused save never shows a false XP award")
rejectProgressSave=false
for i=1,4 do step() end
expect(has("+750 XP") and has("LEVEL UP"),"successful retry shows actual committed XP")
expect(Progress.decode(storyBlobs[sj]).xp==750,"story backend saves quest XP")
storyGen=45; storyBlobs={}
for i=1,8 do step() end
expect(Progress.decode(storyBlobs[sj]).xp==0,"new save generation cannot inherit old quest XP")
print("PASS progression story save binding and generation isolation")
print("PASS 0.9.0 native effects: bounded rank scaling, real health/stamina/muscle, focus, reduction modifiers, driving, refund, character cleanup, no compounding")
print("PASS 0.8.1 HUD: proportional animated top-edge bar, rollover, green fill, bottom XP and level notifications, character reset and cap")
-- Actual F6 selects Progression sliders and persists; controller LS opens character.
step("F6"); for i=1,4 do step() end
expect(has("CONTROL CENTER"),"F6 unified control center")
step("E"); step("E")
for i=1,4 do step("DOWN") end
step("RIGHT")
expect(stored.settings_v1.xpRate==1.25 and has("x1.25"),"XP slider persists and renders")
step("DOWN"); step("RIGHT")
expect(stored.settings_v1.levelCap==1100 and has("1100"),"level cap slider persists")
if CAPTURE_PREVIEW then
    drawOps={}; captureDraws=true; step(); captureDraws=false
    for _,op in ipairs(drawOps) do local fields={}; for i,v in ipairs(op) do fields[i]=tostring(v):gsub("|","/"):gsub("\n"," ") end; print("SETTINGS|"..table.concat(fields,"|")) end
end
step("E"); step("E")
step("ENTER"); for i=1,3 do step() end; step("I")
expect(stored.settings_v1.bindKeys.inventory=="I","capture and save keyboard bind")
step("F6"); for i=1,4 do step() end
step("I"); expect(has("LIVE INVENTORY"),"new keyboard binding opens inventory")
step("I")
step(nil,"LS"); expect(has("LIVE CHARACTER PROFILE"),"LS click opens character")
step(nil,"LS")
print("PASS 0.9.1 F6: XP sliders, live cap, keyboard binding capture, LS opens character, signed inventory")
wallet=5000
step("F8"); for i=1,4 do step("E") end
expect(has("WHOLESALE DEALER"),"wholesale Lab page")
step("ENTER")
expect(wallet==4988 and B.decode(storyBlobs[string.format("fieldkit.pack.%08X",charId)]).supplies.cocaine==1,"wholesale purchase persists and debits wallet")
step("F8")
tradeActive=true; tradeCop=true; step("G")
expect(not has("LIVE INVENTORY"),"police sale rejected")
tradeCop=false; step("G"); step()
expect(has("TRADE") and has("Cocaine"),"civilian trade opens owned drugs")
step("ENTER")
expect(wallet==5043 and B.decode(storyBlobs[string.format("fieldkit.pack.%08X",charId)]).supplies.cocaine==0,"sale consumes one and credits live wallet")
step("I"); tradeActive=false
step("I"); step("/")
step(67);step(65);step(83);step(72);step("ENTER")
expect(has("Cash $5043"),"inventory shows native wallet")
step("RMB"); step("RIGHT"); step("ENTER")
expect(wallet==4942 and #B.decode(storyBlobs[string.format("fieldkit.pack.%08X",charId)]).cashDrops==1,"custom cash drop commits cache and debits exact amount")
step("I")
print("PASS 0.9.1 dealer purchase, cop exclusion, civilian sale, live wallet and custom cash cache")

-- Phone replaces the native current/selected/wielded values with a utility
-- hash ending 784F. Purchase must remain bound to the pre-phone firearm.
local function activePack() return assert(B.decode(storyBlobs[string.format("fieldkit.pack.%08X",charId)])) end
owned[W]=true; owned[utilityHash]=true; equipped=W; wallet=20000
for i=1,8 do step() end
phoneOpen=true; equipped=utilityHash; pendingApp=true; step()
for i=1,3 do step("E") end
expect(has("WEAPON WORKSHOP") and has(cat.weapons[1].label),"phone Workshop retains real firearm")
local cash=wallet
step("RIGHT")
expect(wallet==cash-500 and B.rank(activePack(),W)[1]==1 and activePack().weaponRanks[utilityHash]==nil,"purchase targets only pre-phone firearm")
local secondWeapon=cat.weapons[2].hash; owned[secondWeapon]=true
selectedOverride=secondWeapon; wieldedOverride=utilityHash; step()
step("RIGHT")
expect(wallet==cash-1250 and B.rank(activePack(),W)[1]==2 and activePack().weaponRanks[secondWeapon]==nil,"open Workshop does not silently switch purchase targets")
step("ESCAPE"); phoneOpen=false; equipped=W; selectedOverride=nil; wieldedOverride=nil
rowByName["Enable combat and perk effects"](true)
for i=1,6 do step() end
local p=activePack()
expect(math.abs(damageMods[W]-Combat.damage[p.weaponPrefs.damage+1]*1.10)<0.001,"paid damage follows verified firearm in gameplay")
-- If native current is the utility but wielded/selected is a different owned
-- gun, the standalone Lab should prefer that live gun and never the old one.
equipped=utilityHash; wieldedOverride=secondWeapon; selectedOverride=secondWeapon
step(); step("F8"); for i=1,3 do step("E") end
expect(has(cat.weapons[2].label),"wielded firearm overrides utility current hash")
cash=wallet; step("RIGHT")
expect(wallet==cash-500 and B.rank(activePack(),secondWeapon)[1]==1,"second firearm upgrades independently")
-- Losing ownership while the Lab is open cannot debit cash.
owned[secondWeapon]=nil; cash=wallet; step("RIGHT")
expect(wallet==cash and B.rank(activePack(),secondWeapon)[1]==1,"removed firearm refuses purchase")
step("F8"); selectedOverride=nil; wieldedOverride=nil; equipped=utilityHash
for i=1,8 do step() end
step("F8"); for i=1,3 do step("E") end
expect(has("EQUIP A FIREARM"),"utility-only state prompts to equip a firearm")
cash=wallet; step("RIGHT"); expect(wallet==cash and activePack().weaponRanks[utilityHash]==nil,"utility purchase blocked")
step("F8")
-- Current and wielded can both report the utility; selected firearm is a
-- valid fallback only when the actual owned/carry native agrees.
equipped=utilityHash; selectedOverride=W; wieldedOverride=utilityHash
step(); step("F8"); for i=1,3 do step("E") end
expect(has(cat.weapons[1].label),"carried native selected firearm fallback")
step("DOWN"); step("DOWN"); cash=wallet; step("RIGHT")
expect(wallet==cash-500 and B.rank(activePack(),W)[3]==1 and not activePack().weaponRanks[utilityHash],"accuracy rank never attaches to utility")
step("F8"); equipped=W; selectedOverride=nil; wieldedOverride=nil
for i=1,5 do step() end
expect(shotSpread<1,"accuracy applies after returning to the firearm")
-- Unique/unclassified item is promoted only if native group confirms firearm.
owned[uniqueHash]=true; equipped=uniqueHash
for i=1,4 do step() end
step("F8"); for i=1,3 do step("E") end
expect(has("Long gun 1245"),"native group resolves an unclassified held firearm")
cash=wallet; step("RIGHT")
expect(wallet==cash-500 and B.rank(activePack(),uniqueHash)[1]==1,"unique firearm upgrades by its actual hash")
step("F8")
print("PASS 0.9.1b: phone utility 784F rejection, pinned firearm, native wielded fallback, owned-only cash debits, gameplay damage and unique gun classification")

for _,msg in ipairs(log) do expect(not string.find(msg,"Runtime error",1,true),msg) end
unloadfn("removed")
local a=B.new()
local next,charge=B.workshop(a,W,1,1)
expect(next and charge==500 and B.rank(next,W)[1]==1,"paid weapon point")
next,charge=B.workshop(next,W,1,1); expect(B.rarity(next,W)=="ENHANCED","rarity threshold")
local restored=assert(B.decode(B.encode(next))); expect(B.rank(restored,W)[1]==2,"workshop save round trip")
next,charge=B.workshop(restored,W,1,-1); expect(charge==0,"downgrade is free")
next,charge=B.workshop(next,W,1,1); expect(charge==0,"reapply paid rank is free")
expect(B.add(next,"supply","cocaine",10) and B.decode(B.encode(next)).supplies.cocaine==10,"dealer stock persists")
print("PASS 0.9.1 workshop ranks, rarity, paid reapplication, dealer storage")

-- Outbreak uses the existing nearby bridge without requiring XP. Test the
-- actual module against a synthetic ambient population with protected peds.
do
    local O=mod("fieldkit_outbreak")
    local p=string.rep("P",16)
    local people,handles,acted,cosmetic,cleared,speeds,shade={},{},{},{},{},{},{}
    local wantedCap=5; local weather=false; local hour=12; local revives=0; local fireStarts=0; local highlight={}
    local bloodCalls,override,pools,locked,desired,minMove={},{},{},{},{},{}
    local vehicles={}; local densityCalls=0
    local trafficRequests,trafficRestores=0,0
    local function add(n,x,options)
        local h=string.rep(string.char(n),16)
        people[h]=options or {}; people[h].x=x
        table.insert(handles,h); return h
    end
    for i=1,11 do add(40+i,10+i*1.8,{female=i%2==0}) end
    local armed=add(90,24,{armed=true})
    local missionPed=add(91,14,{mission=true})
    local companion=add(92,16,{group=true})
    local driver=add(93,14,{vehicle=true})
    local animal=add(94,15,{animal=true})
    local body=add(95,15,{dead=true})
    local player2=add(96,15,{player=true})
    people[p]={hp=100,x=0}
    local requests=0
    local aud={tokens={},errors=0}
    local faux={native={handle_valid=function(h) return h==p or people[h]~=nil or vehicles[h]~=nil end},joaat=j,events={emit=function(name,payload)
        if name=="fieldkit.progress.scan" then requests+=1
        elseif name=="fieldkit.audio" then
            local v=payload and payload.data
            if type(v)~="string" or (v~="keep" and v~="stop" and not v:match("^%d%d%d%d%d%d%d%d$")) then aud.errors+=1
            else table.insert(aud.tokens,v) end
        else aud.errors+=1 end
    end}}
    local function c(name,sig,h,...)
        local a={...}; local v=people[h] or vehicles[h] or {}
        if name=="ENTITY::IS_ENTITY_A_PED" then return true,people[h]~=nil end
        if name=="ENTITY::IS_ENTITY_A_VEHICLE" then return true,vehicles[h]~=nil end
        if name=="PED::SET_PED_DENSITY_MULTIPLIER_THIS_FRAME" then expect(h==2.0,"bounded density boost"); densityCalls+=1; return true end
        if name=="PED::GET_VEHICLE_PED_IS_USING" then return true,v.car end
        if name=="VEHICLE::GET_DRIVER_OF_VEHICLE" then return true,v.driver end
        if name=="VEHICLE::IS_VEHICLE_ON_ALL_WHEELS" then return true,true end
        if name=="PATH::IS_POINT_ON_ROAD" then return true,true end
        if name=="PATH::GET_APPROX_HEIGHT_FOR_POINT" then return true,0 end
        if name=="VEHICLE::_SET_VEHICLE_FOLLOWS_TRAFFIC_RULES" then v.rules=a[1]; if a[1] then trafficRestores+=1 end; return true end
        if name=="VEHICLE::_DISABLE_VEHICLE_TRAFFIC_AVOIDANCE" then v.avoid=a[1]; return true end
        if name=="TASK::TASK_VEHICLE_DRIVE_TO_COORD" then expect(sig=="h,h,v3,f32,i32,u64,i32,f32,f32->" and a[5]>=25,"panic escape route / speed"); trafficRequests+=1; return true end
        if name=="TASK::TASK_VEHICLE_DRIVE_WANDER" then expect(sig=="h,h,f32,u32,b->","wander ABI"); v.wander=a[2]; return true end
        if name=="TASK::SET_DRIVE_TASK_CRUISE_SPEED" then return true end
        if name=="PED::IS_PED_HUMAN" then return true,not v.animal end
        if name=="PED::IS_PED_MALE" then return true,not v.female end
        if name=="CAMERA::GET_GAMEPLAY_CAM_ROT" then return true,0,0,0 end
        if name=="PED::IS_PED_A_PLAYER" then return true,h==p or v.player==true end
        if name=="ENTITY::IS_ENTITY_DEAD" then return true,v.dead==true end
        if name=="ENTITY::IS_ENTITY_A_MISSION_ENTITY" then return true,v.mission==true end
        if name=="PED::IS_PED_IN_ANY_VEHICLE" then return true,v.vehicle==true end
        if name=="PED::IS_PED_IN_GROUP" then return true,v.group==true end
        if name=="WEAPON::IS_PED_ARMED" then return true,v.armed==true end
        if name=="PED::_IS_PED_A_COP" then return true,v.cop==true end
        if name=="ENTITY::GET_ENTITY_COORDS" then return true,v.x or 0,0,0 end
        if name=="PED::IS_PED_SHOOTING" then return true,v.shooting==true end
        if name=="CLOCK::GET_CLOCK_HOURS" then return true,hour end
        if name=="PED::RESURRECT_PED" then expect(v.dead==true,"only observed dead actors revived"); v.dead=false; v.hp=100; v.max=100; revives+=1; return true end
        if name=="GRAPHICS::_SET_HIGHLIGHT_FOR_ENTITY" then expect(sig=="h,b,v3->","native glow signature"); highlight[h]=a[1] and {a[2],a[3],a[4]} or nil; return true end
        if name=="FIRE::IS_ENTITY_ON_FIRE" then return true,v.onFire==true end
        if name=="FIRE::START_ENTITY_FIRE" then expect(h~=p and not v.inside,"only outdoor NPC ignition"); v.onFire=true; fireStarts+=1; return true end
        if name=="FIRE::STOP_ENTITY_FIRE" then expect(sig=="h,b,b->","stop fire ABI"); v.onFire=false; return true end
        if name=="PED::GET_PED_SOURCE_OF_DEATH" then return true,v.killer end
        if name=="ENTITY::GET_ENTITY_MODEL" then return true,v.model or 0 end
        if name=="PLAYER::GET_MAX_WANTED_LEVEL" then return true,wantedCap end
        if name=="PLAYER::SET_MAX_WANTED_LEVEL" then wantedCap=h; return true end
        if name=="PLAYER::CLEAR_PLAYER_WANTED_LEVEL" then return true end
        if name=="MISC::_IS_WEATHER_TYPE_OVERRIDDEN" then return true,weather end
        if name=="MISC::SET_WEATHER_TYPE" then weather=true; return true end
        if name=="MISC::CLEAR_OVERRIDE_WEATHER" then weather=false; return true end
        if name=="MISC::CLEAR_WEATHER_TYPE_PERSIST" then return true end
        if name=="INTERIOR::GET_INTERIOR_FROM_ENTITY" then return true,v.inside and 1 or 0 end
        if name=="INTERIOR::IS_VALID_INTERIOR" then return true,h==1 end
        if name=="ENTITY::GET_ENTITY_HEALTH" then return true,v.hp or 100 end
        if name=="ENTITY::GET_ENTITY_MAX_HEALTH" then return true,v.max or 100 end
        if name=="ENTITY::GET_LAST_ENTITY_TO_DAMAGE_ENTITY" then return true,v.src end
        if name=="ENTITY::SET_ENTITY_MAX_HEALTH" then v.max=a[1]; return true end
        if name=="ENTITY::SET_ENTITY_HEALTH" then v.hp=a[1]; return true end
        if name=="PED::_IS_BLOODY" then return true,cosmetic[h]~=nil and not v.rejectBlood end
        if name=="PED::_SET_OVERRIDE_PED_DAMAGE_PACKS" then override[h]=a[1] or nil; return true end
        if name=="GRAPHICS::_ADD_BLOOD_POOLS_FOR_PED" then pools[h]=(pools[h] or 0)+1; return true end
        if name=="PED::_GET_BLOCKING_OF_NON_TEMPORARY_EVENTS" then return true,v.blocked==true end
        if name=="PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS" then v.blocked=a[1]; return true end
        if name=="PED::GET_PED_COMBAT_MOVEMENT" then return true,v.move or 1 end
        if name=="PED::SET_PED_COMBAT_MOVEMENT" then v.move=a[1]; return true end
        if name=="PED::GET_PED_COMBAT_RANGE" then return true,v.range or 1 end
        if name=="PED::SET_PED_COMBAT_RANGE" then v.range=a[1]; return true end
        if name=="WEAPON::GET_CURRENT_PED_WEAPON" then buffer.writeu32(a[1],0,v.held or (v.armed and 0x11111111 or 0x5595784F)); return true,true end
        if name=="WEAPON::SET_CURRENT_PED_WEAPON" then v.held=a[1]; v.armed=a[1]~=0x5595784F; return true end
        if name=="WEAPON::_IS_WEAPON_SELECTION_DISABLED_FOR_PED" then return true,locked[h]==true end
        if name=="WEAPON::_DISABLE_WEAPON_SELECTION_FOR_PED" then locked[h]=true; return true end
        if name=="WEAPON::_ENABLE_WEAPON_SELECTION_FOR_PED" then locked[h]=nil; return true end
        if name=="TASK::SET_PED_DESIRED_MOVE_BLEND_RATIO" then desired[h]=a[1]; return true end
        if name=="TASK::_CLEAR_PED_DESIRED_MOVE_BLEND_RATIO" then desired[h]=nil; return true end
        if name=="PED::SET_PED_MIN_MOVE_BLEND_RATIO" then minMove[h]=a[1]; return true end
        if name=="PED::_CLEAR_PED_MIN_MOVE_BLEND_RATIO" then minMove[h]=nil; return true end
        if name=="TASK::TASK_GO_TO_ENTITY" then expect(sig=="h,h,i32,f32,f32->" and a[2]==3500,"bounded pursuit native"); expect(not v.armed,"infected pursue unarmed"); acted[h]={type="chase",target=a[1]}; return true end
        if name=="PED::APPLY_PED_DAMAGE_PACK" then cosmetic[h]=a[1]; shade[h]=a[3]; bloodCalls[h]=(bloodCalls[h] or 0)+1; expect(a[1]==0xFA2CAD42 and a[2]==0 and a[3]==1.0,"verified cosmetic pack must not request health damage"); return true end
        if name=="PED::_CLEAR_PED_SPECIFIC_DAMAGE_PACK" then expect(a[1]==cosmetic[h],"only applied pack cleared"); cleared[h]=true; return true end
        if name=="PED::SET_PED_MOVE_RATE_OVERRIDE" then v.rate=a[1]; return true end
        if name=="PED::_CLEAR_PED_MOVE_RATE_OVERRIDE" then v.rate=nil; return true end
        if name=="TASK::_TASK_FLEE_PED_ADVANCED" then acted[h]={type="flee",target=a[1]}; return true end
        if name=="VEHICLE::SET_VEHICLE_DENSITY_MULTIPLIER_THIS_FRAME" or name=="VEHICLE::SET_RANDOM_VEHICLE_DENSITY_MULTIPLIER_THIS_FRAME" then return true end
        if name=="ENTITY::GET_ENTITY_SPEED" then return true,0 end
        if name=="VEHICLE::IS_VEHICLE_DRIVEABLE" then return true,true end
        if name=="VEHICLE::SET_VEHICLE_FORWARD_SPEED" then v.pulse=a[1]; return true end
        if name=="PED::SET_PED_MAX_MOVE_BLEND_RATIO" then speeds[h]=a[1]; return true end
        if name=="PED::_CLEAR_PED_MAX_MOVE_BLEND_RATIO" then speeds[h]=nil; return true end
        if name=="TASK::TASK_COMBAT_PED" then expect(sig=="h,h,i32,i32,i32,u32->" and a[4]==6500,"bounded combat task ABI"); acted[h]={type="fight",target=a[1]}; return true end
        if name=="TASK::TASK_FLEE_PED" then expect(sig=="h,h,i32,u64->","patched flee ABI"); acted[h]={type="flee",target=a[1]}; return true end
        if name=="PED::IS_PED_IN_COMBAT" then return true,acted[h]~=nil and acted[h].type=="fight" and acted[h].target==a[1] end
        if name=="PED::IS_PED_FLEEING" then return true,acted[h]~=nil and acted[h].type=="flee" end
        if name=="TASK::CLEAR_PED_TASKS" then acted[h]=nil; return true end
        if name=="ENTITY::IS_ENTITY_ON_SCREEN" then return true,true end
        if name=="ENTITY::IS_ENTITY_OCCLUDED" then return true,false end
        if name=="GRAPHICS::GET_SCREEN_COORD_FROM_WORLD_COORD" then
            expect(sig=="v3,buf,buf->b","world screen projection ABI")
            -- h is first coordinate, a[1],a[2] are y,z
            buffer.writef32(a[3],0,0.5); buffer.writef32(a[4],0,0.5); return true,true
        end
        error("unexpected outbreak native "..name)
    end
    local mode=O.new(faux,c,function() end,mod("fieldkit_response"))
    local setting=Settings.defaults()
    expect(not setting.outbreak and setting.outbreakShare==50,"outbreak is opt-in; 50% default")
    setting.outbreak=true; setting.outbreakCrowdAudio=false; setting.outbreakDefense=0; setting.outbreakRobberies=false; setting.outbreakElites=false
    local function observe(n,gameplay,level)
        for _=1,n do mode:tick(0.1,p,true,setting,false,gameplay,level); mode:receive(p,handles) end
    end
    observe(60,true)
    function aud.stats()
        local voices,stops,keeps,female,male,deaths,boss=0,0,0,0,0,0,0
        for _,v in ipairs(aud.tokens) do
            if v=="keep" then keeps+=1
            elseif v=="stop" then stops+=1
            else
                local id,l,rr=tonumber(v:sub(1,2)),tonumber(v:sub(3,5)),tonumber(v:sub(6,8))
                expect(id and id<=14 and l<=100 and rr<=100 and l+rr>0,"valid bounded audio gains")
                if id>=3 and id<=6 then female+=1 elseif id<=2 then male+=1 elseif id==7 or id==8 then deaths+=1 elseif id==9 then boss+=1 end
                if people[p].x==0 and #handles>5 then expect(rr>l,"actors on camera right pan right") end
                voices+=1
            end
        end
        return {voices=voices,stops=stops,keeps=keeps,female=female,male=male,deaths=deaths,boss=boss}
    end
    aud.first=aud.stats()
    expect(aud.errors==0 and aud.first.voices>0 and aud.first.voices<=7 and aud.first.keeps>0 and aud.first.female>0 and aud.first.male>0,"different infected vocalize with a global cadence and heartbeat")
    expect(requests>0 and mode.count==6 and mode.humans==6,"50% of 12 eligible NPCs")
    expect(mode.records[armed] and not mode:isInfected(armed),"armed survivor remains human")
    for _,h in ipairs({missionPed,companion,driver,animal,body,player2}) do expect(not mode.records[h] and not acted[h] and not cosmetic[h],"excluded ped unaffected") end
    local zf,hf,run,visual=0,0,0,0
    local roles,variants={},{}
    for h,rec in pairs(mode.records) do
        roles[h]=rec.role
        local a=acted[h]
        if rec.role=="zombie" then
            expect(a and (a.type=="fight" or a.type=="chase") and (a.target==p or not mode:isInfected(a.target)),"infected targets human or player only")
            zf+=1; expect(cosmetic[h]~=nil,"infected receives cosmetic pack request"); variants[speeds[h]]=true; visual+=1; expect(people[h].rate==2,"2x movement override"); expect(locked[h] and override[h] and people[h].blocked,"infected weapon selection locked, blood override and ambient events blocked")
        elseif a then
            expect(mode:isInfected(a.target),"survivor action targets infected only")
            if a.type=="fight" then hf+=1 else run+=1 end
        end
    end
    expect(zf==6 and hf>=1 and run>=1 and visual==6 and #mode.markers>0,"infected combat, defensive humans, fleeing humans, projected markers")
    local function size(t) local c=0; for _ in pairs(t) do c+=1 end; return c end
    expect(size(variants)>=2 and size(speeds)==6,"multiple movement variants and shambler/runner caps")
    observe(20,true)
    for h,role in pairs(roles) do expect(mode.records[h].role==role,"no role flicker on rescans") end
    aud.beforePause=aud.stats().voices
    observe(12,false)
    aud.afterPause=aud.stats()
    expect(aud.beforePause==aud.afterPause.voices and aud.afterPause.stops>0,"audio stops during UI pause")
    setting.outbreakAudioVolume=0; observe(20,true)
    expect(aud.stats().voices==aud.afterPause.voices,"zero volume silences audio")
    setting.outbreakAudioVolume=70; setting.outbreakAudio=false; observe(20,true)
    expect(aud.stats().voices==aud.afterPause.voices,"audio toggle silences audio")
    setting.outbreakCrowdAudio=true; observe(100,true)
    do
        local crowd=0
        for _,v in ipairs(aud.tokens) do local id=tonumber(v:sub(1,2)); if id and id>=10 then crowd+=1 end end
        expect(crowd>0 and crowd<=2,"panic crowd sample cadence")
    end
    setting.outbreakCrowdAudio=false; setting.outbreakAudio=true
    expect(mode.active and mode.count==6,"UI pause preserves roles")
    mode:tick(0.1,p,false,setting,false,true)
    expect(not mode.active and size(acted)==0 and size(mode.records)==0 and size(cleared)>0 and size(speeds)==0 and size(locked)==0 and size(override)==0 and size(desired)==0,"mission boundary releases matching tasks, weapons, movement and cosmetics")
    setting.outbreak=false; mode:tick(0.1,p,true,setting,false,true)
    expect(not mode.active,"disabled mode does not operate")
    setting.outbreak=true; setting.outbreakShare=100; setting.outbreakLimit=10; setting.outbreakHealth=3
    setting.outbreakSpeed=1; setting.outbreakNoWanted=true; setting.outbreakWeather=2; setting.outbreakLoot=100
    local drops=0; mode.onLoot=function(loc,roll) expect(type(loc.x)=="number","corpse coordinates"); drops+=1 end
    local sheltered=handles[1]; people[sheltered].inside=true
    observe(60,true)
    expect(mode.count<=10 and not mode:isInfected(sheltered),"limit and protected inside NPC")
    expect(wantedCap==0 and weather,"controlled wanted and weather")
    local infected
    for h,rec in pairs(mode.records) do if rec.role=="zombie" then infected=h; expect(people[h].max==300 and speeds[h]==3,"health and fast preset") end end
    expect(infected~=nil,"infected selected for test")
    people[p].hp=90; people[p].src=infected; observe(3,true)
    expect(mode.exposure==10,"verified damage source increases infection")
    mode:treat(6); expect(mode.exposure==4,"medical treatment reduces infection")
    people[p].inside=true; observe(30,true)
    for h,a in pairs(acted) do if mode:isInfected(h) then expect(a.target~=p and a.target~=sheltered,"safe interior actors not targeted") end end
    people[infected].dead=true; observe(30,true); expect(drops==1,"single corpse loot roll")
    observe(20,true); expect(drops==1,"corpse not repeatedly rewarded")
    local resetZombie
    for h,rec in pairs(mode.records) do if rec.role=="zombie" then resetZombie=h end end
    mode:tick(0.1,p,false,setting,false,true)
    expect(wantedCap==5 and not weather and (not resetZombie or people[resetZombie].max==100),"world and health cleanup")
    print("PASS 0.9.3 Outbreak: density cap, safe interiors, verified infection, one-shot loot, speed, health and world cleanup")
    -- Fresh cohort: player shoots, night widens detection, and survival meters drain.
    people[infected].dead=false; people[infected].hp=100; people[infected].max=100
    people[p].inside=false; people[p].shooting=true; people[sheltered].inside=false
    setting.outbreakShare=50; setting.outbreakMinimum=0; setting.outbreakLimit=40; setting.outbreakHealth=1; setting.outbreakNoWanted=false; setting.outbreakWeather=0
    setting.outbreakSpeed=2; setting.outbreakElites=false; setting.outbreakRespawn=false; setting.outbreakReanimate=false
    hour=22; observe(60,true)
    expect(mode.nightActive and mode.noiseUntil and mode.clock<mode.noiseUntil,"night and gunfire sensing")
    for h,rec in pairs(mode.records) do if rec.role=="zombie" then expect(rec.target==p,"recent gunfire attracts infected") end end
    expect(mode.hunger<100 and mode.hydration<100,"survival needs tick only during gameplay")
    mode:feed("food",20); mode:feed("drink",20); expect(mode.hunger==100 and mode.hydration==100,"food and water replenish independent meters")
    people[p].shooting=false
    local startCount=mode.count; local lost
    for h,rec in pairs(mode.records) do if rec.role=="zombie" then lost=h; break end end
    aud.beforeDeath=aud.stats().deaths
    people[lost].dead=true; observe(40,true); expect(mode.count==startCount-1,"replacement off prevents new infected")
    expect(aud.stats().deaths==aud.beforeDeath+1,"nearby infected death plays one death clip")
    setting.outbreakRespawn=true; observe(40,true); expect(mode.count>=startCount-1,"ambient replacement maintains density")
    setting.outbreakHordes=true; mode.hordeAt=mode.clock+0.1; observe(40,true); expect(mode.horde and mode.count>=startCount,"horde raises local target density")
    -- Human death reanimation is one request, not repeated on the same corpse.
    setting.outbreakHordes=false; setting.outbreakReanimate=true; setting.outbreakRespawn=false
    local victim
    for h,rec in pairs(mode.records) do if rec.role=="human" and not rec.armed and rec.canConvert then victim=h; break end end
    expect(victim~=nil,"eligible survivor for reanimation")
    people[victim].dead=true; observe(75,true)
    expect(revives==1 and not people[victim].dead and mode:isInfected(victim),"dead ambient survivor reanimated and becomes infected")
    people[victim].dead=true; observe(60,true); expect(revives==1,"infected corpse cannot repeatedly rise")
    -- Force a deterministic boss candidate (roll is handle-derived).
    mode:tick(0.1,p,false,setting,false,true)
    local boss
    for n=100,240 do
        local h=string.rep(string.char(n),16); local roll=17
        for i=1,#h do roll=(roll*137+string.byte(h,i))%2147483647 end
        if math.floor(roll/100)%100<2 then boss=add(n,1); break end
    end
    expect(boss~=nil,"deterministic boss candidate")
    local nearby=add(250,2,{inside=false})
    handles={boss,nearby}; people[p].x=35
    -- Single boss is the only eligible infected at 50%; guarantee the other is armed.
    people[nearby].armed=true
    setting.outbreakShare=50; setting.outbreakElites=true; setting.outbreakGlow=true; setting.outbreakEliteFire=true
    setting.outbreakReanimate=false; setting.outbreakRespawn=true; setting.outbreakObjectives=true
    observe(60,true,1001)
    expect(mode:isInfected(boss) and mode.records[boss].special=="boss","boss special variant")
    expect(aud.stats().boss>0,"elite/boss uses deeper growl")
    expect(highlight[boss] and highlight[boss][1]==1,"boss gold highlight")
    expect(people[boss].rate==4,"4x boss movement override"); expect(people[boss].max==750,"level and boss health scaling")
    expect(people[nearby].onFire and fireStarts>=1 and acted[boss].target==nearby,"boss ignites NPC and fights NPC instead of distant player")
    mode.objectiveKills=9; local objectiveDrop=false
    mode.onLoot=function(_,_,special) if special=="objective" then objectiveDrop=true end end
    people[boss].dead=true; people[boss].killer=p; observe(30,true,1001)
    expect(objectiveDrop and mode.objectiveKills==0,"verified tenth kill completes survival objective")
    mode:tick(0.1,p,false,setting,false,true)
    print("PASS 0.9.3 survival: gunfire, night, nutrition, horde, reanimation, boss glow/ignition, NPC targeting and objective loot")

    -- 0.9.4 regression: minimum applies independently of percent, nearby
    -- actors don't starve behind recurrent scan resets, and failed blood reads
    -- are retried instead of reported as success.
    setting.outbreakShare=5; setting.outbreakMinimum=5; setting.outbreakRespawn=true
    setting.outbreakReanimate=true; setting.outbreakElites=false; setting.outbreakObjectives=false
    setting.outbreakBlood=true; setting.outbreakBloodTrails=true; setting.outbreakTrafficLaws=false
    setting.outbreakHordes=false; setting.outbreakSpeed=2; setting.outbreakHealth=1
    people[p].x=0; people[p].src=nil; people[p].shooting=false
    handles={}
    local bloodyFail=add(11,4,{rejectBlood=true})
    local closeActors={bloodyFail}
    for i=12,15 do table.insert(closeActors,add(i,7+i*0.4)) end
    add(16,67); add(17,71)
    local crashDriver=add(18,20,{vehicle=true}); local car=string.rep("V",16)
    vehicles[car]={x=20,driver=crashDriver,model=0x1234,rules=true,avoid=false}; people[crashDriver].car=car
    local protected=add(19,18,{vehicle=true}); local ownedCar=string.rep("Q",16)
    vehicles[ownedCar]={x=18,driver=protected,model=0x2345,rules=true,avoid=false}; people[protected].car=ownedCar; people[p].car=ownedCar
    local lawBefore=trafficRestores
    observe(90,true)
    expect(mode.count>=5 and mode.nearCount==5,"minimum five nearby with low percent")
    expect(densityCalls>0,"frame-scoped density boost while under minimum")
    expect(bloodCalls[bloodyFail]>=3 and override[bloodyFail] and highlight[bloodyFail] and highlight[bloodyFail][1]==0.8,"repeated full-strength blood request and crimson fallback")
    expect(size(pools)>0,"bounded native pools requested")
    expect(mode.trafficCount==1 and trafficRequests>0 and vehicles[car].rules==false and vehicles[car].avoid==true,"traffic panic changed road NPC driver only")
    expect(vehicles[ownedCar].rules and not vehicles[ownedCar].avoid,"player passenger vehicle untouched")
    for _,h in ipairs(closeActors) do expect(acted[h] and locked[h],"all near infected serviced across repeated scans") end
    local inf=closeActors[2]
    people[inf].armed=true; people[inf].held=0x11223344
    observe(25,true)
    expect(mode:isInfected(inf) and not people[inf].armed and people[inf].held==0x5595784F and locked[inf],"newly armed infected remains zombie, holsters, and re-locks")
    -- Victim may die inside a crashed car. Wait for them to be outside.
    local beforeRevive=revives
    people[crashDriver].dead=true
    observe(20,true)
    expect(revives==beforeRevive,"no resurrection inside a vehicle")
    people[crashDriver].vehicle=false; people[crashDriver].car=nil
    observe(40,true)
    expect(revives==beforeRevive+1 and mode:isInfected(crashDriver),"observed crash corpse rises when outside")
    expect(trafficRestores>lawBefore and vehicles[car].rules and not vehicles[car].avoid,"departed driver traffic flags restored")
    -- Re-enable traffic laws on a still-active vehicle: normal flags and
    -- wander task must be restored immediately without resetting the horde.
    people[p].car=nil; people[protected].vehicle=true
    observe(20,true)
    expect(mode.trafficCount>=1 and not vehicles[ownedCar].rules,"a newly eligible driver panics")
    setting.outbreakTrafficLaws=true; observe(2,true)
    expect(mode.trafficCount==0 and vehicles[ownedCar].rules and not vehicles[ownedCar].avoid and people[protected].wander==14.0,"traffic on restores flags and compliant AI wander")
    expect(mode.active and mode.count>=5,"traffic change does not reset zombies")
    mode:tick(0.1,p,false,setting,false,true)
    setting.outbreakShare=0
    observe(30,true)
    expect(mode.count==0,"explicit zero density overrides minimum")
    mode:tick(0.1,p,false,setting,false,true)
    print("PASS 0.9.5 audio: distinct voices, cadence, stereo pan, death clip, elite growl, UI silence, mute, toggle")
    print("PASS 0.9.4 Outbreak: minimum nearby, service cursor, blood retries/override/glow/trails, unarmed enforcement, escape routing, player vehicle guards, crash reanimation and traffic restoration")
    print("PASS 0.9.2 Outbreak: 50% eligible population, explicit cross-faction combat, fleeing survivors, exclusion guards, varied cosmetics, markers, stable roles and cleanup")
end
-- Existing control panel keeps keyboard and controller pages in the same
-- positions; Q from General opens the new seventh tab directly.
do
    step("F6"); for i=1,4 do step() end
    step("Q"); expect(has("Outbreak mode") and has("Infected population (%)"),"new outbreak tab")
    step("ENTER"); expect(stored.settings_v1.outbreak==true and stored.settings_v1.outbreakShare==50,"outbreak toggle persists")
    step("DOWN"); step("RIGHT"); expect(stored.settings_v1.outbreakShare==55,"outbreak percentage slider")
    step("LEFT"); expect(stored.settings_v1.outbreakShare==50,"restore 50 percent")
    step("UP"); step("ENTER"); expect(stored.settings_v1.outbreak==false,"disable toggle persists")
    step("F6"); for i=1,4 do step() end
    print("PASS 0.9.2 Outbreak: seventh F6/pause settings tab, toggle and density persistence")
end

do
    local function togglePayment(want)
        step(); step("F6"); for i=1,4 do step() end
        step("E")
        local idx=0
        for i,row in ipairs(Settings.groups[2]) do if row[1]=="payBuckMe" then idx=i;break end end
        expect(idx>0,"payment setting exists")
        for i=1,idx-1 do step("DOWN") end
        if stored.settings_v1.payBuckMe~=want then step("ENTER") end
        expect(stored.settings_v1.payBuckMe==want,"modern payment setting persisted")
        step("ESCAPE");step()
    end
    togglePayment(true)
    bank=100; local oldWallet=wallet
    step("F8"); for i=1,4 do step("E") end
    expect(has("WHOLESALE DEALER") and has("PAY: BUCK ME"),"Lab renders payment account")
    local before=activePack().supplies.cocaine or 0
    rejectBankPackSave=true; step("ENTER"); rejectBankPackSave=false
    expect(bank==100 and wallet==oldWallet and (activePack().supplies.cocaine or 0)==before,"failed save refunds BUCK ME only")
    step("ENTER")
    expect(bank==88 and wallet==oldWallet and activePack().supplies.cocaine==before+1,"BUCK ME purchase debits bank only")
    bank=0; step("ENTER")
    expect(bank==0 and wallet==oldWallet and activePack().supplies.cocaine==before+1,"no automatic wallet fallback")
    step("F8")
    togglePayment(false)
    expect(stored.settings_v1.payBuckMe==false,"wallet setting restored")
    print("PASS 0.9.3 BUCK ME debit, exact refund, persistence, independent wallet and no fallback")
end
print("ALL FIELDKIT OFFLINE TESTS PASSED")

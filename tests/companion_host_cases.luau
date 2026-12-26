local function previewCompanion(label)
    if not CAPTURE_PREVIEW then return end
    local w,h=viewportW,viewportH
    viewportW,viewportH=1600,900
    drawOps={};captureDraws=true;step();captureDraws=false
    for _,op in ipairs(drawOps) do
        local fields={}
        for i,v in ipairs(op) do fields[i]=tostring(v):gsub("|","/"):gsub("\n"," ") end
        print("COMPANION_"..label.."|"..table.concat(fields,"|"))
    end
    viewportW,viewportH=w,h
end
-- Exercises the actual new tab input, render, native call and persistence paths.
step("F6");tab("CONTROL CENTER")
for i=1,7 do step("F6");tab("CONTROL CENTER") end
step();step("F6");noPage()
step("F6");noPage() -- held second press cannot toggle it again
step();step("F6");tab("CONTROL CENTER")
for i=1,3 do step() end
for i=1,7 do step("DOWN") end
step("ENTER");expect(stored.settings_v1.combatInventory==true,"enable combat inventory setting")
step("ESCAPE");noPage();step()

-- Wanted activity can assert the mission flag. Only personal inventory is
-- allowed through that explicit opt-in override; unrelated tabs stay locked.
extra.wanted=3;mission=true;equipped=0
step(nil,{"RB","Y"});tab("LIVE INVENTORY")
for i=1,4 do step(nil,{"RB","Y"});tab("LIVE INVENTORY") end
hp-=1;step();tab("LIVE INVENTORY")
local baseNative=nativeEquip
step("ENTER");hp-=1;step()
for i=1,9 do step();tab("LIVE INVENTORY") end
expect(equipped==W and nativeEquip==baseNative+1,"inventory equips while player is hurt/wanted")
step("TAB");tab("LIVE INVENTORY")
step(nil,"B");noPage()
step(nil,"Y");noPage()
step(nil,{"RB","Y"});tab("LIVE INVENTORY")
step();extra.wanted=0;step();noPage();mission=false;hp+=2
-- A temporary flinch/fall queues, without opening in unsafe movement.
falling=true;step(nil,{"LB","Y"});noPage()
falling=false;step();tab("LIVE INVENTORY")
step("ESCAPE");noPage()
print("PASS F6 held-key debounce, L1/R1 + Triangle both orders, wanted-only inventory, damage/equip and temporary movement queue")

-- Buy an actual checked model through the UI. No charge until its newly
-- created entity is read back and claimed.
extra.testAnimals=true;wallet=100000
step("C");tab("LIVE CHARACTER PROFILE")
for i=1,6 do step("TAB") end
tab("FIELDKIT / PETS")
for i=1,15 do step() end
expect(has("53 MODELS") and has("American alligator") and has("AVAILABLE"),"catalog displays real model candidates and labels")
local pk="fieldkit.pets.072B3FF4"
local Store=mod("fieldkit_party_store")
local function petPage()
    return assert(Store.decode(assert(storyBlobs[pk..".000001"]),1))
end
local cash=wallet
extra.spawnClaimed=true;extra.requireFarSpawn=true
step("ENTER")
expect(wallet==cash and extra.spawnCount==0,"pet purchase is deferred before entity confirmation")
for i=1,35 do step();tab("FIELDKIT / PETS") end
expect(wallet==cash-15000 and extra.spawnCount==1 and storyBlobs[pk]=="FIELDKIT_PARTY_1|1","mission-tagged animal bought once even when original near ring is blocked")
extra.spawnClaimed=false;extra.requireFarSpawn=false
-- Actual main-script priority wiring, using offline Lua's upvalue inspection.
-- A paused background job exists while the companion tab is open; a request
-- must release it without touching any established units or debiting cash.
if debug and debug.getupvalue then
    local x
    for i=1,80 do local name,value=debug.getupvalue(tickfn,i);if not name then break end;if name=="X" then x=value;break end end
    expect(x~=nil,"main state accessible in Lua53 regression")
    local bg=x.outbreak.hordeSpawn
    local response=x.outbreak.response
    local air=x.aviation
    local ownedUnits=response.units
    local ownedFlights=air.units
    bg.job={stage="load",hash="0xFBC06C02C6060292",street=true}
    response.job={stage="load",kind="guard",hash="0xFBC06C02C6060292"}
    air.job={stage="load",kind="helicopter",hash="0xFBC06C02C6060292"}
    local oldCash=wallet
    x.pets:purchase(hashModel("crr_alligator_american_m_00"))
    expect(x.pets.pending and not bg.job and not response.job and not air.job and response.units==ownedUnits and air.units==ownedFlights and wallet==oldCash,"pet purchase releases paused background jobs only")
    x.pets:cancelPending("Test cleanup")
    print("PASS pet priority: paused horde/response/aviation jobs unblocked; existing unit tables and balance preserved")
end
expect(petPage()[1].level==1 and has("DEPLOYED") and has("OWNED  1"),"pet roster and live status display")
local firstPet
for h,a in pairs(extra.animals) do if a.claimed and not a.human then firstPet=h end end
expect(firstPet and extra.animals[firstPet].damageable==false and has("1/1 PROTECTED"),"new pet invulnerable by default with readback")
-- Simulate an attempted world hit; the mock respects the engine damage flag.
native.call("ENTITY::SET_ENTITY_HEALTH","h,i32,u64,u64,b,b->",firstPet,0,"0x0000000000000000","0x0000000000000000",false,false)
expect(not extra.animals[firstPet].dead,"protected pet cannot be killed by normal simulated damage")
-- Same live actor, no despawn or replacement when toggling protection.
step(nil,"Y");expect(stored.settings_v1.petInvincible==false and extra.animals[firstPet].damageable==true and has("INVINCIBILITY OFF"),"Pet toggle restores original damage flag")
extra.refuseDamageWrite=true
step("RMB");expect(stored.settings_v1.petInvincible==true and extra.animals[firstPet].damageable==true and has("0/1 PROTECTED"),"refused native not shown as protected")
extra.refuseDamageWrite=false
for i=1,15 do step() end
expect(extra.animals[firstPet].damageable==false and has("1/1 PROTECTED"),"periodic readback retries protection")
extra.animals[firstPet].damageable=true
for i=1,15 do step() end
expect(extra.animals[firstPet].damageable==false,"protection reasserted after engine flag reset")
print("PASS pet protection default, controller and mouse toggle, readback refusal and retry")

step("LEFT");step("E");step("E");step("ENTER")
expect(petPage()[1].level==2 and wallet==cash-15500,"train pet increases persisted level and debits exact cash")
for i=1,5 do step() end
expect(has("LV 2 / 100") and has("+0.20% DAMAGE"),"pet rank and live passive bonus displayed")
previewCompanion("PETS")
step("ESCAPE");noPage()
equipped=W
for i=1,12 do step() end
expect(extra.followCount>0 and damageMods[W] and damageMods[W]>1,"deployed pet follows and applies weapon damage bonus")
-- Recall, then redeploy without buying it again.
step("C");for i=1,6 do step("TAB") end;tab("FIELDKIT / PETS")
step("LEFT");step("E");step("ENTER")
expect(not petPage()[1].armed and extra.releaseCount>=1 and extra.animals[firstPet].damageable==true,"release retains ownership and restores original damage flag")
cash=wallet;step("Q");step("ENTER")
for i=1,50 do step() end
expect(wallet==cash and petPage()[1].armed and extra.spawnCount==2 and has("DEPLOYED") and has("1/1 PROTECTED"),"summon respawns original roster entry protected with no charge")
-- A destructive action needs confirmation. Kill persists fallen status.
step("Q");step("ENTER")
expect(petPage()[1].state=="A","first kill confirm cannot mutate")
extra.refusePetKill=true
step("ENTER");for i=1,40 do step() end
expect(petPage()[1].state=="A" and has("1/1 PROTECTED"),"unconfirmed manual kill restores protection")
extra.refusePetKill=false
step("ENTER");step("ENTER");for i=1,6 do step() end
expect(petPage()[1].state=="F" and has("FALLEN"),"confirmed manual kill bypasses protection, stores fallen status")
step("Q");step("ENTER");step("ENTER")
expect(petPage()[1].state=="D","abandon removes pet from active roster")
-- Failure paths. Shop returns to first candidate. A failed spawn cannot debit.
step("RIGHT");cash=wallet;extra.refuseSpawn=true
step("ENTER");for i=1,28 do step() end
expect(wallet==cash and #petPage()==1,"spawn refusal doesn't charge")
extra.refuseSpawn=false;extra.rejectPetSave=true
step("ENTER");for i=1,45 do step() end
expect(wallet==cash and #petPage()==1,"save failure refunds pet purchase")
extra.rejectPetSave=false
step("ENTER");for i=1,45 do step() end
expect(#petPage()==2 and petPage()[2].state=="A" and wallet==cash-15000,"pet purchase resumes normally after failure")
step("ESCAPE");noPage()
-- Character switch and reload must not copy a pet's roster to another character.
charId=0xF9F016D4;for i=1,30 do step() end
step("C");for i=1,6 do step("TAB") end;tab("FIELDKIT / PETS")
expect(has("OWNED  0"),"other character owns independent pet roster")
step("ESCAPE");charId=0x072B3FF4;for i=1,40 do step() end
step("C");for i=1,6 do step("TAB") end;tab("FIELDKIT / PETS")
expect(has("OWNED  1"),"saved pet roster restored after character switch")
step("ESCAPE");noPage()
print("PASS pet tab: icons/catalog, confirmed purchase, level/training, passive damage, follow, recall/redeploy, confirmed death, abandonment, refusal/refund, per-character persistence")

-- Garage live vehicle discovery and all exposed service controls.
extra.vise100={["VISE::_GET_VEHICLE_MOD_KIT_HASH"]=true,["VISE::_GET_VEHICLE_MOD_KIT_GROUP_COUNT"]=true,["VISE::_GET_VEHICLE_PLATE_TEXT"]=true,["VISE::_SET_VEHICLE_PLATE_TEXT"]=true};extra.plate="TEST123"
extra.hasCar=true;extra.driving=true;inVehicle=true
for i=1,6 do step() end
extra.driving=false;inVehicle=false;for i=1,5 do step() end
step("C");for i=1,7 do step("TAB") end
tab("FIELDKIT / GARAGE")
for i=1,5 do step() end
expect(has("1 TRACKED") and has("Vehicle 00ABCDEF") and has("55%") and has("60%") and has("180 km/h") and has("DIRT 0.70"),"vehicle details are live native data")
expect(has("PLATE TEST123") and has("KIT 12345678") and has("GROUPS 6"),"VISE 1.0 garage metadata")
previewCompanion("GARAGE")
step("RIGHT");step("ENTER");expect(extra.carHealth==1 and extra.body==1 and extra.tank==1,"repair readback")
step("DOWN");step("ENTER");expect(extra.dirt==0,"wash readback")
step("DOWN");step("ENTER");expect(not extra.tyres and has("REINFORCED"),"tyre toggle readback")
step("DOWN");step("ENTER");expect(has("TIER 1 / 5"),"tune increment")
step("ENTER");step("DELETE");expect(has("TIER 1 / 5"),"tune decrement")
step("DOWN");step("ENTER");expect(extra.locked==2,"door lock readback")
step("DOWN");step("ENTER");expect(extra.running,"engine on readback")
step("DOWN");step("ENTER");expect(extra.plate=="FK000001","verified new plate")
step("ENTER");expect(extra.plate=="TEST123","verified original plate restoration")
extra.vise100=nil;extra.plate=nil
step("ESCAPE");noPage()
extra.driving=true;inVehicle=true;for i=1,10 do step() end
expect(math.abs(driveTorque-1.05)<.001,"actual native vehicle power modifier composed with existing effects")
extra.driving=false;inVehicle=false;for i=1,10 do step() end
expect(math.abs(driveTorque-1)<.001,"driving modifier restored on exit")
extra.hasCar=false;for i=1,7 do step() end
step("C");for i=1,7 do step("TAB") end;tab("FIELDKIT / GARAGE")
expect(has("NOT STREAMED"),"vehicle identity invalidates when no longer streamed")
step("ESCAPE");noPage()
for _,l in ipairs(log) do expect(not l:find("Runtime error;",1,true) and not l:find("HUD failed:",1,true),"no runtime/render exceptions: "..l) end
print("PASS Garage: live vehicle identity/discovery, stats/images, repair/wash/reinforced tyres, tuning +/-, lock/engine and safe restoration")

-- Open Party and select the + entry; no nearby NPC is required. Creator-owned
-- mission-tagged recruits are accepted only by exact new identity.
wallet=1000000
for _,tier in ipairs(mod("fieldkit_recruit_catalog")) do
    for _,name in ipairs(tier.models) do
        local m=mod("fieldkit_party_store").hash(name) or hashModel(name)
        extra.models[m]=true;extra.recruitModels[m]=tier.id
    end
end
step("C");for i=1,5 do step("TAB") end;tab("YOUR PARTY")
for i=1,7 do step() end
expect(has("RECRUIT NPC") and has("CIVILIAN") and has("POLICE") and has("MILITARY") and has("$10000"),"three direct recruitment choices")
local partyKey="fieldkit.party.072B3FF4"
local function recruits()return assert(Store.decode(assert(storyBlobs[partyKey..".000001"]),1)) end
local cash=wallet;local spawns=extra.spawnCount
step("ENTER");expect(wallet==cash,"recruit charge deferred")
for i=1,45 do step();tab("YOUR PARTY") end
expect(wallet==cash-10000 and #recruits()==1 and extra.spawnCount==spawns+1,"civilian recruit purchased from + row while tab stays open")
step("DOWN");step("ENTER");for i=1,45 do step() end
expect(wallet==cash-10000-45000 and #recruits()==2,"police price scales from successful civilian purchase")
step("DOWN");step("ENTER");for i=1,45 do step() end
expect(wallet==cash-10000-45000-130000 and #recruits()==3,"military direct purchase scalable price")
local before=wallet;extra.refuseSpawn=true;step("ENTER");for i=1,45 do step() end
expect(wallet==before and #recruits()==3,"creation refusal cannot charge")
extra.refuseSpawn=false
-- User log: original civilian IDs all reject, only an ordinary reinforcement
-- model confirmed in the supplied log validates. The + action still works.
local candidate="0xFBC6586561543E14"
for _,name in ipairs(mod("fieldkit_recruit_catalog")[1].models) do
    local m=Store.hash(name) or hashModel(name)
    extra.models[m]=m==candidate
end
step("UP");step("UP");local money=wallet;local count=extra.spawnCount
step("ENTER");for i=1,45 do step() end
expect(wallet==money-40000 and #recruits()==4 and recruits()[4].model==candidate and extra.spawnCount==count+1,"live-log civilian fallback succeeds after old catalog models reject")
previewCompanion("PARTY")
step(nil,"Y")
expect(stored.settings_v1.party==false and has("PARTY OFF") and #recruits()==4,"Party toggle stops deployment while retaining roster")
step("RMB")
expect(stored.settings_v1.party==true and has("PARTY ON") and #recruits()==4,"Party toggle can be re-enabled from same tab")
step("ESCAPE");noPage()
for _,l in ipairs(log) do expect(not l:find("Runtime error;",1,true) and not l:find("HUD failed:",1,true) and not l:find("temporarily paused after error",1,true),"no unexpected error: "..l) end
print("PASS direct recruits: civilian/police/military pricing, spawn in open tab, ownership, storage and refusal")
extra.loadingScreen=true
for i=1,3 do step() end
expect(has("LOADING"),"confirmed loading screen draws slideshow")
extra.loadingScreen=false
for i=1,3 do step() end
expect(not has("LOADING"),"loading art clears outside loading screen")
extra.initialLoading=true
for i=1,3 do step() end
expect(has("LOADING"),"initial loading flag draws slideshow")
extra.initialLoading=false
for i=1,3 do step() end
step("F6");tab("CONTROL CENTER")
for i=1,3 do step() end
-- General setting is the last row after the eleven existing rows.
for i=1,11 do step("DOWN") end
expect(has("Loading screen artwork"),"new artwork setting is visible")
step("ENTER");expect(stored.settings_v1.loadingArt==false,"art toggle persists")
step("DOWN");expect(has("Pet invincibility"),"pet toggle visible in General settings")
step("ENTER");expect(stored.settings_v1.petInvincible==false,"General switch persists pet protection")
step("ENTER");expect(stored.settings_v1.petInvincible==true,"General switch enables pet protection")
step("ESCAPE");noPage()
extra.loadingScreen=true
for i=1,3 do step() end
expect(not has("LOADING"),"disabled loading art does not draw")
extra.loadingScreen=false
print("PASS loading artwork integrated in HUD and persisted control center")

-- The bind is appended to old settings schema, not inserted in a native ASI
-- positional slot. Check the legacy controller inventory slot is unchanged.
local defs=mod("fieldkit_settings")
local excluded={unbreakable=true,party=true,pets=true,garage=true,combatInventory=true,outbreakUfoModels=true,outbreakCorpses=true,outbreakStreetThrash=true,outbreakArcadeElites=true,worldSecurity=true,airTrafficEnabled=true,airTrafficRate=true,airCrashes=true,airCrashChance=true,loadingArt=true,petInvincible=true,autoAmmo=true,weaponDrops=true,lootDebug=true,lootMarkers=true,weaponDropChance=true,outbreakSpawnDistance=true}
for i=6,#defs.groups do for _,row in ipairs(defs.groups[i]) do expect(defs.nativeExcluded[row[1]],"new controls stay out of native schema");excluded[row[1]]=true end end
for _,k in ipairs({"outbreakMorality","outbreakPartner","outbreakEnemies"}) do excluded[k]=true end
local legacyRows=0
for _,g in ipairs(defs.groups) do for _,r in ipairs(g) do if not excluded[r[1]] then legacyRows+=1 end end end
for i=1,6 do step() end
expect(#extra.pauseSnapshot==legacyRows+2*(#defs.actions-1),"native pause snapshot width unchanged")
local oldIndex=legacyRows+#defs.actions
local bindValue=table.find(defs.padOptions,stored.settings_v1.bindPads.inventory)
expect(extra.pauseSnapshot[oldIndex]==bindValue,"existing controller field stays at old index")
step("F6");for i=1,3 do step() end
for i=1,5 do step("E") end
tab("CONTROLLER")
step("UP");expect(has("Party menu"),"new party bind in controller settings")
step("ENTER");for i=1,3 do step() end
step(nil,"LB");expect(stored.settings_v1.bindPads.partyMenu=="RB+DPAD_DOWN","capture waits for chord second button")
step(nil,{"LB","X"});expect(stored.settings_v1.bindPads.partyMenu=="LB+X","controller chord remap persisted")
for i=1,3 do step() end
step("ESCAPE");noPage()
step(nil,{"RB","DPAD_DOWN"});noPage()
step(nil,{"LB","X"});tab("YOUR PARTY")
step("ESCAPE");noPage()
print("PASS controller bind capture and remapped party shortcut; legacy native schema preserved")

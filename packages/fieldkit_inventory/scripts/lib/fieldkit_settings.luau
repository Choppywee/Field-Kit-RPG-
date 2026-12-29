-- FieldKit control center: persistent schema, bind capture, categorized feature controls.
local S={}
S.Toggle=require("@/fieldkit_toggle_ui")
local F=require("@/fieldkit_fracture_config")
S.Fracture=F
-- Later Luau-only additions must not shift compiled pause-fallback indices.
S.nativeExcluded={karmaHud=true,effectsHUD=true,extraGoods=true,sideEffects=true,unbreakable=true,party=true,pets=true,garage=true,combatInventory=true,outbreakUfoModels=true,outbreakCorpses=true,outbreakStreetThrash=true,outbreakArcadeElites=true,worldSecurity=true,airTrafficEnabled=true,airTrafficRate=true,airCrashes=true,airCrashChance=true,loadingArt=true,petInvincible=true,partyInvincible=true,autoAmmo=true,weaponDrops=true,lootDebug=true,lootMarkers=true,weaponDropChance=true,outbreakSpawnDistance=true}
S.pages={"GENERAL","INVENTORY","PROGRESSION","POWERS","KEYBOARD","CONTROLLER","OUTBREAK","SOUNDTRACK","FRACTURED","CAMERA","MOVEMENT","LOOT","LANGUAGE","ADD-ONS","TABS"}
S.groups={
    {
        {"enabled","FieldKit master switch","Suspend the mod; retain all saved items and points."},
        {"freeRoam","Free roam only","Story view protects missions; medical care is available in safe gameplay. Off allows other live actions."},
        {"showInventory","Inventory menu","Show and allow the inventory shortcut."},
        {"showCharacter","Character menu","Show and allow the character screen."},
        {"party","Survivor party","Recruit civilian allies and deploy your saved roster in free roam."},
        {"pets","Pet management","Purchase, train and deploy animals from a persistent roster."},
        {"garage","Live garage","Track driven vehicles and enable verified vehicle services and tuning."},
        {"combatInventory","Inventory during combat","Keep inventory open when hurt or wanted; pursuit may override the mission flag for Inventory only."},
        {"showLab","FieldKit Lab","Show and allow the upgrade menu."},
        {"phoneTile","Lab phone app","Register the phone app when enabled."},
        {"notifications","General notifications","Show FieldKit gameplay messages."},
        {"loadingArt","Loading screen artwork","Rotate original FieldKit art during detected loading screens."},
        {"petInvincible","Pet invincibility","Protect owned deployed pets from normal engine damage; manual Kill remains available."},
        {"trauma","Advanced medical","Optional persistent regional injuries; simulated hit location, native HP intact."},
        {"traumaExpanded","Expanded medical","Blood reserve, internal trauma, wound infections, prosthetics and research drops."},
        {"traumaBleeding","Injury bleeding","Untreated wounds deteriorate and drain native health every five seconds."},
        {"traumaFractures","Injury fractures","Severe limb injuries require splints."},
        {"traumaPenalties","Injury penalties","Damaged legs slow running; injured arms reduce melee power."},
        {"traumaHUD","Body condition HUD","Small real-time injury silhouette next to the minimap."},
        {"implants","LAZARUS implants","Enable installed biomechanical enhancements and implant purchasing."},
        {"contracts","Enable Contracts","Repeatable cash contracts using the existing world and save systems."},
        {"contractHUD","Contract objective HUD","Show tracked contract progress and completion banners."},
        {"contractMap","Contract map markers","Mark the tracked objective if supported by VISE."},
        {"radiation","Radiation mode","Outdoor radiation depletes health unless a mask has filter life."},
        {"radDust","Radiation weather","Use native weather during radiation mode."},
        {"radSevere","Severe radiation weather","Use a supported native hurricane or thunderstorm instead of fog."},
        {"radNpcDamage","Radiation affects NPCs","Exposed non-infected ambient humans lose health; radiation victims do not reanimate."},
        {"radNpcRadius","NPC radiation radius (m)","Nearby outdoor civilians affected by radiation.",15,85,5},
        {"radIntensity","Radiation intensity","Higher intensity accelerates dose and filter drain.",1,5,1},
        {"radHUD","Radiation HUD","Show radiation exposure and filter status during gameplay."},
        {"partyInvincible","Party invincibility","Protect owned deployed companions from native damage."},
    },
    {
        {"replace","Replace weapon wheel","Use FieldKit instead of the stock wheel."},
        {"physicalWheel","Tab / shoulder wheel shortcut","Allow additional stock wheel input."},
        {"weapons","Weapon management","Show weapons and allow slot changes."},
        {"clothing","Clothing and armor","Show clothing and allow changes."},
        {"backpack","Backpack / ground cache","Access persistent supplies, ammo and dropped stacks."},
        {"medical","Medical / food items","Show stock medical and food items."},
        {"shop","Supply shop","Buy supplies for the backpack."},
        {"locker","Weapon locker / trunk","Show stock locker and trunk handoff."},
        {"favorites","Favorites","Show favorites and allow marking items."},
        {"weaponDrops","Random enemy weapon drops","Hostile deaths can leave individually rolled firearms in Nearby."},
        {"lootDebug","Loot diagnostics","Rate-limited death, registration and collection results in vise.log."},
        {"lootMarkers","Ground loot markers","Show nearby colored weapon and ammo cache labels in the world."},
        {"weaponDropChance","Weapon drop chance (%)","Chance for ordinary hostile deaths; infected roll once per 2–3 kills.",0,100,5},
        {"effectsHUD","Active consumables","Show timed effects separately from loot."},
        {"extraGoods","Expanded supplies","Include new goods in Shop and ordinary supply drops."},
        {"sideEffects","Consumable penalties","Apply indicated melee or hydration penalties."},
        {"autoAmmo","Auto-load on-hand ammo","Fill compatible carried weapons from saved reserve in Inventory; overflow stays in pack."},
        {"payBuckMe","Pay with BUCK ME","Off = wallet; on = BUCK ME. Applies to FieldKit purchases."},
    },
    {
        {"xp","Experience system","Enable XP from damage, kills and completed quests."},
        {"xpHud","XP bar","Show the green top-edge progression bar."},
        {"xpNotices","XP notifications","Show bottom XP / level-up messages."},
        {"rpgEffects","RPG native stat effects","Apply allocated stats in free roam."},
        {"xpRate","XP gain multiplier","Scale new XP awards.",0.25,10,0.25},
        {"levelCap","Level and attribute cap","Up to 5,000; existing progress never erased.",1000,5000,100},
        {"karmaHud","Karma HUD","Show the bottom karma bar without changing karma progression."},
    },
    {
        {"powers","Clothing upgrades","Enable equipped clothing effects."},
        {"flight","Flight","Allow upgraded footwear flight."},
        {"jump","Jump upgrade","Allow footwear jump boost."},
        {"armor","Armor upgrades","Apply clothing damage resistance."},
        {"unbreakable","Unbreakable body armor","Restore worn vest protection using native armor zones."},
        {"punch","Glove upgrade","Apply clothing punch multiplier."},
        {"combat","Weapon upgrades / perks","Master control for weapon effects."},
        {"explosive","Explosive ammo","Allow purchased explosive ammunition."},
        {"weaponDamage","Weapon damage","Allow purchased weapon damage tier."},
        {"rocket","Rocket blast","Allow purchased rocket radius effects."},
        {"lightning","Lightning","Allow purchased elemental lightning."},
        {"fire","Incendiary","Allow purchased fire effects."},
        {"force","Force push","Allow purchased impact force push."},
        {"workshop","Weapon workshop","Allow persistent per-weapon stat tuning."},
        {"dealers","Dealer tabs and selling","Enable FieldKit trade goods."},
        {"pickup","Proximity pickup","Show verified native objects nearby."},
        {"carry","Expanded longarm capacity","Request 50 longarm slots (native limit)."},
        {"ghost","Invisibility","Allow purchased ghost perk."},
        {"flightHud","Flight HUD","Show flight instructions."},
        {"combatHud","Combat HUD","Show active perk indicators."},
    },
    {
        {"outbreak","Outbreak mode","Convert eligible ambient pedestrians into infectious melee enemies."},
        {"outbreakShare","Infected population (%)","Target share of nearby eligible NPCs; armed humans stay human.",0,100,5},
        {"outbreakDefense","Civilian fighters (%)","Share of unarmed survivors who defend instead of flee.",0,100,5},
        {"outbreakBlood","Bloodied appearance (experimental)","Apply full blood pack, enable native pack override, verify and refresh."},
        {"outbreakMarkers","Infected markers","Show red labels over nearby visible infected."},
        {"outbreakHud","Outbreak HUD","Show current infected and survivor population."},
        {"outbreakSpawnDistance","Minimum zombie spawn distance (m)","New ambient conversions and reinforcement spawns stay at least this far away; existing infected can approach.",15,65,5},
        {"outbreakLimit","Maximum active zombies","Maximum managed nearby zombies; subject to streamed population.",10,100,5},
        {"outbreakSpeed","Zombie speed","0 = brisk, 1 = sprint, 2 = mixed running. Movement-rate override is separate.",0,2,1},
        {"outbreakHealth","Zombie health multiplier","Scale verified maximum health for infected peds.",1,10,1},
        {"outbreakInfection","Infection","Track player exposure to verified infected damage; medical supplies treat it."},
        {"artifactDrops","Artifacts of Lazarus","Enable artifact drops and automatic collection."},
        {"artifactNormal","Normal artifact drop (%)","Chance per regular infected death.",0,100,.25},
        {"artifactFast","Fast artifact drop (%)","Chance per fast infected death.",0,100,.25},
        {"artifactElite","Elite artifact drop (%)","Chance per elite infected death.",0,100,.25},
        {"artifactBoss","Boss artifact drop (%)","Chance per boss death.",0,100,.25},
        {"artifactHunt","Fracture artifact drop (%)","Chance per verified Fracture boss death.",0,100,.25},
        {"outbreakCards","Collectible cards","Enable Leonida Wilds card drops and automatic nearby collection."},
        {"outbreakCardNormal","Normal card drop (%)","Chance per standard infected death.",0,100,1},
        {"outbreakCardFast","Fast card drop (%)","Chance per fast infected death.",0,100,1},
        {"outbreakCardElite","Elite card drop (%)","Chance per elite infected death.",0,100,1},
        {"outbreakCardBoss","Boss card drop (%)","Chance per boss death.",0,100,1},
        {"outbreakLoot","Loot probability (%)","Chance an infected death creates a recoverable supply cache.",0,100,5},
        {"outbreakPolice","Infected police","Off = police defend; on = eligible unarmed police can be infected."},
        {"outbreakMilitary","Infected military","Off = recognized military defend; on = eligible unarmed military can be infected."},
        {"outbreakNoWanted","Disable wanted system","Temporarily cap wanted level at zero during Outbreak."},
        {"outbreakWeather","Apocalyptic weather","0 = game, 1 = fog, 2 = storm, 3 = overcast.",0,3,1},
        {"outbreakFactions","Survivor factions","Assign survivors to factions; standing changes with confirmed player kills."},
        {"outbreakFactionWar","Faction warfare","Persistent rival wars, territory disputes and ceasefires; Chaos mode overrides allegiance."},
        {"outbreakChaos","Chaos mode","Survivors fight each other as well as infected."},
        {"outbreakXP","Outbreak XP multiplier","Overrides standard XP multiplier while Outbreak is active.",0.25,10,0.25},
        {"outbreakSafe","Indoor safe zones","Exclude verified interior occupants from Outbreak task targets."},
        {"outbreakRobberies","Ambient robbery encounters","Occasional simulated armed confrontations; no stock robbery scripts."},
        {"outbreakNoise","Gunfire attraction","Nearby infected prioritize the player after a shot."},
        {"outbreakNight","Night activity","Infected detect targets further away at night."},
        {"outbreakRespawn","Replace lost infected","Convert newly streamed ambient NPCs to maintain the target density."},
        {"outbreakReanimate","Dead NPCs reanimate","Observed nearby human corpses rise quickly once; includes crash victims."},
        {"outbreakSurvival","Hunger and hydration","Independent survival meters; eating and drinking replenish them."},
        {"outbreakScaling","Level-scaled infected","Small health increases based on your character level."},
        {"outbreakElites","Elite and boss infected","Rare tougher infected with improved supply drops."},
        {"outbreakArcadeElites","Street Thrash elite variants","With elites and Street Thrash enabled, new arcade infected join the elite/boss pool; regular NPC elites remain."},
        {"outbreakGlow","Elite and boss glow","Purple elites and gold bosses use native entity highlights."},
        {"outbreakEliteFire","Elite ignition","Elites can ignite nearby outdoor NPC combat targets."},
        {"outbreakHordes","Horde encounters","Larger hordes: ambient conversion plus bounded VISE reinforcements during free roam."},
        {"outbreakStreetThrash","Street Thrash zombie appearances","Try the three minigame model identifiers on new horde recruits."},
        {"outbreakCorpses","Persistent corpses","Keep up to 48 nearby confirmed dead ambient NPCs; release beyond 150 m or on disable."},
        {"outbreakUfoModels","Experimental UFO appearances","Try catalog UFO-related models for horde recruits. Appearance is unverified."},
        {"outbreakObjectives","Survival objectives","Kill 10 infected to earn a supply-cache reward."},
        {"outbreakMinimum","Minimum nearby infected","Target minimum when density is above zero; limited by eligible nearby peds.",0,20,1},
        {"outbreakTrafficLaws","NPCs obey traffic laws","Off = panic driving, escape routes and reduced traffic avoidance."},
        {"outbreakBloodTrails","Infected blood trails","Request bounded native blood pools near visible infected."},
        {"outbreakAudio","Zombie vocalizations","Play distinct local growls, screams and death sounds."},
        {"outbreakAudioVolume","Outbreak sound volume (%)","Volume for supplied zombie and crowd effects; 0 mutes.",0,100,5},
        {"outbreakRunRate","Infected movement rate (x)","Native movement-rate override for ordinary infected.",1,4,1},
        {"outbreakBossRate","Boss movement rate (x)","Native movement-rate override for bosses.",1,4,1},
        {"outbreakPanic","Civilian panic","Nearby unarmed survivors flee at a sprint."},
        {"outbreakCrowdAudio","Crowd panic sounds","Play local supplied crowd screams near groups fleeing infected."},
        {"outbreakTrafficChaos","Traffic chaos intensity","0 = no boost, 1 = moderate, 2 = high, 3 = extreme. Requires traffic laws off.",0,3,1},
        {"outbreakAmbulances","Ambulance response","Fast siren-enabled medical vehicles respond around infected."},
        {"outbreakPoliceResponse","Police response","Police patrols intercept infected when police infection is off."},
        {"outbreakFireResponse","Fire truck response","Fire trucks respond to observed burning vehicles."},
        {"outbreakCheckpoints","Military checkpoints","Military units arrive at local road checkpoints when military infection is off."},
        {"outbreakReinforcements","Emergency reinforcements","Request bounded additional emergency vehicles and crews through VISE."},
        {"worldSecurity","Simulated six-star activity","Patrols, military checkpoints, helicopters and fighter jets without changing your actual wanted level."},
        {"airTrafficEnabled","Additional commercial flights","Spawn supported local civilian aircraft during free roam."},
        {"airTrafficRate","Commercial flight frequency (x)","Target multiplier for flight requests, subject to streaming and engine budgets.",1,10,1},
        {"airCrashes","Random aircraft failures","Roll each eligible airborne plane once, then delay selected failures by five seconds."},
        {"airCrashChance","Aircraft failure chance (%)","Probability per eligible non-player aircraft; ignored when failures are off.",0,100,1},
        {"outbreakPartner","Protect story partner group","Keep the active story partner in their group with a reversible native flag."},
        {"outbreakMorality","Lock criminal profile","Preserve each lead’s current score and condition during Outbreak free roam."},
        {"outbreakEnemies","Infected enemy relationships","Use a dedicated hostile group and restore the original relationship on release."},
    }
}
local music={
    {"musicEnabled","Custom soundtrack","Play one local MP3 through the FieldKit Music bridge."},
    {"musicVolume","Soundtrack volume (%)","Changes only the custom track.",0,100,5},
    {"musicLoop","Loop soundtrack","Restart after the end with a short fade."},
    {"musicSlot","Select MP3","plugins / fieldkit-soundtrack / 01.mp3 through 20.mp3",1,20,1},
    {"musicRadio","Pause for vehicle radio","Uses the tuned station as a proxy. Calibrate below if radio off is still detected."},
    {"musicAmbient","Pause for local music","Nearby vehicle stations and your saved music zones. No general audio detector."},
    {"musicIn","Fade in","Seconds to reach the selected volume.",0,100,5},
    {"musicOut","Fade out","Seconds to fade before pausing in place.",0,100,5},
    {"musicDelay","Resume delay","Seconds all music sources must remain clear.",0,100,5},
    {"musicRadius","Zone radius (m)","Distance around a saved venue. Adds 2 m on exit.",3,50,1},
    {"musicZone","Mark / remove venue","Enter near a speaker or venue. Repeat in that zone to remove."},
    {"musicCal","Learn radio OFF","Turn the vehicle radio OFF before pressing Enter. Reset defaults to clear."},
    {"musicScore","Native score suppression","Unavailable in this SDK. Master audio and game volume remain untouched."},
    {"musicReset","Restore soundtrack defaults","Resets playback and radio calibration. Keeps venue locations."},
}
table.insert(S.groups,music)
table.insert(S.groups,F.rowsList)
S.camera=require("@/fieldkit_camera")
-- Camera ownership is independent of optical presets.
S.cameraMenu={{"viseView","Leave camera to VISE","Pauses FieldKit overrides. Use VISE > Camera > First-Person View."}}
for _,row in ipairs(S.camera.body.rows) do table.insert(S.cameraMenu,row) end
for _,row in ipairs(S.camera.rows) do table.insert(S.cameraMenu,row) end
for _,k in ipairs({"artifactDrops","artifactNormal","artifactFast","artifactElite","artifactBoss","artifactHunt","outbreakCards","outbreakCardNormal","outbreakCardFast","outbreakCardElite","outbreakCardBoss"}) do S.nativeExcluded[k]=true end
for _,k in ipairs({"implants","trauma","traumaExpanded","traumaBleeding","traumaFractures","traumaPenalties","traumaHUD"}) do S.nativeExcluded[k]=true end
S.nativeExcluded.radiation=true;S.nativeExcluded.radDust=true;S.nativeExcluded.radSevere=true;S.nativeExcluded.radNpcDamage=true;S.nativeExcluded.radNpcRadius=true;S.nativeExcluded.radIntensity=true;S.nativeExcluded.radHUD=true;S.nativeExcluded.contracts=true;S.nativeExcluded.contractHUD=true;S.nativeExcluded.contractMap=true;S.nativeExcluded.viseView=true;S.nativeExcluded.outbreakFactions=true;S.nativeExcluded.outbreakFactionWar=true
table.insert(S.groups,S.cameraMenu)
for _,row in ipairs(S.camera.rows) do S.nativeExcluded[row[1]]=true end
for _,row in ipairs(S.camera.body.rows) do S.nativeExcluded[row[1]]=true end
S.buildRows={
 {"building","Building","Allow new placement and editing. Existing structures remain saved."},
 {"buildClip","Allow clipping","Skip player and overlapping pivot checks. Does not test mesh boundaries."},
 {"buildGuide","Placement guide","Show the placement controls."},
 {"buildAlpha","Preview opacity","Alpha applied to new preview objects.",50,250,10},
 {"buildRange","Maximum placement distance","Camera distance in metres.",5,40,5},
 {"buildStream","Streaming distance","Load within this distance and remove 30 m farther away.",50,180,10},
 {"buildRadius","Shelter radius","Outbreak spawn exclusion in metres. Guard patrol is separate.",5,30,5},
 {"buildMax","Placed object limit","Does not remove existing objects.",16,64,8},
 {"buildTurn","Turn speed","Degrees per second.",15,180,15},
 {"buildFine","Fine speed (%)","Fraction of movement when precision is held.",5,50,5},
 {"buildRest","Rest hours","Set the game clock forward while resting.",1,10,1},
 {"buildAuto","Auto close gates","Close when you move clear."},
 {"buildDelay","Close delay (s)","Delay before checking for clearance.",5,60,5},
 {"buildLock","Lock after auto close","Require manual unlock."},
}
table.insert(S.groups,S.buildRows)
for _,row in ipairs(S.buildRows) do S.nativeExcluded[row[1]]=true end
for _,row in ipairs(F.rowsList) do S.nativeExcluded[row[1]]=true end
S.nativeExcluded.outbreakPartner=true;S.nativeExcluded.outbreakMorality=true;S.nativeExcluded.outbreakEnemies=true
for _,row in ipairs(music) do S.nativeExcluded[row[1]]=true end
S.movement={
 {"wallWalk","Wall climbing","Hold your grip shortcut facing a solid surface."},
 {"wallCost","Climbing stamina","Spend native stamina on ascent. Learns observed running drain."},
 {"civDensity","Civilian density request","Ambient spawner only. Engine limits and low frame rate protection apply.",1,100,1},
}
S.pickups={
 {"autoGuns","Weapon pickup","0 Manual / 1 Trade / 2 Keep via native inventory",0,2,1},
 {"gunReach","Pickup radius (metres)","Within the normal pickup range.",1,3,1},
 {"gunTier","Minimum rarity","1 Stock / 2 Enhanced / 3 Special / 4 Elite / 5 Ascendant / 6 Legendary / 7 Ascended",1,7,1},
 {"gunDuplicates","Collect repeated models","Includes models held in trade inventory."},
 {"gunLegend","Collect Legendary weapons","Include Legendary drops in automatic pickup."},
 {"gunNotice","Weapon pickup notices","Show confirmed automatic collections."},
 {"gunSound","Pickup sound","Use the VISE notification cue after confirmed pickup."},
 {"gunRetry","Full inventory retry (seconds)","Leave uncollected items in place. Delay another keep attempt.",2,30,1},
}
S.languages={{"language","Interface language","LEFT / RIGHT TO CHANGE LANGUAGE",1,9,1}}
for _,g in ipairs({S.movement,S.pickups,S.languages}) do
 table.insert(S.groups,g)
 for _,row in ipairs(g) do S.nativeExcluded[row[1]]=true end
end
S.tabRows={
 {"tab_character","CHARACTER SHEET","Hide this tab without disabling its gameplay."},
 {"tab_medical","MEDICAL","Hide this tab without disabling its gameplay."},
 {"tab_talents","TALENTS","Hide this tab without disabling its gameplay."},
 {"tab_inventory","INVENTORY","Hide this tab without disabling its gameplay."},
 {"tab_shop","SHOP","Hide this tab without disabling its gameplay."},
 {"tab_finance","FINANCE","Hide this tab without disabling its gameplay."},
 {"tab_party","PARTY","Hide this tab without disabling its gameplay."},
 {"tab_pets","PETS","Hide this tab without disabling its gameplay."},
 {"tab_garage","GARAGE","Hide this tab without disabling its gameplay."},
 {"tab_codex","CODEX","Hide this tab without disabling its gameplay."},
 {"tab_weaponupgrades","WEAPON UPGRADES","Hide this tab without disabling its gameplay."},
 {"tab_clothingupgrades","CLOTHING UPGRADES","Hide this tab without disabling its gameplay."},
 {"tab_hideout","HIDEOUT","Hide this tab without disabling its gameplay."},
 {"tab_building","BUILDING","Hide this tab without disabling its gameplay."},
 {"tab_factions","FACTIONS","Hide this tab without disabling its gameplay."},
 {"tab_intel","INTEL","Hide this tab without disabling its gameplay."},
 {"tab_contracts","CONTRACTS","Hide this tab without disabling its gameplay."},
 {"tab_research","RESEARCH","Hide this tab without disabling its gameplay."},
 {"tab_implants","IMPLANTS","Hide this tab without disabling its gameplay."},
}
table.insert(S.groups,S.tabRows)
for _,row in ipairs(S.tabRows) do S.nativeExcluded[row[1]]=true end
function S.badge(k,v)
 if k=="language" then return ({"English","简体中文（中国／新加坡）","Deutsch","Español","Français","Русский","繁體中文（台灣）","繁體中文（香港／澳門）","한국어"})[v] end
 if k=="autoGuns" then return ({"Manual","Trade","Keep"})[v+1] end
end
function S.musicDefaults(c)
    c.musicEnabled=true;c.musicVolume=40;c.musicLoop=true;c.musicSlot=1
    c.musicRadio=true;c.musicAmbient=true;c.musicIn=20;c.musicOut=15;c.musicDelay=10;c.musicRadius=12
    c.musicZone=false;c.musicCal=false;c.musicReset=false;c.musicScore=false;c.musicOffHash=0
end
S.actions={
    {"inventory","Inventory","I","LB+Y","game"},
    {"character","Character","C","LS","game"},
    {"lab","FieldKit Lab","F8","RB+DPAD_UP","game"},
    {"settings","Control center","F6","LB+DPAD_LEFT","game"},
    {"flight","Flight / land","F7","RB+RS","game"},
    {"ghost","Invisibility","F10","LB+LS","game"},
    {"trade","Trade with targeted civilian","G","RB+DPAD_RIGHT","game"},
    {"stop","Emergency stop","F11","LB+DPAD_DOWN","game"},
    {"context","Item context","RMB","Y","menu"},
    {"confirm","Use / confirm","ENTER","A","menu"},
    {"back","Close / back","ESCAPE","B","menu"},
    {"remove","Remove / drop","DELETE","X","menu"},
    {"prev","Previous local category","Q","LT","menu"},
    {"next","Next local category","E","RT","menu"},
    {"up","Menu up","UP","DPAD_UP","menu"},
    {"down","Menu down","DOWN","DPAD_DOWN","menu"},
    {"left","Menu left","LEFT","DPAD_LEFT","menu"},
    {"right","Menu right","RIGHT","DPAD_RIGHT","menu"},
    {"search","Inventory search","/","NONE","menu"},
    {"locker","Weapon locker","K","NONE","menu"},
    {"sort","Inventory sort","T","NONE","menu"},
    {"favorite","Mark favorite","V","NONE","menu"},
    {"holster","Holster weapon","H","NONE","menu"},
    {"pageup","Previous inventory page","PAGEUP","NONE","menu"},
    {"pagedown","Next inventory page","PAGEDOWN","NONE","menu"},
    {"forward","Flight forward","W","NONE","flight"},
    {"backward","Flight backward","S","NONE","flight"},
    {"strafeLeft","Flight left","A","NONE","flight"},
    {"strafeRight","Flight right","D","NONE","flight"},
    {"ascend","Flight ascend / jump","SPACE","RT","flight"},
    {"descend","Flight descend","CTRL","LT","flight"},
    {"boost","Flight boost","SHIFT","A","flight"},
    {"partyMenu","Party menu","P","RB+DPAD_DOWN","game"},
}
S.nativeActions=#S.actions-1
table.insert(S.actions,#S.actions,{"camReset","Reset camera","F9","NONE","game"})
table.insert(S.actions,#S.actions,{"wallGrip","Wall / fence grip (hold)","J","RB+X","game"})
S.build={}
for _,a in ipairs({
 {"ENTER","Place","A"},{"N","Next prop","Y"},{"J","Copy target","X"},{"M","Shelter","LS"},
 {"BACKSPACE","Undo","RB+X"},{"R","Redo","RB+A"},{"G","Grid","RS"},{"SHIFT","Fine","RB"},
 {"LEFT","Rotate left","DPAD_LEFT"},{"RIGHT","Rotate right","DPAD_RIGHT"},{"UP","Farther","DPAD_UP"},{"DOWN","Closer","DPAD_DOWN"},
 {"I","Raise","RT"},{"K","Lower","LT"},{"O","Guard type","LB+X"},{"L","Post guard","LB+A"},{"U","Undo guard","LB+B"},
 {"D","Duplicate last","RB+LS"},{"V","Move last","RB+RS"},{"F4","Placement toggle / exit","B"}
}) do
 local id="build"..a[1];S.build[a[1]]=id
 if id=="buildD" then a[1]="H" end
 table.insert(S.actions,#S.actions,{id,"Build / "..a[2],a[1],a[3],"build"})
end
-- Contextual actions use the same saved binding tables without changing
-- legacy native pause indices. NONE is assignable where no free button exists.
for _,a in ipairs({
 {"tabPrev","Main tab previous","NONE","LB","tabs"},
 {"tabNext","Main tab next","TAB","RB","tabs"},
 {"talentOpen","Character / talents","T","Y","character"},
 {"questConfirm","Character / quest XP","Q","NONE","character"},
 {"questCancel","Character / cancel quest XP","X","NONE","character"},
 {"talentPrev","Talents / previous branch","Z","LT","talents"},
 {"talentNext","Talents / next branch","V","RT","talents"},
 {"talentFilter","Talents / filter","F","Y","talents"},
 {"talentRespec","Talents / respec","R","X","talents"},
 {"talentPrestige","Talents / prestige","P","RS","talents"},
 {"shopSort","Shop / sort","T","RS","shop"},
 {"shopTextSearch","Shop / text entry","NONE","LS","shop"},
 {"shopAmmoDown","Shop / custom ammo decrease","NONE","X","shop"},
 {"buildScan","Building / scan nearby prop","T","LS","buildingMenu"},
 {"buildFavorite","Building / favorite","V","RS","buildingMenu"},
}) do table.insert(S.actions,#S.actions,a) end
S.keyOptions={"NONE"}
for i=65,90 do table.insert(S.keyOptions,string.char(i)) end
for i=0,9 do table.insert(S.keyOptions,tostring(i)) end
for i=1,12 do table.insert(S.keyOptions,"F"..i) end
for _,k in ipairs({"SPACE","CTRL","SHIFT","ALT","TAB","ENTER","ESCAPE","BACKSPACE","DELETE","INSERT","HOME","END","PAGEUP","PAGEDOWN","UP","DOWN","LEFT","RIGHT","RMB","LMB","/","-","=","[","]",";",",","."}) do table.insert(S.keyOptions,k) end
S.padOptions={"NONE","A","B","X","Y","LB","RB","LT","RT","LS","RS","DPAD_UP","DPAD_DOWN","DPAD_LEFT","DPAD_RIGHT","START","BACK"}
for _,prefix in ipairs({"LB","RB"}) do
    for _,k in ipairs({"A","B","X","Y","LS","RS","DPAD_UP","DPAD_DOWN","DPAD_LEFT","DPAD_RIGHT","LB","RB","LT","RT"}) do
        if k~=prefix then table.insert(S.padOptions,prefix.."+"..k) end
    end
end
local function allowed(list,v) return type(v)=="string" and table.find(list,v)~=nil end
local walking={W=true,A=true,S=true,D=true}
local access={"inventory","character","settings","partyMenu"}
function S.hasAccess(cfg,skip,device)
    for _,id in ipairs(access) do
        if (not (skip==id and device=="keyboard") and cfg.bindKeys[id]~="NONE") or
           (not (skip==id and device=="controller") and cfg.bindPads[id]~="NONE") then return true end
    end
    return false
end
-- Clear only the chosen device; the other must retain access/navigation.
function S.clearBindings(cfg,device)
 local other=device=="keyboard" and cfg.bindPads or cfg.bindKeys
 local own=device=="keyboard" and cfg.bindKeys or cfg.bindPads
 if not other or not own then return false,"Bindings unavailable" end
 local accessible=false
 for _,id in ipairs(access) do if other[id] and other[id]~="NONE" then accessible=true end end
 if not accessible then return false,"Keep one access shortcut on the other device" end
 for _,id in ipairs({"up","down","left","right","confirm","back","prev","next"}) do
  if not other[id] or other[id]=="NONE" then return false,"Keep menu controls on the other device" end
 end
 for _,a in ipairs(S.actions) do own[a[1]]="NONE" end
 return true
end
local bindingPages={}
function S.bindingRows(device)
 if not bindingPages[device] then
  local list={}
  for _,a in ipairs(S.actions) do list[#list+1]=a end
  table.insert(list,#list,{"clearAllBindings",device=="keyboard" and "Clear all keyboard controls" or "Clear all controller controls"});bindingPages[device]=list
 end
 return bindingPages[device]
end
function S.defaults(previous)
    local cfg={}
    for _,group in ipairs(S.groups) do for _,r in ipairs(group) do cfg[r[1]]=r[4] and (r[1]=="xpRate" and 1 or 1000) or true end end
    S.musicDefaults(cfg);cfg.musicZones={};F.defaults(cfg)
    cfg.gunSound=false;cfg.gunRetry=8;cfg.language=1;cfg.autoGuns=1;cfg.gunReach=3;cfg.gunTier=1;cfg.civDensity=1;cfg.viseView=false;S.camera.reset(cfg);cfg.buildClip=false;cfg.buildAlpha=140;cfg.buildRange=40;cfg.buildStream=120;cfg.buildRadius=10;cfg.buildMax=64;cfg.buildTurn=90;cfg.buildFine=20;cfg.buildRest=6;cfg.buildAuto=false;cfg.buildLock=false
    cfg.radiation=false;cfg.radIntensity=1;cfg.radNpcRadius=55;cfg.trauma=false;cfg.traumaHUD=false;cfg.lootDebug=false
    cfg.physicalWheel=false
    cfg.payBuckMe=false
    cfg.weaponDropChance=100
    cfg.lootMarkers=false;cfg.outbreakSpawnDistance=60
    cfg.outbreakLimit=40
    cfg.outbreakMinimum=5
    cfg.outbreakAudioVolume=70
    cfg.outbreakRunRate=2
    cfg.outbreakBossRate=4
    cfg.outbreakTrafficChaos=3
    cfg.outbreakTrafficLaws=true
    cfg.outbreakSpeed=2
    cfg.outbreakHealth=1
    cfg.artifactNormal=.25;cfg.artifactFast=.5;cfg.artifactElite=3;cfg.artifactBoss=15;cfg.artifactHunt=25
    cfg.outbreakCardNormal=5;cfg.outbreakCardFast=8;cfg.outbreakCardElite=25;cfg.outbreakCardBoss=100
    cfg.outbreakLoot=50
    cfg.outbreakPolice=false
    cfg.outbreakMilitary=false
    cfg.outbreakNoWanted=false
    cfg.outbreakWeather=0
    cfg.outbreakChaos=false
    cfg.outbreakXP=1
    cfg.outbreakRobberies=true
    cfg.outbreakHordes=false
    cfg.outbreakUfoModels=false
    cfg.outbreakStreetThrash=true
    cfg.outbreakArcadeElites=true
    cfg.outbreakCorpses=false
    cfg.outbreakObjectives=false
    cfg.worldSecurity=false
    cfg.airTrafficEnabled=false
    cfg.airTrafficRate=1
    cfg.airCrashes=false
    cfg.airCrashChance=5
    cfg.outbreak=false
    cfg.outbreakShare=50
    cfg.outbreakDefense=35
    cfg.bindKeys={}; cfg.bindPads={}
    for _,a in ipairs(S.actions) do cfg.bindKeys[a[1]]=a[3]; cfg.bindPads[a[1]]=a[4] end
    if type(previous)=="table" then
        for k,v in pairs(cfg) do if type(v)=="boolean" and type(previous[k])=="boolean" then cfg[k]=previous[k] end end
        for _,g in ipairs(S.groups) do for _,r in ipairs(g) do
            local v=previous[r[1]]
            if r[4] and type(v)=="number" and v==v then cfg[r[1]]=math.clamp(math.round(v/r[6])*r[6],r[4],r[5]) end
        end end
        for _,a in ipairs(S.actions) do
            local k=a[1]
            if type(previous.bindKeys)=="table" and allowed(S.keyOptions,previous.bindKeys[k]) then cfg.bindKeys[k]=previous.bindKeys[k] end
            if type(previous.bindPads)=="table" and allowed(S.padOptions,previous.bindPads[k]) then cfg.bindPads[k]=previous.bindPads[k] end
        end
    end
    if type(previous)=="table" then
        for _,device in ipairs({"bindKeys","bindPads"}) do
            local previousBinds=previous[device]
            if type(previousBinds)=="table" and previousBinds.wallGrip==nil then
                for _,a in ipairs(S.actions) do
                    if a[5]=="game" and a[1]~="wallGrip" and cfg[device][a[1]]==cfg[device].wallGrip then
                        cfg[device].wallGrip="NONE";break
                    end
                end
            end
            if type(previousBinds)~="table" or previousBinds.partyMenu==nil then
                for _,a in ipairs(S.actions) do
                    if a[1]~="partyMenu" and (a[5]=="game" or a[5]=="menu") and cfg[device][a[1]]==cfg[device].partyMenu then
                        cfg[device].partyMenu="NONE";break
                    end
                end
            end
        end
    end
    if type(previous)=="table" then
        local off=previous.musicOffHash
        if type(off)=="number" and off>=0 and off<4294967295 then cfg.musicOffHash=off end
        if type(previous.musicZones)=="table" then
            for i=1,math.min(32,#previous.musicZones) do
                local z=previous.musicZones[i]
                if type(z)=="table" and type(z.x)=="number" and type(z.y)=="number" and type(z.z)=="number" and math.abs(z.x)<100000 and math.abs(z.y)<100000 and math.abs(z.z)<100000 then table.insert(cfg.musicZones,{x=z.x,y=z.y,z=z.z}) end
            end
        end
    end
    cfg.musicScore=false
    F.sites(cfg,previous)
    for k in pairs(F.actions) do cfg[k]=false end
    -- Retain action IDs and move old walking-key assignments to unused build keys.
    local used={}
    for _,id in pairs(S.build) do used[cfg.bindKeys[id]]=true end
    for _,a in ipairs(S.actions) do
        local id=a[1]
        if a[5]=="build" and walking[cfg.bindKeys[id]] then
            for _,k in ipairs({"H","Z","C","F","T","Y","E","Q","B","X","1","2","3","4","5","6","7","8","9","0"}) do
                if not used[k] then cfg.bindKeys[id]=k;used[k]=true;break end
            end
        end
    end
    if type(previous)=="table" and type(previous.setupLocale)=="string" then cfg.setupLocale=previous.setupLocale end
    -- One-time upgrade from shipped B or legacy Shift; do not steal I from another game action.
    if type(previous)=="table" and not previous.inventoryKey158 and (cfg.bindKeys.inventory=="B" or cfg.bindKeys.inventory=="SHIFT") then
        S.setBind(cfg,"inventory","keyboard","I")
    end
    cfg.inventoryKey158=true
    -- Older/partial saves may already use a key that a new action defaults to.
    -- Prefer a valid saved non-default binding over an automatically introduced one.
    if type(previous)=="table" then
        for _,device in ipairs({"keyboard","controller"}) do
            local key=device=="keyboard" and "bindKeys" or "bindPads"
            local opts=device=="keyboard" and S.keyOptions or S.padOptions
            local index=device=="keyboard" and 3 or 4
            local old=type(previous[key])=="table" and previous[key] or {}
            local binds=cfg[key]
            for _,a in ipairs(S.actions) do
                local id=a[1]
                if binds[id]~="NONE" and (not allowed(opts,old[id]) or old[id]==a[index]) then
                    if not S.setBind(cfg,id,device,binds[id]) then
                        -- Retain old customized actions. Disable only the conflicting
                        -- default; required navigation gets a recovery key below.
                        binds[id]="NONE"
                        if id=="inventory" and device=="keyboard" then S.setBind(cfg,id,device,"B") end
                    end
                end
            end
        end
    end
    -- Restore one opener only if every direct screen binding is disabled.
    if not S.hasAccess(cfg) and not S.setBind(cfg,"character","keyboard","C") then
        for _,value in ipairs(S.keyOptions) do
            if value~="NONE" and S.setBind(cfg,"character","keyboard",value) then break end
        end
    end
    cfg.keyAudit159=true
    return cfg
end

-- An explicit install choice is consumed once, even if the player changes language later.
function S.applyLocaleRequest(cfg,request)
    if type(request)~="string" or #request~=34 or not request:match("^[1-9]:[0-9a-f]+$") or cfg.setupLocale==request then return false end
    cfg.language=tonumber(request:sub(1,1))
    cfg.setupLocale=request
    return true
end
function S.setBind(cfg,id,device,value)
    local list=device=="keyboard" and S.keyOptions or S.padOptions
    local binds=device=="keyboard" and cfg.bindKeys or cfg.bindPads
    if not allowed(list,value) or binds[id]==nil then return false,"Unsupported bind" end
    if device=="keyboard" and ((value=="F6" and id~="settings") or (value=="F11" and id~="stop")) then return false,"Reserved recovery shortcut" end
    local domain
    for _,a in ipairs(S.actions) do if a[1]==id then domain=a[5] end end
    if domain=="build" and device=="keyboard" and walking[value] then return false,"Reserved for walking" end
    if domain~="tabs" and (domain=="menu" or id=="partyMenu" or domain=="character" or domain=="talents" or domain=="shop" or domain=="buildingMenu") and ((value==binds.tabPrev or value==binds.tabNext) and value~="NONE") then
        return false,"Reserved main-tab shortcut"
    end
    if value~="NONE" then
        for _,a in ipairs(S.actions) do
            local partyConflict=(id=="partyMenu" and a[5]=="menu") or (a[1]=="partyMenu" and domain=="menu")
            local menuContext={menu=true,character=true,talents=true,shop=true,buildingMenu=true,tabs=true}
            local tabConflict=menuContext[domain] and menuContext[a[5]] and (domain=="tabs" or a[5]=="tabs")
            local core={up=true,down=true,left=true,right=true,confirm=true,back=true}
            local coreConflict=menuContext[domain] and menuContext[a[5]] and (core[id] or core[a[1]])
            if a[1]~=id and (a[5]==domain or partyConflict or tabConflict or coreConflict) and binds[a[1]]==value then return false,"Already bound: "..a[2] end
        end
    end
    if value=="NONE" and table.find(access,id) and not S.hasAccess(cfg,id,device=="keyboard" and "keyboard" or "controller") then return false,"Keep one access shortcut" end
    binds[id]=value
    return true
end
function S.recoveryKey(cfg,value,owner)
    for _,a in ipairs(S.actions) do
        if a[5]=="game" and a[1]~=owner and cfg.bindKeys[a[1]]==value then return false end
    end
    return true
end
function S.cycleBind(cfg,id,device,delta)
    local opts=device=="keyboard" and S.keyOptions or S.padOptions
    local binds=device=="keyboard" and cfg.bindKeys or cfg.bindPads
    local n=table.find(opts,binds[id]) or 1
    for i=1,#opts do
        n=(n-1+delta)%#opts+1
        local ok=S.setBind(cfg,id,device,opts[n])
        if ok then return true end
    end
    return false
end
function S.padMatch(bind,edge,held)
    if not bind or bind=="NONE" then return false end
    local a,b=bind:match("^(%w+)%+([%w_]+)$")
    if a then return held(a) and (edge(b) or (held(b) and edge(a))) end
    if bind~="LB" and bind~="RB" and (held("LB") or held("RB")) then return false end
    return edge(bind)
end
function S.capture(device,key,pad,held)
    if device=="keyboard" then
        for _,k in ipairs(S.keyOptions) do if k~="NONE" and k~="ESCAPE" and key(k) then return k end end
    else
        for _,k in ipairs(S.padOptions) do
            if k~="NONE" and k~="LB" and k~="RB" and not k:find("+",1,true) and pad(k) then
                if held("LB") then return "LB+"..k elseif held("RB") then return "RB+"..k else return k end
            end
        end
        if pad("LB") then return "LB" elseif pad("RB") then return "RB" end
    end
    return nil
end
local phrase={}
for row in ([[
Character|角色|Figur|Personaje|Personnage|Персонаж
Character Sheet|角色面板|Charakter|Personaje|Personnage|Лист персонажа
Talents|天赋|Talente|Talentos|Talents|Таланты
Inventory|物品栏|Inventar|Inventario|Inventaire|Инвентарь
Shop|商店|Laden|Tienda|Boutique|Магазин
Finance|财务|Finanzen|Finanzas|Finances|Финансы
Party|小队|Gruppe|Grupo|Équipe|Отряд
Pets|宠物|Tiere|Mascotas|Animaux|Питомцы
Garage|车库|Garage|Garaje|Garage|Гараж
Codex|图鉴|Kodex|Códice|Codex|Кодекс
Weapon upgrades|武器升级|Waffenmods|Mejorar armas|Améliorations|Улучшения оружия
Clothing upgrades|服装升级|Kleidung|Mejorar ropa|Tenues|Улучшения одежды
Building|建造|Bauen|Construir|Construction|Строительство
Settings|设置|Optionen|Ajustes|Réglages|Настройки
General|常规|Allgemein|General|Général|Общие
Progression|成长|Fortschritt|Progreso|Progression|Развитие
Powers|能力|Kräfte|Poderes|Pouvoirs|Способности
Keyboard|键盘|Tastatur|Teclado|Clavier|Клавиатура
Controller|手柄|Gamepad|Mando|Manette|Геймпад
Outbreak|疫情|Ausbruch|Brote|Épidémie|Вспышка
Soundtrack|音乐|Musik|Música|Musique|Музыка
Fractured|裂隙|Risse|Fisuras|Failles|Разломы
Camera|相机|Kamera|Cámara|Caméra|Камера
Movement|移动|Bewegung|Movimiento|Mouvement|Движение
Loot|战利品|Beute|Botín|Butin|Добыча
Language|语言|Sprache|Idioma|Langue|Язык
Interface language|界面语言|Menüsprache|Idioma del menú|Langue du menu|Язык интерфейса
LEFT / RIGHT TO CHANGE LANGUAGE|向左／向右切换语言|Links / rechts: Sprache ändern|Izquierda / derecha: cambiar idioma|Gauche / droite : changer la langue|Влево / вправо: сменить язык
First-Person View|第一人称|Egoansicht|Primera persona|Vue subjective|Вид от первого лица
Tab / shoulder wheel shortcut|Tab / 肩键武器轮快捷键|Tab / shoulder wheel shortcut|Tab / shoulder wheel shortcut|Tab / shoulder wheel shortcut|Tab / бамперы: меню оружия
Artifacts of Lazarus|LAZARUS 遗物|Artifacts of Lazarus|Artifacts of Lazarus|Artifacts of Lazarus|Артефакты LAZARUS
Normal artifact drop (%)|普通感染者遗物掉率（%）|Normal artifact drop (%)|Normal artifact drop (%)|Normal artifact drop (%)|Артефакты с обычных заражённых (%)
Fast artifact drop (%)|快速感染者遗物掉率（%）|Fast artifact drop (%)|Fast artifact drop (%)|Fast artifact drop (%)|Артефакты с быстрых заражённых (%)
Elite artifact drop (%)|精英感染者遗物掉率（%）|Elite artifact drop (%)|Elite artifact drop (%)|Elite artifact drop (%)|Артефакты с элитных заражённых (%)
Boss artifact drop (%)|首领遗物掉率（%）|Boss artifact drop (%)|Boss artifact drop (%)|Boss artifact drop (%)|Артефакты с боссов (%)
Fracture artifact drop (%)|裂变狩猎遗物掉率（%）|Fracture artifact drop (%)|Fracture artifact drop (%)|Fracture artifact drop (%)|Артефакты с охоты Fracture (%)
Collectible cards|收藏卡牌|Collectible cards|Collectible cards|Collectible cards|Коллекционные карты
Normal card drop (%)|普通感染者卡牌掉率（%）|Normal card drop (%)|Normal card drop (%)|Normal card drop (%)|Карты с обычных заражённых (%)
Fast card drop (%)|快速感染者卡牌掉率（%）|Fast card drop (%)|Fast card drop (%)|Fast card drop (%)|Карты с быстрых заражённых (%)
Elite card drop (%)|精英感染者卡牌掉率（%）|Elite card drop (%)|Elite card drop (%)|Elite card drop (%)|Карты с элитных заражённых (%)
Boss card drop (%)|首领卡牌掉率（%）|Boss card drop (%)|Boss card drop (%)|Boss card drop (%)|Карты с боссов (%)
Experimental UFO appearances|实验性 UFO 外观|Experimental UFO appearances|Experimental UFO appearances|Experimental UFO appearances|Экспериментальный внешний вид НЛО
Learn radio OFF|识别电台关闭状态|Learn radio OFF|Learn radio OFF|Learn radio OFF|Запомнить отключённое радио
Native score suppression|抑制游戏原声配乐|Native score suppression|Native score suppression|Native score suppression|Подавление штатной фоновой музыки
Leave camera to VISE|由 VISE 控制相机|Leave camera to VISE|Leave camera to VISE|Leave camera to VISE|Передать камеру VISE
Flight / land|飞行 / 降落|Flight / land|Flight / land|Flight / land|Полёт / посадка
Trade with targeted civilian|与目标平民交易|Trade with targeted civilian|Trade with targeted civilian|Trade with targeted civilian|Торговать с выбранным гражданским
Emergency stop|紧急停止|Emergency stop|Emergency stop|Emergency stop|Аварийная остановка
Previous local category|上一个分类|Previous local category|Previous local category|Previous local category|Предыдущая категория
Next local category|下一个分类|Next local category|Next local category|Next local category|Следующая категория
Menu up|菜单向上|Menu up|Menu up|Menu up|Меню вверх
Menu down|菜单向下|Menu down|Menu down|Menu down|Меню вниз
Menu left|菜单向左|Menu left|Menu left|Menu left|Меню влево
Menu right|菜单向右|Menu right|Menu right|Menu right|Меню вправо
Previous inventory page|物品栏上一页|Previous inventory page|Previous inventory page|Previous inventory page|Предыдущая страница инвентаря
Next inventory page|物品栏下一页|Next inventory page|Next inventory page|Next inventory page|Следующая страница инвентаря
Flight forward|向前飞行|Flight forward|Flight forward|Flight forward|Полёт вперёд
Flight backward|向后飞行|Flight backward|Flight backward|Flight backward|Полёт назад
Flight left|向左飞行|Flight left|Flight left|Flight left|Полёт влево
Flight right|向右飞行|Flight right|Flight right|Flight right|Полёт вправо
Flight ascend / jump|飞行上升 / 跳跃|Flight ascend / jump|Flight ascend / jump|Flight ascend / jump|Полёт вверх / прыжок
Flight descend|飞行下降|Flight descend|Flight descend|Flight descend|Полёт вниз
Flight boost|飞行加速|Flight boost|Flight boost|Flight boost|Ускорение полёта
Build / Place|建造 / 放置|Build / Place|Build / Place|Build / Place|Стройка / разместить
Build / Next prop|建造 / 下一个物体|Build / Next prop|Build / Next prop|Build / Next prop|Стройка / следующий объект
Build / Copy target|建造 / 复制目标|Build / Copy target|Build / Copy target|Build / Copy target|Стройка / копировать цель
Build / Shelter|建造 / 避难所|Build / Shelter|Build / Shelter|Build / Shelter|Стройка / убежище
Build / Undo|建造 / 撤销|Build / Undo|Build / Undo|Build / Undo|Стройка / отменить
Build / Redo|建造 / 重做|Build / Redo|Build / Redo|Build / Redo|Стройка / повторить
Build / Grid|建造 / 网格|Build / Grid|Build / Grid|Build / Grid|Стройка / сетка
Build / Fine|建造 / 精细调整|Build / Fine|Build / Fine|Build / Fine|Стройка / точная настройка
Build / Rotate left|建造 / 向左旋转|Build / Rotate left|Build / Rotate left|Build / Rotate left|Стройка / повернуть влево
Build / Rotate right|建造 / 向右旋转|Build / Rotate right|Build / Rotate right|Build / Rotate right|Стройка / повернуть вправо
Build / Farther|建造 / 移远|Build / Farther|Build / Farther|Build / Farther|Стройка / дальше
Build / Closer|建造 / 移近|Build / Closer|Build / Closer|Build / Closer|Стройка / ближе
Build / Raise|建造 / 升高|Build / Raise|Build / Raise|Build / Raise|Стройка / поднять
Build / Lower|建造 / 降低|Build / Lower|Build / Lower|Build / Lower|Стройка / опустить
Build / Guard type|建造 / 守卫类型|Build / Guard type|Build / Guard type|Build / Guard type|Стройка / тип охранника
Build / Post guard|建造 / 设置守卫|Build / Post guard|Build / Post guard|Build / Post guard|Стройка / поставить охранника
Build / Undo guard|建造 / 移除守卫|Build / Undo guard|Build / Undo guard|Build / Undo guard|Стройка / убрать охранника
Build / Duplicate last|建造 / 复制上一个|Build / Duplicate last|Build / Duplicate last|Build / Duplicate last|Стройка / дублировать последний объект
Build / Move last|建造 / 移动上一个|Build / Move last|Build / Move last|Build / Move last|Стройка / переместить последний объект
Build / Placement toggle / exit|建造 / 切换或退出放置|Build / Placement toggle / exit|Build / Placement toggle / exit|Build / Placement toggle / exit|Стройка / переключить или выйти из размещения
FIELDKIT / TALENT TREE|FIELDKIT / 天赋树|FIELDKIT / TALENT TREE|FIELDKIT / TALENT TREE|FIELDKIT / TALENT TREE|FIELDKIT / ДЕРЕВО ТАЛАНТОВ
TALENT POINTS|天赋点|TALENT POINTS|TALENT POINTS|TALENT POINTS|Очки талантов
PRESTIGE|转生|PRESTIGE|PRESTIGE|PRESTIGE|Престиж
SPENT|已花费|SPENT|SPENT|SPENT|Потрачено
BRANCHES|天赋分支|BRANCHES|BRANCHES|BRANCHES|Ветки талантов
No enabled talents|暂无可用天赋|No enabled talents|No enabled talents|No enabled talents|Нет доступных талантов
PAGE|页|PAGE|PAGE|PAGE|Страница
No talents match this filter|没有符合筛选条件的天赋|No talents match this filter|No talents match this filter|No talents match this filter|Нет талантов по этому фильтру
RANK|等级|RANK|RANK|RANK|Ранг
CURRENT RANK|当前等级|CURRENT RANK|CURRENT RANK|CURRENT RANK|Текущий ранг
REQUIRES|前置条件|REQUIRES|REQUIRES|REQUIRES|Требования
COOLDOWN|冷却时间|COOLDOWN|COOLDOWN|COOLDOWN|Перезарядка
No talent selected|未选择天赋|No talent selected|No talent selected|No talent selected|Талант не выбран
MAXIMUM RANK|最高等级|MAXIMUM RANK|MAXIMUM RANK|MAXIMUM RANK|Максимальный ранг
NEXT RANK|下一级|NEXT RANK|NEXT RANK|NEXT RANK|Следующий ранг
LV|等级|LV|LV|LV|Ур.
Level|等级|Level|Level|Level|Уровень
PROTECTED STORY VIEW|剧情保护模式|PROTECTED STORY VIEW|PROTECTED STORY VIEW|PROTECTED STORY VIEW|Защищённый режим сюжета
Live services are suspended during this sequence.|此剧情期间暂停实时功能。|Live services are suspended during this sequence.|Live services are suspended during this sequence.|Live services are suspended during this sequence.|Во время этой сцены игровые функции приостановлены.
Resume gameplay and reopen FieldKit to perform actions.|恢复游戏后重新打开 FieldKit 执行操作。|Resume gameplay and reopen FieldKit to perform actions.|Resume gameplay and reopen FieldKit to perform actions.|Resume gameplay and reopen FieldKit to perform actions.|Вернитесь в игровой режим и снова откройте FieldKit.
FIELDKIT / SHOP|FIELDKIT / 商店|FIELDKIT / SHOP|FIELDKIT / SHOP|FIELDKIT / SHOP|FIELDKIT / МАГАЗИН
WALLET|现金|WALLET|WALLET|WALLET|Наличные
DEL / X   RETURN|DEL / X 返回|DEL / X   RETURN|DEL / X   RETURN|DEL / X   RETURN|DEL / X — назад
Fuel:|燃料：|Fuel:|Fuel:|Fuel:|Топливо:
Input:|投入：|Input:|Input:|Input:|Вход:
+5 kg pack capacity per level|每级增加 5 公斤背包容量|+5 kg pack capacity per level|+5 kg pack capacity per level|+5 kg pack capacity per level|+5 кг к вместимости за уровень
+10% expedition speed per level|每级增加 10% 远征速度|+10% expedition speed per level|+10% expedition speed per level|+10% expedition speed per level|+10% к скорости экспедиции за уровень
Lv 2 reduces batch fuel by 1|升至 2 级后每批生产少消耗 1 单位燃料|Lv 2 reduces batch fuel by 1|Lv 2 reduces batch fuel by 1|Lv 2 reduces batch fuel by 1|Ур. 2 снижает расход топлива на партию на 1
BLEED|出血|BLEED|BLEED|BLEED|Кровотечение
FRACTURE|骨折|FRACTURE|FRACTURE|FRACTURE|Перелом
LOST|缺失|LOST|LOST|LOST|Утрачено
BLOOD|血量|BLOOD|BLOOD|BLOOD|Объём крови
TRAUMA|创伤|TRAUMA|TRAUMA|TRAUMA|Травма
FIELDKIT / MEDICAL|FIELDKIT / 医疗|FIELDKIT / MEDICAL|FIELDKIT / MEDICAL|FIELDKIT / MEDICAL|FIELDKIT / МЕДИЦИНА
NATIVE HEALTH|游戏生命值|NATIVE HEALTH|NATIVE HEALTH|NATIVE HEALTH|Здоровье персонажа
FIELDKIT / LAZARUS IMPLANTS|FIELDKIT / LAZARUS 植入体|FIELDKIT / LAZARUS IMPLANTS|FIELDKIT / LAZARUS IMPLANTS|FIELDKIT / LAZARUS IMPLANTS|FIELDKIT / ИМПЛАНТЫ LAZARUS
EMPTY / OFFLINE|空槽 / 未启用|EMPTY / OFFLINE|EMPTY / OFFLINE|EMPTY / OFFLINE|Пусто / отключено
Upgrade +|升级 +|Upgrade +|Upgrade +|Upgrade +|Улучшить +
FIELDKIT / PARTY|FIELDKIT / 队伍|FIELDKIT / PARTY|FIELDKIT / PARTY|FIELDKIT / PARTY|FIELDKIT / ОТРЯД
NEXT CIVILIAN|下一位平民|NEXT CIVILIAN|NEXT CIVILIAN|NEXT CIVILIAN|Следующий гражданский
YOUR PARTY|你的队伍|YOUR PARTY|YOUR PARTY|YOUR PARTY|Ваш отряд
RECRUIT NPC|招募 NPC|RECRUIT NPC|RECRUIT NPC|RECRUIT NPC|Нанять NPC
SPAWN RANDOM AVAILABLE MODEL|随机生成可用角色模型|SPAWN RANDOM AVAILABLE MODEL|SPAWN RANDOM AVAILABLE MODEL|SPAWN RANDOM AVAILABLE MODEL|Создать случайную доступную модель
ADD RECRUIT|添加队员|ADD RECRUIT|ADD RECRUIT|ADD RECRUIT|Добавить бойца
NEARBY CIVILIAN|附近的平民|NEARBY CIVILIAN|NEARBY CIVILIAN|NEARBY CIVILIAN|Гражданский поблизости
RECRUIT|招募|RECRUIT|RECRUIT|RECRUIT|Нанять
No recruited survivors|尚未招募幸存者|No recruited survivors|No recruited survivors|No recruited survivors|Нет нанятых выживших
No eligible civilians nearby|附近没有可招募的平民|No eligible civilians nearby|No eligible civilians nearby|No eligible civilians nearby|Поблизости нет подходящих гражданских
Party disabled in FieldKit General settings|队伍功能已在常规设置中关闭|Party disabled in FieldKit General settings|Party disabled in FieldKit General settings|Party disabled in FieldKit General settings|Отряд отключён в общих настройках FieldKit
FIELDKIT / FINANCE|FIELDKIT / 金融|FIELDKIT / FINANCE|FIELDKIT / FINANCE|FIELDKIT / FINANCE|FIELDKIT / ФИНАНСЫ
SIMULATED MARKET    /    DAY|模拟市场 / 第|SIMULATED MARKET    /    DAY|SIMULATED MARKET    /    DAY|SIMULATED MARKET    /    DAY|Симуляция рынка / День
14 DAYS    /    SIMULATED HISTORY|14 天 / 模拟历史|14 DAYS    /    SIMULATED HISTORY|14 DAYS    /    SIMULATED HISTORY|14 DAYS    /    SIMULATED HISTORY|14 дней / Симулированная история
7 DAYS    /    RANDOM SCENARIO|7 天 / 随机预测|7 DAYS    /    RANDOM SCENARIO|7 DAYS    /    RANDOM SCENARIO|7 DAYS    /    RANDOM SCENARIO|7 дней / Случайный сценарий
TODAY|今天|TODAY|TODAY|TODAY|Сегодня
HELD|持有|HELD|HELD|HELD|В наличии
PROGRESS|进度|PROGRESS|PROGRESS|PROGRESS|Прогресс
SITE|地点|SITE|SITE|SITE|Место
Standing|声望|Standing|Standing|Standing|Репутация
Nearby claim projections  /  240 m sectors|附近领地预测 / 240 米区域|Nearby claim projections  /  240 m sectors|Nearby claim projections  /  240 m sectors|Nearby claim projections  /  240 m sectors|Ближайшие территории / секторы 240 м
Territory map available in free roam.|自由活动时可查看领地地图。|Territory map available in free roam.|Territory map available in free roam.|Territory map available in free roam.|Карта территорий доступна в свободной игре.
Kill infected near living survivors: +2 per faction.  Kill a survivor: -12 with their faction.|在幸存者附近击杀感染者：相关派系声望 +2；击杀幸存者：其派系声望 -12。|Kill infected near living survivors: +2 per faction.  Kill a survivor: -12 with their faction.|Kill infected near living survivors: +2 per faction.  Kill a survivor: -12 with their faction.|Kill infected near living survivors: +2 per faction.  Kill a survivor: -12 with their faction.|Убийство заражённых рядом с выжившими: +2 к фракции. Убийство выжившего: −12 к его фракции.
Configure territory warfare under Settings > Outbreak. Infected cannot become allies.|在设置 > 疫情中配置领地冲突。感染者无法成为盟友。|Configure territory warfare under Settings > Outbreak. Infected cannot become allies.|Configure territory warfare under Settings > Outbreak. Infected cannot become allies.|Configure territory warfare under Settings > Outbreak. Infected cannot become allies.|Настройте борьбу за территории в разделе «Вспышка». Заражённые не могут стать союзниками.
Main tab previous|上一个主标签|Main tab previous|Main tab previous|Main tab previous|Предыдущая вкладка
Main tab next|下一个主标签|Main tab next|Main tab next|Main tab next|Следующая вкладка
Character / talents|角色 / 天赋|Character / talents|Character / talents|Character / talents|Персонаж / таланты
Character / quest XP|角色 / 任务经验|Character / quest XP|Character / quest XP|Character / quest XP|Персонаж / опыт заданий
Character / cancel quest XP|角色 / 取消任务经验|Character / cancel quest XP|Character / cancel quest XP|Character / cancel quest XP|Персонаж / отмена опыта заданий
Talents / previous branch|天赋 / 上一分支|Talents / previous branch|Talents / previous branch|Talents / previous branch|Таланты / предыдущая ветка
Talents / next branch|天赋 / 下一分支|Talents / next branch|Talents / next branch|Talents / next branch|Таланты / следующая ветка
Talents / filter|天赋 / 筛选|Talents / filter|Talents / filter|Talents / filter|Таланты / фильтр
Talents / respec|天赋 / 重置|Talents / respec|Talents / respec|Talents / respec|Таланты / сброс
Talents / prestige|天赋 / 转生|Talents / prestige|Talents / prestige|Talents / prestige|Таланты / престиж
Shop / sort|商店 / 排序|Shop / sort|Shop / sort|Shop / sort|Магазин / сортировка
Shop / text entry|商店 / 文字输入|Shop / text entry|Shop / text entry|Shop / text entry|Магазин / ввод текста
Shop / custom ammo decrease|商店 / 减少自定义弹药数量|Shop / custom ammo decrease|Shop / custom ammo decrease|Shop / custom ammo decrease|Магазин / уменьшить количество патронов
Building / scan nearby prop|建造 / 扫描附近物体|Building / scan nearby prop|Building / scan nearby prop|Building / scan nearby prop|Стройка / сканировать объект рядом
Building / favorite|建造 / 收藏|Building / favorite|Building / favorite|Building / favorite|Стройка / избранное
Expanded medical|扩展医疗|Expanded medical|Expanded medical|Expanded medical|Расширенная медицина
Blood reserve, internal trauma, wound infections, prosthetics and research drops.|血量储备、内伤、伤口感染、义肢以及研究物品掉落。|Blood reserve, internal trauma, wound infections, prosthetics and research drops.|Blood reserve, internal trauma, wound infections, prosthetics and research drops.|Blood reserve, internal trauma, wound infections, prosthetics and research drops.|Запас крови, внутренние травмы, инфекции ран, протезы и находки для исследований.
LAZARUS implants|LAZARUS 植入体|LAZARUS implants|LAZARUS implants|LAZARUS implants|Импланты LAZARUS
Enable installed biomechanical enhancements and implant purchasing.|启用已安装的生物机械强化以及植入体购买。|Enable installed biomechanical enhancements and implant purchasing.|Enable installed biomechanical enhancements and implant purchasing.|Enable installed biomechanical enhancements and implant purchasing.|Включить установленные биомеханические усиления и покупку имплантов.
Repeatable cash contracts using the existing world and save systems.|使用现有世界与存档系统的可重复现金合约。|Repeatable cash contracts using the existing world and save systems.|Repeatable cash contracts using the existing world and save systems.|Repeatable cash contracts using the existing world and save systems.|Повторяемые денежные контракты в существующем мире и системе сохранений.
Show tracked contract progress and completion banners.|显示追踪合约的进度及完成横幅。|Show tracked contract progress and completion banners.|Show tracked contract progress and completion banners.|Show tracked contract progress and completion banners.|Показывать прогресс отслеживаемого контракта и уведомление о завершении.
Mark the tracked objective if supported by VISE.|在 VISE 支持时标记追踪目标。|Mark the tracked objective if supported by VISE.|Mark the tracked objective if supported by VISE.|Mark the tracked objective if supported by VISE.|Отмечать отслеживаемую цель, если VISE это поддерживает.
Story view protects missions; medical care is available in safe gameplay. Off allows other live actions.|剧情保护模式可保护任务；安全游戏状态下可进行医疗操作。关闭后允许其他实时操作。|Story view protects missions; medical care is available in safe gameplay. Off allows other live actions.|Story view protects missions; medical care is available in safe gameplay. Off allows other live actions.|Story view protects missions; medical care is available in safe gameplay. Off allows other live actions.|Защищённый режим сохраняет ход сюжета; лечение доступно в безопасном состоянии. Выкл. разрешает другие игровые действия.
Show and allow the inventory shortcut.|显示并启用物品栏快捷键。|Show and allow the inventory shortcut.|Show and allow the inventory shortcut.|Show and allow the inventory shortcut.|Показывать и разрешать открытие инвентаря.
Show and allow the character screen.|显示并启用角色界面。|Show and allow the character screen.|Show and allow the character screen.|Show and allow the character screen.|Показывать и разрешать экран персонажа.
Recruit civilian allies and deploy your saved roster in free roam.|招募平民盟友并在自由活动时部署已保存的队员。|Recruit civilian allies and deploy your saved roster in free roam.|Recruit civilian allies and deploy your saved roster in free roam.|Recruit civilian allies and deploy your saved roster in free roam.|Нанимать гражданских союзников и развёртывать сохранённый отряд в свободной игре.
Purchase, train and deploy animals from a persistent roster.|购买、训练及部署持久保存的宠物。|Purchase, train and deploy animals from a persistent roster.|Purchase, train and deploy animals from a persistent roster.|Purchase, train and deploy animals from a persistent roster.|Покупать, тренировать и выпускать животных из сохранённого списка.
Track driven vehicles and enable verified vehicle services and tuning.|追踪驾驶过的车辆，并启用可用的车辆服务与改装。|Track driven vehicles and enable verified vehicle services and tuning.|Track driven vehicles and enable verified vehicle services and tuning.|Track driven vehicles and enable verified vehicle services and tuning.|Отслеживать использованные машины и включать поддерживаемые услуги и тюнинг.
Keep inventory open when hurt or wanted; pursuit may override the mission flag for Inventory only.|受伤或被通缉时保持物品栏可用；追捕状态仅可覆盖物品栏的任务限制。|Keep inventory open when hurt or wanted; pursuit may override the mission flag for Inventory only.|Keep inventory open when hurt or wanted; pursuit may override the mission flag for Inventory only.|Keep inventory open when hurt or wanted; pursuit may override the mission flag for Inventory only.|Разрешать инвентарь при ранении или розыске; погоня может снять ограничение миссии только для инвентаря.
Suspend the mod; retain all saved items and points.|暂停模组，保留所有已保存物品和点数。|Suspend the mod; retain all saved items and points.|Suspend the mod; retain all saved items and points.|Suspend the mod; retain all saved items and points.|Приостановить мод, сохранив предметы и очки.
Show FieldKit gameplay messages.|显示 FieldKit 游戏消息。|Show FieldKit gameplay messages.|Show FieldKit gameplay messages.|Show FieldKit gameplay messages.|Показывать игровые уведомления FieldKit.
Optional persistent regional injuries; simulated hit location, native HP intact.|可选的持久分部伤害；模拟命中位置，保留游戏原生生命值。|Optional persistent regional injuries; simulated hit location, native HP intact.|Optional persistent regional injuries; simulated hit location, native HP intact.|Optional persistent regional injuries; simulated hit location, native HP intact.|Опциональные постоянные травмы частей тела; имитация попадания без замены штатной шкалы здоровья.
Untreated wounds deteriorate and drain native health every five seconds.|未处理的伤口会恶化，并每五秒减少生命值。|Untreated wounds deteriorate and drain native health every five seconds.|Untreated wounds deteriorate and drain native health every five seconds.|Untreated wounds deteriorate and drain native health every five seconds.|Необработанные раны ухудшаются и снижают здоровье каждые пять секунд.
Severe limb injuries require splints.|严重肢体损伤需要夹板。|Severe limb injuries require splints.|Severe limb injuries require splints.|Severe limb injuries require splints.|Тяжёлые травмы конечностей требуют шин.
Damaged legs slow running; injured arms reduce melee power.|腿部损伤降低奔跑速度；手臂受伤降低近战威力。|Damaged legs slow running; injured arms reduce melee power.|Damaged legs slow running; injured arms reduce melee power.|Damaged legs slow running; injured arms reduce melee power.|Травмы ног замедляют бег; травмы рук снижают силу ближнего боя.
Small real-time injury silhouette next to the minimap.|小地图旁显示小型实时伤害人体图。|Small real-time injury silhouette next to the minimap.|Small real-time injury silhouette next to the minimap.|Small real-time injury silhouette next to the minimap.|Компактная схема травм рядом с мини-картой в реальном времени.
Outdoor radiation depletes health unless a mask has filter life.|户外辐射会降低生命值，佩戴仍有滤芯寿命的面罩可防护。|Outdoor radiation depletes health unless a mask has filter life.|Outdoor radiation depletes health unless a mask has filter life.|Outdoor radiation depletes health unless a mask has filter life.|На улице радиация снижает здоровье, если маска не защищена рабочим фильтром.
Use native weather during radiation mode.|辐射模式下使用游戏原生天气。|Use native weather during radiation mode.|Use native weather during radiation mode.|Use native weather during radiation mode.|Использовать штатную погоду в режиме радиации.
Use a supported native hurricane or thunderstorm instead of fog.|使用受支持的原生飓风或雷暴代替雾天。|Use a supported native hurricane or thunderstorm instead of fog.|Use a supported native hurricane or thunderstorm instead of fog.|Use a supported native hurricane or thunderstorm instead of fog.|Использовать поддерживаемый ураган или грозу вместо тумана.
Exposed non-infected ambient humans lose health; radiation victims do not reanimate.|暴露于辐射的非感染平民会失去生命值；辐射死者不会复活。|Exposed non-infected ambient humans lose health; radiation victims do not reanimate.|Exposed non-infected ambient humans lose health; radiation victims do not reanimate.|Exposed non-infected ambient humans lose health; radiation victims do not reanimate.|Незаражённые NPC теряют здоровье от облучения; погибшие не оживают.
Nearby outdoor civilians affected by radiation.|受辐射影响的附近户外平民。|Nearby outdoor civilians affected by radiation.|Nearby outdoor civilians affected by radiation.|Nearby outdoor civilians affected by radiation.|Гражданские рядом на открытом воздухе, подверженные радиации.
Higher intensity accelerates dose and filter drain.|强度越高，累积辐射剂量和滤芯消耗越快。|Higher intensity accelerates dose and filter drain.|Higher intensity accelerates dose and filter drain.|Higher intensity accelerates dose and filter drain.|Рост интенсивности ускоряет облучение и расход фильтра.
Bodycam profile|随身相机预设|Bodycam-Profil|Perfil de cámara|Profil bodycam|Профиль нагрудной камеры
Left / right or Enter / A applies a bodycam profile without enabling it.|左右键或回车/A应用预设，不自动开启。|Links/rechts oder Enter/A übernimmt Profil, ohne es zu aktivieren.|Izquierda/derecha o Enter/A aplica el perfil sin activar la cámara.|Gauche/droite ou Entrée/A applique le profil sans activer la caméra.|Влево/вправо или Enter/A применяет профиль без включения.
Bodycam|随身相机|Bodycam|Cámara corporal|Bodycam|Нагрудная камера
Tactical FPS|战术第一人称|Taktische Egoansicht|Primera persona táctica|Vue tactique|Тактический вид
Immersive FPS|沉浸第一人称|Immersive Egoansicht|Primera persona inmersiva|Vue immersive|Иммерсивный вид
Bodycam forward offset (cm)|相机前移（厘米）|Kameraabstand (cm)|Distancia frontal (cm)|Décalage avant (cm)|Вынос камеры (см)
Distance in front of the upper torso; larger values clear more of the arms.|上身前方距离，增大可减少手臂穿模。|Abstand vor dem Oberkörper; größer für mehr Armfreiheit.|Distancia delante del torso; más distancia evita brazos.|Distance devant le torse ; plus grande pour dégager les bras.|Расстояние перед торсом; большее значение освобождает обзор.
Bodycam height (cm)|相机高度（厘米）|Kamerahöhe (cm)|Altura de cámara (cm)|Hauteur caméra (cm)|Высота камеры (см)
Vertical offset above or below the upper spine.|上脊柱的垂直偏移。|Vertikaler Versatz zur oberen Wirbelsäule.|Desplazamiento vertical desde la columna superior.|Décalage vertical par rapport au haut du dos.|Вертикальный сдвиг относительно верхней части спины.
Bodycam shoulder offset (cm)|相机肩部偏移（厘米）|Schulterversatz (cm)|Desplazamiento lateral (cm)|Décalage épaule (cm)|Боковой сдвиг (см)
Negative left, zero centre, positive right.|负值向左，零居中，正值向右。|Negativ links, null Mitte, positiv rechts.|Negativo izquierda, cero centro, positivo derecha.|Négatif gauche, zéro centre, positif droite.|Минус влево, ноль по центру, плюс вправо.
Adaptive body clearance|自适应防穿模|Adaptive Körperfreiheit|Separación corporal adaptativa|Dégagement adaptatif|Адаптивный зазор тела
Adjust the mount around sampled head and upper-arm bones.|根据头部和上臂骨骼调整位置。|Position an Kopf- und Oberarmknochen anpassen.|Ajusta la posición según cabeza y brazos.|Ajuste la position selon la tête et les bras.|Корректирует положение по костям головы и рук.
Native view / look angle|原生视角 / 角度限制|Native Ansicht / Blickwinkel|Vista nativa / ángulo|Vue native / angle|Штатный вид / угол
Native view / body clearance|原生视角 / 身体避让|Native Ansicht / Körperfreiheit|Vista nativa / cuerpo|Vue native / dégagement|Штатный вид / зазор тела
Native view / obstacle check|原生视角 / 障碍检测|Native Ansicht / Hindernisprüfung|Vista nativa / obstáculo|Vue native / obstacle|Штатный вид / препятствие
GENERATOR FUEL|发电机燃料|GENERATOR-KRAFTSTOFF|COMBUSTIBLE DEL GENERADOR|CARBURANT DU GÉNÉRATEUR|ТОПЛИВО ГЕНЕРАТОРА
FUEL IN BACKPACK|背包内燃料|KRAFTSTOFF IM RUCKSACK|COMBUSTIBLE EN MOCHILA|CARBURANT DANS LE SAC|ТОПЛИВО В РЮКЗАКЕ
INSERT 1|注入1罐|1 EINFÜLLEN|AÑADIR 1|AJOUTER 1|ЗАЛИТЬ 1
FILL TANK|加满油箱|TANK FÜLLEN|LLENAR DEPÓSITO|REMPLIR LE RÉSERVOIR|ЗАПОЛНИТЬ БАК
BUILD POWER PLANT FIRST|请先建造发电站|ZUERST KRAFTWERK BAUEN|CONSTRUYE EL GENERADOR|CONSTRUIRE LA CENTRALE|СНАЧАЛА ПОСТРОЙТЕ СТАНЦИЮ
ENTER / A TRANSFER|回车 / A 转移|ENTER / A EINFÜLLEN|ENTER / A TRANSFERIR|ENTRÉE / A TRANSFÉRER|ENTER / A ПЕРЕНЕСТИ
UP / D-PAD UP FUEL INPUT|上键 / 十字键上 加油|HOCH / STEUERKREUZ TANKEN|ARRIBA / CRUCETA REPOSTAR|HAUT / CROIX RAVITAILLER|ВВЕРХ / КРЕСТОВИНА ЗАПРАВКА
MODULES|设施|MODULE|MÓDULOS|MODULES|МОДУЛИ
INPUT|注入|EINFÜLLEN|ENTRADA|ENTRÉE|ЗАПРАВКА
IDLE|空闲|BEREIT|INACTIVO|INACTIF|ПРОСТОЙ
BUILT|已建造|GEBAUT|CONSTRUIDOS|CONSTRUITS|ПОСТРОЕНО
BODY REGION SELECTED|已选择身体部位|KÖRPERREGION GEWÄHLT|REGIÓN DEL CUERPO SELECCIONADA|ZONE DU CORPS SÉLECTIONNÉE|ВЫБРАНА ОБЛАСТЬ ТЕЛА
ESC / B VENDORS|ESC / B 返回商人|ESC / B HÄNDLER|ESC / B VENDEDORES|ESC / B MARCHANDS|ESC / B ТОРГОВЦЫ
LEFT/RIGHT MODULES  •  UP FUEL / DOWN MODULES  •  ENTER/A ACTION  •  Y/RMB UPGRADE OR FILL|左右选择设施 • 上键加油 / 下键设施 • 回车/A 操作 • Y/右键升级或加满|LINKS/RECHTS MODULE • HOCH TANKEN / RUNTER MODULE • ENTER/A AKTION • Y/RMT AUFWERTEN ODER FÜLLEN|IZQ./DER. MÓDULOS • ARRIBA COMBUSTIBLE / ABAJO MÓDULOS • ENTER/A ACCIÓN • Y/RATÓN DER. MEJORAR O LLENAR|GAUCHE/DROITE MODULES • HAUT CARBURANT / BAS MODULES • ENTRÉE/A ACTION • Y/CLIC DROIT AMÉLIORER OU REMPLIR|ВЛЕВО/ВПРАВО МОДУЛИ • ВВЕРХ ТОПЛИВО / ВНИЗ МОДУЛИ • ENTER/A ДЕЙСТВИЕ • Y/ПКМ УЛУЧШИТЬ ИЛИ ЗАПРАВИТЬ
UP/DOWN REGION  •  RIGHT / ENTER / A TREATMENTS|上下选择部位 • 右键 / 回车 / A 返回治疗|HOCH/RUNTER REGION • RECHTS / ENTER / A BEHANDLUNGEN|ARRIBA/ABAJO REGIÓN • DERECHA / ENTER / A TRATAMIENTOS|HAUT/BAS ZONE • DROITE / ENTRÉE / A SOINS|ВВЕРХ/ВНИЗ ОБЛАСТЬ • ВПРАВО / ENTER / A ЛЕЧЕНИЕ
ARROWS / D-PAD MOVE  •  UP FROM TOP: REGIONS  •  ENTER / A APPLY|方向键 / 十字键移动 • 顶行向上选择部位 • 回车 / A 治疗|PFEILE / STEUERKREUZ NAVIGATION • OBEN: REGIONEN • ENTER / A ANWENDEN|FLECHAS / CRUCETA MOVER • ARRIBA DESDE PRIMERA FILA: REGIONES • ENTER / A APLICAR|FLÈCHES / CROIX NAVIGUER • HAUT DEPUIS LE SOMMET : ZONES • ENTRÉE / A APPLIQUER|СТРЕЛКИ / КРЕСТОВИНА • ВВЕРХ С ВЕРХНЕГО РЯДА: ОБЛАСТИ • ENTER / A ПРИМЕНИТЬ
HIDEOUT|藏身处|VERSTECK|REFUGIO|REFUGE|УБЕЖИЩЕ
FIELDKIT / BASE OF OPERATIONS|FIELDKIT / 行动基地|FIELDKIT / EINSATZBASIS|FIELDKIT / BASE DE OPERACIONES|FIELDKIT / BASE D’OPÉRATIONS|FIELDKIT / БАЗА ОПЕРАЦИЙ
FIELDKIT / PARTY / EXPEDITION|FIELDKIT / 小队 / 远征|FIELDKIT / TRUPP / EXPEDITION|FIELDKIT / EQUIPO / EXPEDICIÓN|FIELDKIT / ÉQUIPE / EXPÉDITION|FIELDKIT / ОТРЯД / ЭКСПЕДИЦИЯ
POWER|电力|ENERGIE|ENERGÍA|ÉNERGIE|ЭНЕРГИЯ
SUPPLIES|补给|VORRÄTE|SUMINISTROS|PROVISIONS|ПРИПАСЫ
SECURITY|安保|SICHERHEIT|SEGURIDAD|SÉCURITÉ|ОХРАНА
Power plant|发电站|Kraftwerk|Generador|Centrale|Электростанция
Ventilation|通风|Lüftung|Ventilación|Ventilation|Вентиляция
Water purifier|净水器|Wasserfilter|Depuradora|Purificateur|Водоочистка
Mess hall|食堂|Kantine|Comedor|Cantine|Столовая
Infirmary|医务室|Krankenstation|Enfermería|Infirmerie|Медпункт
Perimeter|防御外围|Perimeter|Perímetro|Périmètre|Периметр
Workshop|工坊|Werkstatt|Taller|Atelier|Мастерская
Supply depot|补给库|Vorratslager|Almacén|Entrepôt|Склад
Bunkroom|宿舍|Schlafraum|Dormitorio|Dortoir|Казарма
Heating|供暖|Heizung|Calefacción|Chauffage|Отопление
Lighting|照明|Beleuchtung|Iluminación|Éclairage|Освещение
Sanitation|卫生设施|Hygiene|Higiene|Hygiène|Санитария
Armory|军械库|Waffenkammer|Armería|Armurerie|Арсенал
Training range|训练场|Schießstand|Campo de tiro|Stand de tir|Полигон
Equipment rack|装备架|Ausrüstung|Equipo|Équipement|Стойка
Intelligence hub|情报中心|Aufklärung|Inteligencia|Renseignement|Разведцентр
Biolab|生物实验室|Biolabor|Biolaboratorio|Biolabo|Биолаборатория
Crypto rig|矿机|Mining-Rig|Equipo minero|Mineur|Майнинг
Salvage office|回收站|Bergung|Recuperación|Récupération|Утилизация
Solar array|太阳能阵列|Solaranlage|Panel solar|Panneaux solaires|Солнечные панели
Air filtration|空气过滤|Luftfilter|Filtro de aire|Filtre à air|Фильтрация
Archive|档案库|Archiv|Archivo|Archives|Архив
Fitness room|健身房|Fitnessraum|Gimnasio|Gymnase|Спортзал
Trophy gallery|战利品陈列|Trophäenraum|Trofeos|Trophées|Трофеи
Anomaly chamber|异常室|Anomaliekammer|Cámara anómala|Chambre anormale|Аномальная камера
Distillery|蒸馏室|Brennerei|Destilería|Distillerie|Дистиллятор
Field clinic|野战诊所|Feldklinik|Clínica de campo|Clinique de terrain|Полевая клиника
Seasonal cache|储备箱|Saisonlager|Reserva estacional|Réserve saisonnière|Резерв
PRODUCTION|生产|PRODUKTION|PRODUCCIÓN|PRODUCTION|ПРОИЗВОДСТВО
BUILD FACILITY|建造设施|BAUEN|CONSTRUIR|CONSTRUIRE|ПОСТРОИТЬ
START PRODUCTION|开始生产|PRODUKTION STARTEN|PRODUCIR|PRODUIRE|НАЧАТЬ
COLLECT OUTPUT|收取产出|ABHOLEN|RECOGER|RÉCUPÉRER|ЗАБРАТЬ
CONFIRM UPGRADE|确认升级|BESTÄTIGEN|CONFIRMAR MEJORA|CONFIRMER|ПОДТВЕРДИТЬ
OUTPUT READY|产出就绪|FERTIG|LISTO|PRÊT|ГОТОВО
PRODUCTION RUNNING|生产中|IN PRODUKTION|EN PRODUCCIÓN|EN PRODUCTION|В ПРОИЗВОДСТВЕ
SURVIVORS|幸存者|ÜBERLEBENDE|SUPERVIVIENTES|SURVIVANTS|ВЫЖИВШИЕ
AVAILABLE ASSIGNMENTS|可用任务|EINSÄTZE|MISIONES|MISSIONS|ЗАДАНИЯ
Scavenging|搜寻物资|Plündern|Saqueo|Récupération|Поиск припасов
Resource collection|资源收集|Ressourcen|Recursos|Ressources|Сбор ресурсов
Reconnaissance|侦察|Aufklärung|Reconocimiento|Reconnaissance|Разведка
Medical support|医疗支援|Sanitätsdienst|Apoyo médico|Soutien médical|Медподдержка
Settlement defense|定居点防御|Siedlungsschutz|Defensa de refugio|Défense du refuge|Защита поселения
Vehicle recovery|车辆回收|Fahrzeugbergung|Recuperar vehículo|Récupérer un véhicule|Поиск машин
Research missions|研究任务|Forschung|Investigación|Recherche|Исследования
Bounty hunting|赏金狩猎|Kopfgeldjagd|Cazarrecompensas|Chasse à la prime|Охота за головами
Supply transportation|补给运输|Versorgungstransport|Transporte|Transport|Перевозка
Territory patrols|领地巡逻|Gebietspatrouille|Patrulla territorial|Patrouille|Патруль
REWARDS READY|奖励就绪|BELOHNUNG BEREIT|RECOMPENSA LISTA|RÉCOMPENSE PRÊTE|НАГРАДА ГОТОВА
RECEIPT LOCKED|收据锁定|BELEG GESPERRT|RECIBO BLOQUEADO|REÇU BLOQUÉ|РАСЧЁТ ЗАБЛОК.
VENDORS / SELECT A SPECIALIST|商人 / 选择专家|HÄNDLER / AUSWAHL|VENDEDORES / ELEGIR|MARCHANDS / CHOISIR|ТОРГОВЦЫ / ВЫБОР
Trade network|交易网络|Handelsnetz|Red comercial|Réseau marchand|Торговая сеть
All merchandise|全部商品|Alle Waren|Todos los artículos|Tous les articles|Все товары
Weapons & ammunition|武器与弹药|Waffen & Munition|Armas y munición|Armes et munitions|Оружие и патроны
Armor & apparel|护甲与服装|Rüstung & Kleidung|Blindaje y ropa|Armures et tenues|Броня и одежда
Medical supplies|医疗用品|Medizinbedarf|Suministros médicos|Soins médicaux|Медтовары
Black market|黑市|Schwarzmarkt|Mercado negro|Marché noir|Чёрный рынок
Food & provisions|食品与补给|Essen & Vorräte|Comida y víveres|Nourriture|Еда и припасы
Equipment & salvage|装备与回收|Ausrüstung & Bergung|Equipo y rescate|Équipement|Снаряжение
LAZARUS technology|拉撒路技术|LAZARUS-Technik|Tecnología LAZARUS|Technologie LAZARUS|Технологии LAZARUS
Ascension & extraction|飞升与提取|Aufstieg & Extraktion|Ascensión y extracción|Ascension et extraction|Вознесение и обмен
NEW CONTACT|新联系人|NEUER KONTAKT|NUEVO CONTACTO|NOUVEAU CONTACT|НОВЫЙ КОНТАКТ
KNOWN|熟悉|BEKANNT|CONOCIDO|CONNU|ЗНАКОМЫЙ
TRUSTED|可信|VERTRAUT|DE CONFIANZA|DE CONFIANCE|ДОВЕРЕННЫЙ
ALLY|盟友|VERBÜNDETER|ALIADO|ALLIÉ|СОЮЗНИК
INNER CIRCLE|核心成员|INNERER KREIS|CÍRCULO ÍNTIMO|CERCLE PROCHE|БЛИЖНИЙ КРУГ
Generator fuel canister|发电机燃料罐|Kraftstoffkanister|Bidón de combustible|Bidon de carburant|Канистра топлива
Encrypted mining chip|加密矿机芯片|Mining-Chip|Chip de minería|Puce de minage|Шифрованный чип
Bodycam FPS|随身相机第一人称|Bodycam-Egoansicht|Primera persona táctica|Vue subjective bodycam|Вид от нагрудной камеры
Enter / A toggles. Close settings to activate in safe free roam.|回车/A切换，关闭菜单后在自由活动时启用。|Enter/A schaltet um. Menü schließen und frei spielen.|Enter/A cambia el modo. Cierra el menú para activarlo en juego libre.|Entrée/A pour activer. Fermez le menu en mode libre.|Enter/A включает режим. Закройте меню в свободной игре.
Chest-mounted rig|胸部相机|Brustkamera|Cámara pectoral|Caméra thoracique|Нагрудная камера
Experimental upper-torso camera. Off uses VISE First-Person View.|实验性胸部相机，关闭后使用VISE第一人称。|Experimentelle Brustkamera. Aus: VISE-Egoansicht.|Cámara experimental en el pecho. Desactivada: vista VISE.|Caméra expérimentale au torse. Désactivée : vue VISE.|Экспериментальная камера на груди. Выкл.: вид VISE.
Wide lens / camera FOV|广角镜头 / 视野|Weitwinkel / Sichtfeld|Gran angular / campo visual|Grand-angle / champ de vision|Широкоугольный объектив / FOV
Scripted chest camera only; native VISE FPS uses its own lens.|仅胸部相机，VISE第一人称使用自身视野。|Nur Brustkamera; VISE nutzt das eigene Sichtfeld.|Solo cámara pectoral; VISE usa su propio campo visual.|Caméra thoracique seulement ; VISE utilise son propre champ.|Только нагрудная камера; VISE использует свой угол обзора.
Rotation lag (ms)|旋转延迟（毫秒）|Drehverzögerung (ms)|Retardo de giro (ms)|Retard de rotation (ms)|Задержка поворота (мс)
Small bounded look delay; disabled while aiming.|轻微视角延迟，瞄准时关闭。|Kleine begrenzte Verzögerung; beim Zielen aus.|Retardo leve limitado; se desactiva al apuntar.|Léger retard limité, désactivé en visée.|Небольшая задержка; при прицеливании отключается.
Camera motion (%)|相机晃动（%）|Kamerabewegung (%)|Movimiento de cámara (%)|Mouvement caméra (%)|Движение камеры (%)
Footsteps, breathing and recoil response. Zero for stable view.|脚步、呼吸和后坐力效果，零为稳定视角。|Schritte, Atmung und Rückstoß. Null für stabile Ansicht.|Pasos, respiración y retroceso. Cero para vista estable.|Pas, respiration et recul. Zéro pour une vue stable.|Шаги, дыхание и отдача. Ноль для стабильного вида.
Use native aim camera|使用原生瞄准相机|Native Zielkamera|Usar cámara de puntería nativa|Utiliser la visée native|Штатная камера прицеливания
Temporary chest-rig release while aiming. Safer alignment and scopes.|瞄准时暂停胸部相机，保持原生瞄具。|Brustkamera beim Zielen pausiert; native Optik.|Pausa la cámara pectoral al apuntar; usa las miras nativas.|Met la caméra en pause en visée ; optique native.|Пауза нагрудной камеры при прицеливании; штатные прицелы.
Lens edges (%)|镜头边缘（%）|Objektivrand (%)|Bordes del objetivo (%)|Bords de l’objectif (%)|Края объектива (%)
Soft vignette, faint smudges and optical edge tint.|柔和暗角、轻微污渍与边缘色调。|Sanfte Vignette, leichte Flecken und Randtönung.|Viñeta suave, manchas leves y tinte en bordes.|Vignette douce, légères traces et teinte des bords.|Мягкая виньетка, лёгкие пятна и оттенок краёв.
Sensor grain (%)|传感器噪点（%）|Sensorkörnung (%)|Grano del sensor (%)|Grain du capteur (%)|Зернистость сенсора (%)
Subtle simulated digital sensor noise. Zero disables it.|模拟轻微数字噪点，零为关闭。|Leichtes digitales Sensorrauschen. Null schaltet es aus.|Ruido digital simulado leve. Cero lo apaga.|Bruit numérique simulé léger. Zéro le désactive.|Лёгкий цифровой шум. Ноль отключает эффект.
Bodycam timestamp|随身相机时间戳|Bodycam-Zeitstempel|Marca temporal bodycam|Horodatage bodycam|Время нагрудной камеры
Simulated live feed indicator and UTC timestamp; no recording.|模拟实时指示与UTC时间戳，不录制视频。|Live-Anzeige und UTC-Zeit; keine Aufzeichnung.|Indicador en directo y hora UTC; no graba vídeo.|Indicateur direct et heure UTC ; aucun enregistrement.|Индикатор трансляции и время UTC; записи нет.
ON / close menu to activate|开启 / 关闭菜单后启用|AN / Menü schließen|ACTIVO / cierra el menú|ACTIF / fermer le menu|ВКЛ / закройте меню
ON / safe on-foot only|开启 / 仅安全步行状态|AN / nur sicher zu Fuß|ACTIVO / solo a pie|ACTIF / à pied uniquement|ВКЛ / только безопасно пешком
Chest rig / active|胸部相机 / 已启用|Brustkamera / aktiv|Cámara pectoral / activa|Caméra thoracique / active|Нагрудная камера / активна
VISE FPS / active|VISE第一人称 / 已启用|VISE-Egoansicht / aktiv|VISE FPS / activa|VISE FPS / active|VISE FPS / активен
VISE FPS / existing view|VISE第一人称 / 原有视角|VISE / vorhandene Ansicht|VISE FPS / vista previa|VISE FPS / vue existante|VISE FPS / прежний вид
Native aim / chest paused|原生瞄准 / 胸部相机暂停|Native Visierung / Pause|Puntería nativa / pausa|Visée native / pause|Штатный прицел / пауза
Checking camera / waiting|正在检查相机 / 请稍候|Kamera wird geprüft|Comprobando cámara|Vérification caméra|Проверка камеры
Checking VISE camera|正在检查VISE相机|VISE-Kamera prüfen|Comprobando VISE|Vérification VISE|Проверка камеры VISE
Checking camera ownership|正在检查相机控制权|Kamerasteuerung prüfen|Comprobando control de cámara|Vérifier le contrôle caméra|Проверка управления камерой
Restoring previous view|正在恢复原有视角|Vorherige Ansicht wiederherstellen|Restaurando vista anterior|Rétablissement de la vue|Возврат прежнего вида
Restoring camera|正在恢复相机|Kamera wiederherstellen|Restaurando cámara|Rétablissement caméra|Восстановление камеры
Enabling VISE FPS|正在启用VISE第一人称|VISE-Egoansicht aktivieren|Activando VISE FPS|Activation VISE FPS|Включение VISE FPS
Enable VISE Local Control Pipe|请启用VISE本地控制通道|VISE-Steuerkanal aktivieren|Activa el canal de control VISE|Activer le canal VISE|Включите канал управления VISE
Enable Local Control Pipe in VISE|请启用VISE本地控制通道|VISE-Steuerkanal aktivieren|Activa el canal de control VISE|Activer le canal VISE|Включите канал управления VISE
FPS ownership unconfirmed; retry|控制权未确认，请重试|Kamerasteuerung unbestätigt|Control no confirmado; reintenta|Contrôle non confirmé ; réessayer|Управление не подтверждено; повторите
FPS release unconfirmed; retry|视角恢复未确认，请重试|Rückgabe unbestätigt; erneut|Restauración no confirmada|Rétablissement non confirmé|Возврат не подтверждён; повторите
VISE FPS unavailable|VISE第一人称不可用|VISE-Egoansicht nicht verfügbar|VISE FPS no disponible|VISE FPS indisponible|VISE FPS недоступен
VISE bridge unavailable|VISE连接不可用|VISE-Verbindung nicht verfügbar|Conexión VISE no disponible|Connexion VISE indisponible|Связь с VISE недоступна
Wall climbing|攀墙|Klettern|Escalar muros|Escalade|Лазание по стенам
Climbing stamina|攀爬体力|Kletterausdauer|Resistencia al trepar|Endurance en escalade|Расход выносливости
Civilian density request|市民密度|Bevölkerungsdichte|Densidad de civiles|Densité de civils|Плотность населения
Weapon pickup|拾取武器|Waffenaufnahme|Recoger armas|Ramassage des armes|Подбор оружия
Minimum rarity|最低稀有度|Mindestseltenheit|Rareza mínima|Rareté minimale|Минимальная редкость
Trade|交易|Handel|Comercio|Échange|Торговля
Keep|保留|Behalten|Conservar|Garder|Оставить
Manual|手动|Manuell|Manual|Manuel|Вручную
Buy|购买|Kaufen|Comprar|Acheter|Купить
Sell|出售|Verkaufen|Vender|Vendre|Продать
Ammunition|弹药|Munition|Munición|Munitions|Боеприпасы
Extract|提取|Extrahieren|Extraer|Extraire|Извлечь
Nearby|附近|Umgebung|Cerca|Proximité|Рядом
Loadout|配装|Ausrüstung|Equipo|Équipement|Снаряжение
All|全部|Alle|Todo|Tout|Всё
Weapons|武器|Waffen|Armas|Armes|Оружие
Armor|护甲|Panzerung|Blindaje|Armure|Броня
Clothing|服装|Kleidung|Ropa|Vêtements|Одежда
Pack|背包|Rucksack|Mochila|Sac|Рюкзак
Medical|医疗|Medizin|Medicina|Soins|Медицина
Favorites|收藏|Favoriten|Favoritos|Favoris|Избранное
Locker|储物柜|Spind|Taquilla|Casier|Шкаф
Consume|使用|Verwenden|Consumir|Utiliser|Использовать
Cancel|取消|Abbrechen|Cancelar|Annuler|Отмена
Drop one|丢弃一个|Eins ablegen|Soltar uno|Déposer un|Выбросить один
Drop stack|丢弃整组|Stapel ablegen|Soltar pila|Déposer la pile|Выбросить стопку
Drop quantity|丢弃数量|Menge ablegen|Soltar cantidad|Déposer la quantité|Выбрать количество
Drop weapon|丢弃武器|Waffe ablegen|Soltar arma|Déposer l’arme|Выбросить оружие
Pick up|拾取|Aufheben|Recoger|Ramasser|Подобрать
Rename|重命名|Umbenennen|Renombrar|Renommer|Переименовать
Upgrade|升级|Verbessern|Mejorar|Améliorer|Улучшить
Strength|力量|Kraft|Fuerza|Force|Сила
Cardio|心肺|Fitness|Cardio|Cardio|Кардио
Focus|专注|Fokus|Enfoque|Concentration|Концентрация
Vitality|活力|Vitalität|Vitalidad|Vitalité|Живучесть
Stamina|体力|Ausdauer|Resistencia|Endurance|Выносливость
Marksmanship|枪法|Präzision|Puntería|Tir|Меткость
Stealth|潜行|Schleichen|Sigilo|Discrétion|Скрытность
Driving|驾驶|Fahren|Conducción|Conduite|Вождение
Run Speed|奔跑速度|Lauftempo|Velocidad|Vitesse|Скорость бега
Health|生命值|Gesundheit|Salud|Santé|Здоровье
Damage|伤害|Schaden|Daño|Dégâts|Урон
Accuracy|精准度|Genauigkeit|Precisión|Précision|Точность
Range|射程|Reichweite|Alcance|Portée|Дальность
Fire rate|射速|Feuerrate|Cadencia|Cadence|Скорострельность
Empty|空|Leer|Vacío|Vide|Пусто
Ready|就绪|Bereit|Listo|Prêt|Готово
On|开|Ein|Sí|Oui|Вкл.
Off|关|Aus|No|Non|Выкл.
Karma|善恶值|Karma|Karma|Karma|Карма
Good|善良|Gut|Bueno|Bon|Добро
Evil|邪恶|Böse|Malvado|Mal|Зло
Neutral|中立|Neutral|Neutral|Neutre|Нейтральный
Angelic|天使|Engelhaft|Angélico|Angélique|Ангельский
Demonic|恶魔|Dämonisch|Demoníaco|Démoniaque|Демонический
Feed|喂食|Füttern|Alimentar|Nourrir|Кормить
Hydrate|喂水|Tränken|Dar agua|Abreuver|Поить
Helmet|头盔|Helm|Casco|Casque|Шлем
Gloves|手套|Handschuhe|Guantes|Gants|Перчатки
Body Armor|防弹衣|Körperpanzer|Chaleco|Gilet|Бронежилет
Shoes|鞋子|Schuhe|Zapatos|Chaussures|Обувь
Pants|裤子|Hose|Pantalones|Pantalon|Брюки
Shirt|上衣|Hemd|Camisa|Chemise|Рубашка
Jacket|夹克|Jacke|Chaqueta|Veste|Куртка
Explosive ammo|爆炸弹药|Explosivmunition|Munición explosiva|Munitions explosives|Взрывные патроны
Rocket blast +|火箭爆炸强化|Raketenexplosion|Explosión de cohete|Explosion de roquette|Ракетный взрыв
Incendiary|燃烧弹|Brandmunition|Incendiario|Incendiaire|Зажигательные патроны
Storm lightning|风暴闪电|Sturmblitz|Relámpago|Foudre|Молния
Force push|念力冲击|Kraftstoß|Empuje|Poussée|Силовой толчок
Invisibility|隐身|Unsichtbarkeit|Invisibilidad|Invisibilité|Невидимость
Weapon damage|武器伤害|Waffenschaden|Daño de arma|Dégâts d'arme|Урон оружия
Weapon level|武器等级|Waffenstufe|Nivel de arma|Niveau d'arme|Уровень оружия
Hunger|饥饿|Hunger|Hambre|Faim|Голод
Hydration|水分|Durst|Hidratación|Hydratation|Гидратация
Pocket cash|随身现金|Bargeld|Efectivo|Espèces|Наличные
Height|身高|Größe|Altura|Taille|Рост
Weight|体重|Gewicht|Peso|Poids|Вес
Sleep|睡眠|Schlaf|Sueño|Sommeil|Сон
Nutrition|营养|Ernährung|Nutrición|Nutrition|Питание
Calories|热量|Kalorien|Calorías|Calories|Калории
Body shape|体型|Körperform|Complexión|Silhouette|Телосложение
Muscle|肌肉|Muskeln|Músculo|Muscles|Мышцы
Body fat|体脂|Körperfett|Grasa corporal|Masse grasse|Жир
Focus meter|专注值|Fokusleiste|Concentración|Concentration|Шкала концентрации
Owned|已拥有|Besitz|Propiedad|Possédé|В наличии
Equipped|已装备|Ausgerüstet|Equipado|Équipé|Экипировано
Stock|普通|Standard|Normal|Standard|Обычный
Enhanced|强化|Verbessert|Mejorado|Amélioré|Улучшенный
Special|特殊|Speziell|Especial|Spécial|Особый
Elite|精英|Elite|Élite|Élite|Элитный
Legendary|传说|Legendär|Legendario|Légendaire|Легендарный
Locked|锁定|Gesperrt|Bloqueado|Verrouillé|Заблокировано
Food|食物|Essen|Comida|Nourriture|Еда
Beverages|饮料|Getränke|Bebidas|Boissons|Напитки
Drugs|药物|Drogen|Drogas|Drogues|Препараты
Supplements|补剂|Ergänzungen|Suplementos|Compléments|Добавки
Equipment|装备|Ausrüstung|Equipo|Équipement|Экипировка
Miscellaneous|杂项|Sonstiges|Otros|Divers|Разное
Presets|预设|Vorlagen|Preajustes|Préréglages|Профили
Restore defaults|恢复默认|Standardwerte|Restaurar valores|Rétablir|Сбросить настройки
Enabled|已启用|Aktiviert|Activado|Activé|Включено
Disabled|已禁用|Deaktiviert|Desactivado|Désactivé|Отключено
Search|搜索|Suche|Buscar|Rechercher|Поиск
Confirm|确认|Bestätigen|Confirmar|Confirmer|Подтвердить
Close|关闭|Schließen|Cerrar|Fermer|Закрыть
Summon|召唤|Rufen|Invocar|Appeler|Призвать
Abandon|遗弃|Aufgeben|Abandonar|Abandonner|Оставить
Kill|击杀|Töten|Matar|Tuer|Убить
Train +1 level|训练升一级|Training +1|Entrenar +1|Entraîner +1|Тренировка +1
Release / recall|释放或召回|Freilassen/Rufen|Liberar/Llamar|Libérer/Rappeler|Отпустить/позвать
Live character profile|实时角色资料|Live-Profil|Perfil actual|Profil actuel|Профиль персонажа
Personal progression|个人成长|Fortschritt|Progresión personal|Progression|Личное развитие
Max level|最高等级|Maximalstufe|Nivel máximo|Niveau maximal|Макс. уровень
Available points|可用点数|Verfügbare Punkte|Puntos disponibles|Points disponibles|Доступные очки
Not exposed by game API|游戏接口未提供|Nicht verfügbar|No disponible|Indisponible|Нет данных игры
Naked infected|裸身感染者|Nackte Infizierte|Infectados desnudos|Infectés nus|Обнажённые заражённые
FieldKit master switch|模组总开关|FieldKit master switch|FieldKit master switch|FieldKit master switch|Главный переключатель
Free roam only|仅自由模式|Free roam only|Free roam only|Free roam only|Только свободная игра
Inventory menu|物品栏菜单|Inventory menu|Inventory menu|Inventory menu|Меню инвентаря
Character menu|角色菜单|Character menu|Character menu|Character menu|Меню персонажа
Survivor party|幸存者队伍|Survivor party|Survivor party|Survivor party|Отряд выживших
Pet management|宠物管理|Pet management|Pet management|Pet management|Управление питомцами
Live garage|实时车库|Live garage|Live garage|Live garage|Гараж
Inventory during combat|战斗中打开物品栏|Inventory during combat|Inventory during combat|Inventory during combat|Инвентарь в бою
Lab phone app|实验室手机应用|Lab phone app|Lab phone app|Lab phone app|Приложение лаборатории
General notifications|常规通知|General notifications|General notifications|General notifications|Общие уведомления
Loading screen artwork|加载画面|Loading screen artwork|Loading screen artwork|Loading screen artwork|Изображения загрузки
Pet invincibility|宠物无敌|Pet invincibility|Pet invincibility|Pet invincibility|Неуязвимость питомцев
Replace weapon wheel|替换武器轮盘|Replace weapon wheel|Replace weapon wheel|Replace weapon wheel|Заменить колесо оружия
Weapon management|武器管理|Weapon management|Weapon management|Weapon management|Управление оружием
Clothing and armor|服装与护甲|Clothing and armor|Clothing and armor|Clothing and armor|Одежда и броня
Backpack / ground cache|背包与地面物品|Backpack / ground cache|Backpack / ground cache|Backpack / ground cache|Рюкзак и тайники
Medical / food items|医疗和食物|Medical / food items|Medical / food items|Medical / food items|Медицина и еда
Supply shop|物资商店|Supply shop|Supply shop|Supply shop|Магазин припасов
Weapon locker / trunk|武器柜与后备箱|Weapon locker / trunk|Weapon locker / trunk|Weapon locker / trunk|Шкаф оружия и багажник
Random enemy weapon drops|敌人随机武器掉落|Random enemy weapon drops|Random enemy weapon drops|Random enemy weapon drops|Случайная добыча оружия
Loot diagnostics|掉落诊断|Loot diagnostics|Loot diagnostics|Loot diagnostics|Диагностика добычи
Ground loot markers|地面战利品标记|Ground loot markers|Ground loot markers|Ground loot markers|Метки добычи
Weapon drop chance (%)|武器掉落概率 (%)|Weapon drop chance (%)|Weapon drop chance (%)|Weapon drop chance (%)|Шанс выпадения оружия (%)
Active consumables|生效的消耗品|Active consumables|Active consumables|Active consumables|Активные эффекты
Expanded supplies|扩展物资|Expanded supplies|Expanded supplies|Expanded supplies|Расширенные припасы
Consumable penalties|消耗品负面效果|Consumable penalties|Consumable penalties|Consumable penalties|Штрафы расходников
Auto-load on-hand ammo|自动补充随身弹药|Auto-load on-hand ammo|Auto-load on-hand ammo|Auto-load on-hand ammo|Автопополнение патронов
Pay with BUCK ME|使用 BUCK ME 支付|Pay with BUCK ME|Pay with BUCK ME|Pay with BUCK ME|Оплата через BUCK ME
Experience system|经验系统|Experience system|Experience system|Experience system|Система опыта
XP bar|经验条|XP bar|XP bar|XP bar|Шкала опыта
XP notifications|经验通知|XP notifications|XP notifications|XP notifications|Уведомления об опыте
RPG native stat effects|角色属性效果|RPG native stat effects|RPG native stat effects|RPG native stat effects|Эффекты характеристик
XP gain multiplier|经验倍率|XP gain multiplier|XP gain multiplier|XP gain multiplier|Множитель опыта
Level and attribute cap|等级与属性上限|Level and attribute cap|Level and attribute cap|Level and attribute cap|Предел уровня и характеристик
Flight|飞行|Flight|Flight|Flight|Полёт
Jump upgrade|跳跃强化|Jump upgrade|Jump upgrade|Jump upgrade|Улучшение прыжка
Armor upgrades|护甲升级|Armor upgrades|Armor upgrades|Armor upgrades|Улучшение брони
Unbreakable body armor|无损护甲|Unbreakable body armor|Unbreakable body armor|Unbreakable body armor|Неразрушимая броня
Glove upgrade|手套升级|Glove upgrade|Glove upgrade|Glove upgrade|Улучшение перчаток
Weapon upgrades / perks|武器升级与能力|Weapon upgrades / perks|Weapon upgrades / perks|Weapon upgrades / perks|Улучшения и силы оружия
Rocket blast|火箭爆炸|Rocket blast|Rocket blast|Rocket blast|Ракетный взрыв
Lightning|闪电|Lightning|Lightning|Lightning|Молния
Weapon workshop|武器工坊|Weapon workshop|Weapon workshop|Weapon workshop|Мастерская оружия
Dealer tabs and selling|商人交易|Dealer tabs and selling|Dealer tabs and selling|Dealer tabs and selling|Торговцы и продажа
Proximity pickup|附近拾取|Proximity pickup|Proximity pickup|Proximity pickup|Подбор рядом
Expanded longarm capacity|扩充长枪容量|Expanded longarm capacity|Expanded longarm capacity|Expanded longarm capacity|Дополнительные слоты оружия
Flight HUD|飞行提示|Flight HUD|Flight HUD|Flight HUD|Интерфейс полёта
Combat HUD|战斗界面|Combat HUD|Combat HUD|Combat HUD|Боевой интерфейс
Outbreak mode|感染爆发模式|Outbreak mode|Outbreak mode|Outbreak mode|Режим эпидемии
Infected population (%)|感染者比例 (%)|Infected population (%)|Infected population (%)|Infected population (%)|Доля заражённых (%)
Civilian fighters (%)|平民抵抗比例 (%)|Civilian fighters (%)|Civilian fighters (%)|Civilian fighters (%)|Доля сопротивления (%)
Bloodied appearance (experimental)|血迹外观（实验性）|Bloodied appearance (experimental)|Bloodied appearance (experimental)|Bloodied appearance (experimental)|Кровавый облик (эксперимент)
Infected markers|感染者标记|Infected markers|Infected markers|Infected markers|Метки заражённых
Outbreak HUD|感染模式界面|Outbreak HUD|Outbreak HUD|Outbreak HUD|Интерфейс эпидемии
Minimum zombie spawn distance (m)|最小生成距离（米）|Minimum zombie spawn distance (m)|Minimum zombie spawn distance (m)|Minimum zombie spawn distance (m)|Мин. дистанция появления (м)
Maximum active zombies|最大活跃感染者数|Maximum active zombies|Maximum active zombies|Maximum active zombies|Макс. активных заражённых
Zombie speed|感染者速度|Zombie speed|Zombie speed|Zombie speed|Скорость заражённых
Zombie health multiplier|感染者生命倍率|Zombie health multiplier|Zombie health multiplier|Zombie health multiplier|Множитель здоровья заражённых
Infection|感染|Infection|Infection|Infection|Заражение
Loot probability (%)|战利品概率 (%)|Loot probability (%)|Loot probability (%)|Loot probability (%)|Шанс добычи (%)
Infected police|感染警察|Infected police|Infected police|Infected police|Заражённая полиция
Infected military|感染军人|Infected military|Infected military|Infected military|Заражённые военные
Disable wanted system|关闭通缉系统|Disable wanted system|Disable wanted system|Disable wanted system|Отключить розыск
Apocalyptic weather|末日天气|Apocalyptic weather|Apocalyptic weather|Apocalyptic weather|Апокалиптическая погода
Chaos mode|混乱模式|Chaos mode|Chaos mode|Chaos mode|Режим хаоса
Outbreak XP multiplier|感染模式经验倍率|Outbreak XP multiplier|Outbreak XP multiplier|Outbreak XP multiplier|Множитель опыта эпидемии
Indoor safe zones|室内安全区|Indoor safe zones|Indoor safe zones|Indoor safe zones|Безопасные помещения
Ambient robbery encounters|随机抢劫事件|Ambient robbery encounters|Ambient robbery encounters|Ambient robbery encounters|Случайные ограбления
Gunfire attraction|枪声吸引|Gunfire attraction|Gunfire attraction|Gunfire attraction|Привлечение выстрелами
Night activity|夜间活动|Night activity|Night activity|Night activity|Ночная активность
Replace lost infected|补充感染者|Replace lost infected|Replace lost infected|Replace lost infected|Пополнение заражённых
Dead NPCs reanimate|死亡 NPC 复活|Dead NPCs reanimate|Dead NPCs reanimate|Dead NPCs reanimate|Покойники восстают
Hunger and hydration|饥饿与水分|Hunger and hydration|Hunger and hydration|Hunger and hydration|Голод и жажда
Level-scaled infected|随等级增强感染者|Level-scaled infected|Level-scaled infected|Level-scaled infected|Заражённые по уровню
Elite and boss infected|精英与首领感染者|Elite and boss infected|Elite and boss infected|Elite and boss infected|Элитные заражённые и боссы
Street Thrash elite variants|Street Thrash 精英变体|Street Thrash elite variants|Street Thrash elite variants|Street Thrash elite variants|Элита Street Thrash
Elite and boss glow|精英与首领发光|Elite and boss glow|Elite and boss glow|Elite and boss glow|Свечение элиты и боссов
Elite ignition|精英点燃|Elite ignition|Elite ignition|Elite ignition|Возгорание элиты
Horde encounters|尸群遭遇|Horde encounters|Horde encounters|Horde encounters|Орды заражённых
Street Thrash zombie appearances|Street Thrash 僵尸外观|Street Thrash zombie appearances|Street Thrash zombie appearances|Street Thrash zombie appearances|Облик Street Thrash
Persistent corpses|保留尸体|Persistent corpses|Persistent corpses|Persistent corpses|Сохранение трупов
Survival objectives|生存目标|Survival objectives|Survival objectives|Survival objectives|Задачи выживания
Minimum nearby infected|附近感染者最小数量|Minimum nearby infected|Minimum nearby infected|Minimum nearby infected|Мин. заражённых рядом
NPCs obey traffic laws|NPC 遵守交通法规|NPCs obey traffic laws|NPCs obey traffic laws|NPCs obey traffic laws|NPC соблюдают ПДД
Infected blood trails|感染者血迹|Infected blood trails|Infected blood trails|Infected blood trails|Кровавые следы
Zombie vocalizations|僵尸声音|Zombie vocalizations|Zombie vocalizations|Zombie vocalizations|Звуки зомби
Outbreak sound volume (%)|感染模式音量 (%)|Outbreak sound volume (%)|Outbreak sound volume (%)|Outbreak sound volume (%)|Громкость эпидемии (%)
Infected movement rate (x)|感染者移动倍率|Infected movement rate (x)|Infected movement rate (x)|Infected movement rate (x)|Множитель движения заражённых
Boss movement rate (x)|首领移动倍率|Boss movement rate (x)|Boss movement rate (x)|Boss movement rate (x)|Множитель движения босса
Civilian panic|平民恐慌|Civilian panic|Civilian panic|Civilian panic|Паника гражданских
Crowd panic sounds|人群恐慌声音|Crowd panic sounds|Crowd panic sounds|Crowd panic sounds|Звуки паники
Traffic chaos intensity|交通混乱强度|Traffic chaos intensity|Traffic chaos intensity|Traffic chaos intensity|Интенсивность хаоса на дорогах
Ambulance response|救护车响应|Ambulance response|Ambulance response|Ambulance response|Реакция скорой помощи
Police response|警察响应|Police response|Police response|Police response|Реакция полиции
Fire truck response|消防车响应|Fire truck response|Fire truck response|Fire truck response|Реакция пожарных
Military checkpoints|军事检查站|Military checkpoints|Military checkpoints|Military checkpoints|Военные блокпосты
Emergency reinforcements|紧急增援|Emergency reinforcements|Emergency reinforcements|Emergency reinforcements|Экстренное подкрепление
Simulated six-star activity|模拟六星活动|Simulated six-star activity|Simulated six-star activity|Simulated six-star activity|Имитация шести звёзд
Additional commercial flights|增加民航班次|Additional commercial flights|Additional commercial flights|Additional commercial flights|Дополнительные авиарейсы
Commercial flight frequency (x)|民航频率倍率|Commercial flight frequency (x)|Commercial flight frequency (x)|Commercial flight frequency (x)|Частота авиарейсов
Random aircraft failures|随机飞机故障|Random aircraft failures|Random aircraft failures|Random aircraft failures|Случайные отказы самолётов
Aircraft failure chance (%)|飞机故障概率 (%)|Aircraft failure chance (%)|Aircraft failure chance (%)|Aircraft failure chance (%)|Шанс отказа самолёта (%)
Protect story partner group|保护剧情同伴|Protect story partner group|Protect story partner group|Protect story partner group|Защита сюжетного напарника
Lock criminal profile|锁定原版犯罪档案|Lock criminal profile|Lock criminal profile|Lock criminal profile|Блокировка профиля игры
Infected enemy relationships|感染者敌对关系|Infected enemy relationships|Infected enemy relationships|Infected enemy relationships|Враждебность заражённых
Custom soundtrack|自定义背景音乐|Custom soundtrack|Custom soundtrack|Custom soundtrack|Своя музыка
Soundtrack volume (%)|背景音乐音量 (%)|Soundtrack volume (%)|Soundtrack volume (%)|Soundtrack volume (%)|Громкость музыки (%)
Loop soundtrack|循环播放|Loop soundtrack|Loop soundtrack|Loop soundtrack|Повтор музыки
Select MP3|选择 MP3|Select MP3|Select MP3|Select MP3|Выбрать MP3
Pause for vehicle radio|车载电台时暂停|Pause for vehicle radio|Pause for vehicle radio|Pause for vehicle radio|Пауза при радио
Pause for local music|附近音乐时暂停|Pause for local music|Pause for local music|Pause for local music|Пауза при местной музыке
Fade in|淡入|Fade in|Fade in|Fade in|Плавное появление
Fade out|淡出|Fade out|Fade out|Fade out|Плавное затухание
Resume delay|恢复延迟|Resume delay|Resume delay|Resume delay|Задержка возобновления
Zone radius (m)|区域半径（米）|Zone radius (m)|Zone radius (m)|Zone radius (m)|Радиус зоны (м)
Mark / remove venue|标记或移除场所|Mark / remove venue|Mark / remove venue|Mark / remove venue|Отметить или убрать место
Restore soundtrack defaults|恢复音乐默认值|Restore soundtrack defaults|Restore soundtrack defaults|Restore soundtrack defaults|Сброс музыки
Allow clipping|允许穿模放置|Allow clipping|Allow clipping|Allow clipping|Разрешить пересечение
Placement guide|放置指南|Placement guide|Placement guide|Placement guide|Подсказки строительства
Preview opacity|预览透明度|Preview opacity|Preview opacity|Preview opacity|Прозрачность предпросмотра
Maximum placement distance|最大放置距离|Maximum placement distance|Maximum placement distance|Maximum placement distance|Макс. дальность размещения
Streaming distance|加载距离|Streaming distance|Streaming distance|Streaming distance|Дистанция подгрузки
Shelter radius|庇护所半径|Shelter radius|Shelter radius|Shelter radius|Радиус убежища
Placed object limit|放置物体上限|Placed object limit|Placed object limit|Placed object limit|Лимит объектов
Turn speed|旋转速度|Turn speed|Turn speed|Turn speed|Скорость поворота
Fine speed (%)|精确移动速度 (%)|Fine speed (%)|Fine speed (%)|Fine speed (%)|Точная скорость (%)
Rest hours|休息时长|Rest hours|Rest hours|Rest hours|Часы отдыха
Auto close gates|自动关门|Auto close gates|Auto close gates|Auto close gates|Автозакрытие ворот
Close delay (s)|关闭延迟（秒）|Close delay (s)|Close delay (s)|Close delay (s)|Задержка закрытия (с)
Lock after auto close|自动关闭后上锁|Lock after auto close|Lock after auto close|Lock after auto close|Запереть после закрытия
Pickup radius (metres)|拾取半径（米）|Pickup radius (metres)|Pickup radius (metres)|Pickup radius (metres)|Радиус подбора (м)
Collect repeated models|拾取重复武器|Collect repeated models|Collect repeated models|Collect repeated models|Подбирать повторные модели
Collect Legendary weapons|拾取传说武器|Collect Legendary weapons|Collect Legendary weapons|Collect Legendary weapons|Подбирать легендарное оружие
Weapon pickup notices|拾取武器通知|Weapon pickup notices|Weapon pickup notices|Weapon pickup notices|Уведомления о подборе
Pickup sound|拾取音效|Pickup sound|Pickup sound|Pickup sound|Звук подбора
Full inventory retry (seconds)|背包满后重试（秒）|Full inventory retry (seconds)|Full inventory retry (seconds)|Full inventory retry (seconds)|Повтор при полном рюкзаке (с)
FieldKit Lab|FieldKit 实验室|FieldKit Lab|FieldKit Lab|FieldKit Lab|Лаборатория FieldKit
Control center|控制中心|Control center|Control center|Control center|Центр управления
Item context|物品操作|Item context|Item context|Item context|Действия с предметом
Use / confirm|使用或确认|Use / confirm|Use / confirm|Use / confirm|Использовать / подтвердить
Close / back|关闭或返回|Close / back|Close / back|Close / back|Закрыть / назад
Remove / drop|移除或丢弃|Remove / drop|Remove / drop|Remove / drop|Снять / выбросить
Inventory search|搜索物品|Inventory search|Inventory search|Inventory search|Поиск в инвентаре
Inventory sort|物品排序|Inventory sort|Inventory sort|Inventory sort|Сортировка
Weapon locker|武器柜|Weapon locker|Weapon locker|Weapon locker|Шкаф оружия
Mark favorite|添加收藏|Mark favorite|Mark favorite|Mark favorite|В избранное
Holster weapon|收起武器|Holster weapon|Holster weapon|Holster weapon|Убрать оружие
Wall / fence grip (hold)|攀爬墙壁或围栏（按住）|Wall / fence grip (hold)|Wall / fence grip (hold)|Wall / fence grip (hold)|Захват стены/забора (удерживать)
Reset camera|重置相机|Reset camera|Reset camera|Reset camera|Сброс камеры
Party menu|队伍菜单|Party menu|Party menu|Party menu|Меню отряда
Place|放置|Place|Place|Place|Разместить
Undo|撤销|Undo|Undo|Undo|Отменить
Redo|重做|Redo|Redo|Redo|Повторить
Grid|网格|Grid|Grid|Grid|Сетка
Raise|升高|Raise|Raise|Raise|Поднять
Lower|降低|Lower|Lower|Lower|Опустить
Rotate left|向左旋转|Rotate left|Rotate left|Rotate left|Поворот влево
Rotate right|向右旋转|Rotate right|Rotate right|Rotate right|Поворот вправо
Guard type|守卫类型|Guard type|Guard type|Guard type|Тип охраны
Post guard|部署守卫|Post guard|Post guard|Post guard|Поставить охранника
Saintly|圣洁|Saintly|Saintly|Saintly|Святой
Kind|仁慈|Kind|Kind|Kind|Добрый
Cruel|残忍|Cruel|Cruel|Cruel|Жестокий
Malevolent|极恶|Malevolent|Malevolent|Malevolent|Злобный
Alignment|阵营|Alignment|Alignment|Alignment|Мировоззрение
Pet fed|已喂食|Pet fed|Pet fed|Pet fed|Питомец накормлен
Pet hydrated|已喂水|Pet hydrated|Pet hydrated|Pet hydrated|Питомец напоен
FACTIONS|阵营|FRAKTIONEN|FACCIONES|FACTIONS|ФРАКЦИИ
FIELDKIT / FACTIONS|FIELDKIT / 阵营|FIELDKIT / FRAKTIONEN|FIELDKIT / FACCIONES|FIELDKIT / FACTIONS|FIELDKIT / ФРАКЦИИ
Advanced medical|高级医疗|Erweiterte Medizin|Medicina avanzada|Médecine avancée|Расширенная медицина
Injury bleeding|伤口出血|Wundblutung|Hemorragias|Saignement|Кровотечение
Injury fractures|骨折|Knochenbrüche|Fracturas|Fractures|Переломы
Injury penalties|受伤惩罚|Verletzungsfolgen|Penalizaciones por heridas|Pénalités de blessure|Последствия травм
Body condition HUD|身体状态界面|Körperzustandsanzeige|Indicador corporal|Indicateur corporel|Индикатор состояния тела
Tourniquet|止血带|Tourniquet|Torniquete|Garrot|Жгут
Trauma splint|固定夹板|Traumaschiene|Férula|Attelle|Шина
HEAL ALL / FIRST AID KIT|全部治疗 / 急救包|ALLES HEILEN / ERSTE HILFE|CURAR TODO / BOTIQUÍN|TOUT SOIGNER / TROUSSE|ЛЕЧИТЬ ВСЁ / АПТЕЧКА
Register ownership|登记车辆|Fahrzeug registrieren|Registrar vehículo|Immatriculer|Регистрация автомобиля
Standard tracker|标准追踪器|Standard-Tracker|Rastreador estándar|Traceur standard|Стандартный трекер
Advanced tracker|高级追踪器|Erweiterter Tracker|Rastreador avanzado|Traceur avancé|Продвинутый трекер
Select tracking target|选择追踪目标|Trackingziel wählen|Elegir objetivo|Sélectionner le suivi|Выбрать цель слежения
Remove registration|取消登记|Registrierung entfernen|Eliminar registro|Retirer immatriculation|Удалить регистрацию
Survivor factions|幸存者阵营|Überlebendenfraktionen|Facciones de supervivientes|Factions de survivants|Фракции выживших
Faction warfare|阵营战争|Fraktionskriege|Guerra de facciones|Guerre des factions|Война фракций
PLAYER STANDING|角色声望|SPIELERRUF|REPUTACIÓN DEL JUGADOR|RÉPUTATION DU JOUEUR|РЕПУТАЦИЯ ИГРОКА
WORLD DIPLOMACY|阵营关系|DIPLOMATIE|DIPLOMACIA|DIPLOMATIE|ДИПЛОМАТИЯ
WARFARE PAUSED|战争暂停|KRIEG PAUSIERT|GUERRA EN PAUSA|GUERRE EN PAUSE|ВОЙНА ПРИОСТАНОВЛЕНА
AT WAR|战争中|IM KRIEG|EN GUERRA|EN GUERRE|В СОСТОЯНИИ ВОЙНЫ
LOCKED WAR|永久战争|DAUERKRIEG|GUERRA PERMANENTE|GUERRE PERMANENTE|ПОСТОЯННАЯ ВОЙНА
CEASEFIRE|停火|WAFFENRUHE|ALTO EL FUEGO|CESSEZ-LE-FEU|ПЕРЕМИРИЕ
TENSE|关系恶化|ANGESPANNT|TENSIÓN|TENSION|НАПРЯЖЁННО
PERMANENT ENEMY|永久敌人|DAUERFEIND|ENEMIGO PERMANENTE|ENNEMI PERMANENT|ПОСТОЯННЫЙ ВРАГ
LOSSES|损失|VERLUSTE|BAJAS|PERTES|ПОТЕРИ
The Remnants|残军|Die Überreste|Los Remanentes|Les Vestiges|Остатки
The Forsaken|遗弃者|Die Verlassenen|Los Abandonados|Les Abandonnés|Отверженные
The Sanctuary|庇护所|Das Refugium|El Santuario|Le Sanctuaire|Убежище
The Ascended|升华者|Die Aufgestiegenen|Los Ascendidos|Les Ascensionnés|Вознесённые
The Black Division|黑色部门|Die Schwarze Division|La División Negra|La Division noire|Чёрный дивизион
The Infected|感染者|Die Infizierten|Los Infectados|Les Infectés|Заражённые
SURVIVOR RELATIONS|幸存者关系|BEZIEHUNGEN|RELACIONES|RELATIONS|ОТНОШЕНИЯ
HOSTILE|敌对|FEINDLICH|HOSTIL|HOSTILE|ВРАЖДЕБНО
NON-HOSTILE|非敌对|NICHT FEINDLICH|NO HOSTIL|NON HOSTILE|НЕВРАЖДЕБНО
WARY|警惕|MISSTRAUISCH|RECELOSO|MÉFIANT|НАСТОРОЖЕННО
NEUTRAL|中立|NEUTRAL|NEUTRAL|NEUTRE|НЕЙТРАЛЬНО
ALLIED|盟友|VERBÜNDET|ALIADO|ALLIÉ|СОЮЗНИК
LOCKED ENEMY|永久敌对|DAUERFEIND|ENEMIGO PERMANENTE|ENNEMI PERMANENT|ВЕЧНЫЙ ВРАГ
LOCAL TERRITORY|本地领地|LOKALES GEBIET|TERRITORIO LOCAL|TERRITOIRE LOCAL|МЕСТНАЯ ТЕРРИТОРИЯ
RELATIONS WITH OTHER FACTIONS|与其他阵营的关系|ANDERE FRAKTIONEN|OTRAS FACCIONES|AUTRES FACTIONS|ДРУГИЕ ФРАКЦИИ
CONTRACTS|合约|AUFTRÄGE|CONTRATOS|CONTRATS|КОНТРАКТЫ
RESEARCH|研究|FORSCHUNG|INVESTIGACIÓN|RECHERCHE|Исследования
IMPLANTS|植入体|IMPLANTATE|IMPLANTES|IMPLANTS|Импланты
RADIATION|辐射|STRAHLUNG|RADIACIÓN|RADIATION|РАДИАЦИЯ
FACE MASK|防毒面罩|ATEMMASKE|MÁSCARA|MASQUE|ПРОТИВОГАЗ
Radiation mode|辐射模式|Strahlungsmodus|Modo radiación|Mode radiation|Режим радиации
Radiation weather|辐射天气|Strahlungswetter|Clima radiactivo|Météo radioactive|Радиационная погода
Severe radiation weather|恶劣辐射天气|Schweres Strahlungswetter|Clima radiactivo severo|Tempête radioactive|Суровая радиационная погода
Radiation affects NPCs|辐射影响NPC|Strahlung betrifft NPCs|Radiación afecta NPC|Radiation affecte PNJ|Радиация влияет на NPC
NPC radiation radius (m)|NPC辐射半径（米）|NPC-Strahlungsradius (m)|Radio de radiación NPC (m)|Rayon de radiation PNJ (m)|Радиус радиации NPC (м)
Radiation intensity|辐射强度|Strahlungsintensität|Intensidad de radiación|Intensité de radiation|Интенсивность радиации
Radiation HUD|辐射界面|Strahlungs-HUD|HUD de radiación|HUD radiation|Индикатор радиации
Anti-Rad pills|抗辐射药片|Antistrahlungstabletten|Pastillas antirradiación|Pilules antiradiation|Антирадиационные таблетки
Respirator filter|面罩滤芯|Atemschutzfilter|Filtro de respirador|Filtre respiratoire|Фильтр респиратора
Civilian respirator|民用呼吸面罩|Zivile Atemmaske|Respirador civil|Respirateur civil|Гражданский респиратор
Responder gas mask|救援防毒面具|Einsatzgasmaske|Máscara de respuesta|Masque d'intervention|Противогаз спасателя
Hazmat gas mask|防化面具|Schutzgasmaske|Máscara Hazmat|Masque Hazmat|Защитный противогаз
LAZARUS sealed respirator|拉撒路密封面罩|LAZARUS-Dichtmaske|Respirador sellado LAZARUS|Respirateur étanche LAZARUS|Респиратор LAZARUS
FIELDKIT / CONTRACTS|FIELDKIT / 合约|FIELDKIT / AUFTRÄGE|FIELDKIT / CONTRATOS|FIELDKIT / CONTRATS|FIELDKIT / КОНТРАКТЫ
CONTRACTS OF LEONIDA|莱奥尼达合约|AUFTRÄGE IN LEONIDA|CONTRATOS DE LEONIDA|CONTRATS DE LEONIDA|КОНТРАКТЫ ЛЕОНИДЫ
AVAILABLE CONTRACTS|可接合约|VERFÜGBARE AUFTRÄGE|CONTRATOS DISPONIBLES|CONTRATS DISPONIBLES|ДОСТУПНЫЕ КОНТРАКТЫ
ACTIVE CONTRACTS|进行中|AKTIVE AUFTRÄGE|CONTRATOS ACTIVOS|CONTRATS ACTIFS|АКТИВНЫЕ КОНТРАКТЫ
NO ACTIVE CONTRACTS|暂无活跃合约|KEINE AKTIVEN AUFTRÄGE|SIN CONTRATOS ACTIVOS|AUCUN CONTRAT ACTIF|НЕТ АКТИВНЫХ КОНТРАКТОВ
CONTRACT PAYOUT|合约报酬|AUFTRAGSLOHN|PAGO DEL CONTRATO|PRIME DU CONTRAT|НАГРАДА
CONTRACT ACCEPTED|已接合约|AUFTRAG ANGENOMMEN|CONTRATO ACEPTADO|CONTRAT ACCEPTÉ|КОНТРАКТ ПРИНЯТ
CONTRACT COMPLETE|合约完成|AUFTRAG ABGESCHLOSSEN|CONTRATO COMPLETADO|CONTRAT TERMINÉ|КОНТРАКТ ВЫПОЛНЕН
Enable Contracts|启用合约|Aufträge aktivieren|Activar contratos|Activer les contrats|Включить контракты
Contract objective HUD|合约目标显示|Auftrags-HUD|HUD de objetivos|HUD des objectifs|Цели контракта на экране
Contract map markers|合约地图标记|Auftragskartenmarker|Marcadores de contrato|Repères de contrat|Метки контрактов
Left ring|左手戒指|Linker Ring|Anillo izquierdo|Bague gauche|Левое кольцо
Right ring|右手戒指|Rechter Ring|Anillo derecho|Bague droite|Правое кольцо
Necklace|项链|Halskette|Collar|Collier|Ожерелье
Set|套装|Set|Conjunto|Ensemble|Комплект
Legendary footwear|传奇鞋履|Legendäre Schuhe|Calzado legendario|Chaussures légendaires|Легендарная обувь
Skyfall Treads|天降战靴|Himmelsstiefel|Botas Celestes|Bottes du ciel|Небесные ботинки
Eternal Covenant|永恒契约|Ewiger Bund|Pacto eterno|Pacte éternel|Вечный завет
Covenant Signet|契约印戒|Bundessiegelring|Sello del pacto|Chevalière du pacte|Перстень завета
Covenant Seal|契约之印|Bundessiegel|Sello eterno|Sceau du pacte|Печать завета
Eternal Pendant|永恒吊坠|Ewiger Anhänger|Colgante eterno|Pendentif éternel|Вечная подвеска
Black Lazarus|黑色拉撒路|Schwarzer Lazarus|Lázaro negro|Lazare noir|Чёрный Лазарь
Obsidian Vow|黑曜石誓言|Obsidianschwur|Voto de obsidiana|Serment d'obsidienne|Обсидиановая клятва
Void Circuit|虚空电路|Leerenkreis|Circuito del vacío|Circuit du vide|Контур пустоты
Lazarus Reliquary|拉撒路圣物|Lazarusreliquiar|Relicario de Lázaro|Reliquaire de Lazare|Реликварий Лазаря
Ascension, extraction & jewelry|飞升、提取与珠宝|Aufstieg, Extraktion & Schmuck|Ascensión, extracción y joyas|Ascension, extraction et bijoux|Вознесение, извлечение и украшения
Grace, Blessings and relic jewelry|恩典、祝福与圣物珠宝|Gnade, Segen und Reliquienschmuck|Gracia, bendiciones y joyas|Grâce, bénédictions et bijoux|Милость, благословения и реликвии
Fall protection while falling and briefly on landing.|坠落与着地时短暂保护。|Schutz beim Fallen und kurz bei der Landung.|Protección al caer y al aterrizar brevemente.|Protection pendant la chute et peu après l'atterrissage.|Защита при падении и кратко при приземлении.
2 pieces: +25% max health. 3 pieces: +50% max stamina, 20% damage reduction.|2件：最大生命+25%。3件：最大耐力+50%，减伤20%。|2 Teile: +25% max. LP. 3 Teile: +50% Ausdauer, 20% Schadensreduktion.|2 piezas: +25% salud máx. 3 piezas: +50% resistencia y 20% reducción de daño.|2 pièces : +25% PV max. 3 pièces : +50% endurance et 20% réduction des dégâts.|2 предмета: +25% макс. здоровья. 3: +50% выносливости, снижение урона на 20%.
2 pieces: +20% accuracy. 3 pieces: +0.5 focus/sec, 15% damage reduction.|2件：精准+20%。3件：专注充能每秒+0.5，减伤15%。|2 Teile: +20% Präzision. 3 Teile: +0.5 Fokus/Sek., 15% Schadensreduktion.|2 piezas: +20% precisión. 3 piezas: +0.5 concentración/s y 15% reducción de daño.|2 pièces : +20% précision. 3 pièces : +0.5 concentration/s et 15% réduction des dégâts.|2 предмета: +20% точности. 3: +0.5 концентрации/сек, снижение урона на 15%.
Keep one access shortcut|请保留一个打开快捷键|Eine Zugriffstaste behalten|Conserva un acceso directo|Conserver un raccourci d'accès|Оставьте одну клавишу доступа
FieldKit closed: player hurt|受到伤害，界面已关闭|FieldKit geschlossen: Schaden|FieldKit cerrado: daño recibido|FieldKit fermé : dégâts subis|FieldKit закрыт: получен урон
Industry|工业生产|Industrie|Industria|Industrie|Производство
FIELDKIT / INDUSTRY|FIELDKIT / 工业生产|FIELDKIT / INDUSTRIE|FIELDKIT / INDUSTRIA|FIELDKIT / INDUSTRIE|FIELDKIT / ПРОИЗВОДСТВО
Power / Bitcoin|电力 / 比特币|Strom / Bitcoin|Energía / Bitcoin|Énergie / Bitcoin|Энергия / биткоин
Recipes|配方|Rezepte|Recetas|Recettes|Рецепты
Production queue|生产队列|Produktionswarteschlange|Cola de producción|File de production|Очередь производства
Blueprints|蓝图|Baupläne|Planos|Plans|Чертежи
Dismantle|拆解|Zerlegen|Desmontar|Démonter|Разобрать
Power on|通电|Strom an|Energía activa|Alimentation active|Питание включено
Power off|断电|Strom aus|Energía inactiva|Alimentation coupée|Питание отключено
Master power|总电源|Hauptstrom|Energía principal|Alimentation générale|Главное питание
Automatic mining|自动挖矿|Automatisches Mining|Minería automática|Minage automatique|Автоматический майнинг
Install GPU|安装显卡|GPU installieren|Instalar GPU|Installer un GPU|Установить GPU
Remove GPU|取下显卡|GPU entfernen|Retirar GPU|Retirer un GPU|Извлечь GPU
Installed GPUs|已安装显卡|Installierte GPUs|GPU instaladas|GPU installés|Установленные GPU
Bitcoin farm|比特币矿场|Bitcoin-Farm|Granja de Bitcoin|Ferme Bitcoin|Биткоин-ферма
Projected gross / hour|预计每小时收入|Brutto pro Stunde|Ingreso bruto por hora|Revenu brut par heure|Доход в час
Next Buck Me credit|下次到账|Nächste Buck Me Gutschrift|Próximo abono Buck Me|Prochain crédit Buck Me|Следующая выплата Buck Me
Confirmed lifetime deposits|累计确认入账|Bestätigte Einzahlungen|Depósitos confirmados|Dépôts confirmés|Подтверждённые выплаты
Receipt locked — check Buck Me|收据锁定，请检查账户|Beleg gesperrt — Buck Me prüfen|Recibo bloqueado: revisar Buck Me|Reçu verrouillé : vérifier Buck Me|Квитанция заблокирована — проверьте Buck Me
Payout pending|等待付款|Auszahlung ausstehend|Pago pendiente|Paiement en attente|Ожидается выплата
Output ready|产出就绪|Ergebnis bereit|Producción lista|Production prête|Продукция готова
Blueprint ready|蓝图已学|Bauplan verfügbar|Plano disponible|Plan disponible|Чертёж изучен
Blueprint locked|蓝图未解锁|Bauplan gesperrt|Plano bloqueado|Plan verrouillé|Чертёж заблокирован
Learned|已学习|Gelernt|Aprendido|Appris|Изучено
Undiscovered|未发现|Unentdeckt|Sin descubrir|Non découvert|Не найдено
Auto repeat|自动重复|Automatisch wiederholen|Repetición automática|Répétition automatique|Автоповтор
Scrap metal|废金属|Metallschrott|Chatarra|Ferraille|Металлолом
Polymer|聚合物|Polymer|Polímero|Polymère|Полимер
Weapon parts|武器零件|Waffenteile|Piezas de armas|Pièces d'armes|Оружейные детали
Precision components|精密零件|Präzisionsteile|Componentes de precisión|Composants de précision|Прецизионные детали
Weapon frame|武器框架|Waffenrahmen|Armazón de arma|Carcasse d'arme|Оружейная рама
Electronic components|电子元件|Elektronikbauteile|Componentes electrónicos|Composants électroniques|Электронные компоненты
Circuit board|电路板|Leiterplatte|Placa de circuito|Circuit imprimé|Печатная плата
Graphics card|显卡|Grafikkarte|Tarjeta gráfica|Carte graphique|Видеокарта
Copper wire|铜线|Kupferdraht|Cable de cobre|Fil de cuivre|Медный провод
Fabric roll|布卷|Stoffrolle|Rollo de tela|Rouleau de tissu|Рулон ткани
Medical components|医疗材料|Medizinmaterial|Componentes médicos|Composants médicaux|Медицинские материалы
Chemical compounds|化合物|Chemische Stoffe|Compuestos químicos|Composés chimiques|Химические соединения
Mechanical parts|机械零件|Mechanische Teile|Piezas mecánicas|Pièces mécaniques|Механические детали
Advanced alloy|高级合金|Hochleistungslegierung|Aleación avanzada|Alliage avancé|Улучшенный сплав
Common blueprint|普通蓝图|Gewöhnlicher Bauplan|Plano común|Plan commun|Обычный чертёж
Uncommon blueprint|优良蓝图|Ungewöhnlicher Bauplan|Plano poco común|Plan inhabituel|Необычный чертёж
Rare blueprint|稀有蓝图|Seltener Bauplan|Plano raro|Plan rare|Редкий чертёж
Epic blueprint|史诗蓝图|Epischer Bauplan|Plano épico|Plan épique|Эпический чертёж
Legendary blueprint|传奇蓝图|Legendärer Bauplan|Plano legendario|Plan légendaire|Легендарный чертёж
Ascended blueprint|飞升蓝图|Aufstiegsbauplan|Plano ascendido|Plan ascendant|Чертёж вознесения
Production collected|已领取产出|Produktion abgeholt|Producción recogida|Production récupérée|Продукция получена
Generator power required|需要发电机供电|Generatorstrom erforderlich|Se requiere energía|Générateur requis|Требуется питание генератора
Not enough generator fuel|发电机燃料不足|Zu wenig Generatorbrennstoff|Combustible insuficiente|Carburant insuffisant|Недостаточно топлива
Base of Operations updated|行动基地已更新|Operationsbasis aktualisiert|Base de operaciones actualizada|Base d'opérations mise à jour|Оперативная база обновлена
No entries|没有项目|Keine Einträge|Sin entradas|Aucune entrée|Нет записей
Named / Skyfall Treads|天降战靴|Himmelsstiefel|Botas Celestes|Bottes du ciel|Небесные ботинки
Named / Covenant Signet|契约印戒|Bundessiegelring|Sello del pacto|Chevalière du pacte|Перстень завета
Named / Covenant Seal|契约之印|Bundessiegel|Sello eterno|Sceau du pacte|Печать завета
Named / Eternal Pendant|永恒吊坠|Ewiger Anhänger|Colgante eterno|Pendentif éternel|Вечная подвеска
Named / Obsidian Vow|黑曜石誓言|Obsidianschwur|Voto de obsidiana|Serment d'obsidienne|Обсидиановая клятва
Named / Void Circuit|虚空电路|Leerenkreis|Circuito del vacío|Circuit du vide|Контур пустоты
Named / Lazarus Reliquary|拉撒路圣物|Lazarusreliquiar|Relicario de Lázaro|Reliquaire de Lazare|Реликварий Лазаря
Common production blueprint|普通蓝图|Gewöhnlicher Bauplan|Plano común|Plan commun|Обычный чертёж
Uncommon production blueprint|优良蓝图|Ungewöhnlicher Bauplan|Plano poco común|Plan inhabituel|Необычный чертёж
Rare production blueprint|稀有蓝图|Seltener Bauplan|Plano raro|Plan rare|Редкий чертёж
Epic production blueprint|史诗蓝图|Epischer Bauplan|Plano épico|Plan épique|Эпический чертёж
Legendary production blueprint|传奇蓝图|Legendärer Bauplan|Plano legendario|Plan légendaire|Легендарный чертёж
Ascended production blueprint|飞升蓝图|Aufstiegsbauplan|Plano ascendido|Plan ascendant|Чертёж вознесения
Gravitas Boots|重力战靴|Gravitas-Stiefel|Botas Gravitas|Bottes Gravitas|Ботинки Гравитас
Seraph Striders|炽天使战靴|Seraph-Stiefel|Botas Serafín|Bottes Séraphin|Сапоги Серафима
Dismiss uncertain receipt|清除未确认收据|Unklaren Beleg verwerfen|Descartar recibo incierto|Ignorer le reçu incertain|Сбросить сомнительную квитанцию
No locked receipt|没有锁定收据|Kein gesperrter Beleg|Sin recibo bloqueado|Aucun reçu verrouillé|Нет заблокированной квитанции
Locked — never repeat credit|已锁定，不重复付款|Gesperrt — keine erneute Zahlung|Bloqueado: no repetir abono|Verrouillé : aucun second crédit|Заблокировано — не повторять выплату
Build the Bitcoin Farm|先建造比特币矿场|Bitcoin-Farm bauen|Construye la granja Bitcoin|Construisez la ferme Bitcoin|Постройте биткоин-ферму
Finish the current mining cycle first|先完成当前挖矿周期|Aktuellen Mining-Zyklus abschließen|Termina el ciclo de minería actual|Terminez le cycle de minage actuel|Сначала завершите текущий цикл майнинга
No GPU available or rack full|无可用显卡或机架已满|Keine GPU verfügbar oder Rack voll|Sin GPU disponible o soporte lleno|GPU indisponible ou baie pleine|Нет GPU или стойка заполнена
No GPU installed or backpack full|未安装显卡或背包已满|Keine GPU installiert oder Rucksack voll|Sin GPU instalada o mochila llena|Aucun GPU installé ou sac plein|Нет GPU или рюкзак полон
All facility production slots are occupied|所有生产位已占用|Alle Produktionsplätze belegt|Todos los espacios de producción ocupados|Tous les emplacements de production occupés|Все производственные ячейки заняты
Find or purchase a blueprint first|先寻找或购买蓝图|Zuerst einen Bauplan finden oder kaufen|Busca o compra un plano primero|Trouvez ou achetez un plan d'abord|Сначала найдите или купите чертёж
Production is not ready|产出尚未完成|Produktion noch nicht fertig|Producción aún no lista|Production non terminée|Производство ещё не завершено
Backpack full; completed output retained|背包已满，保留产出|Rucksack voll; Ergebnis bleibt erhalten|Mochila llena; producción conservada|Sac plein ; production conservée|Рюкзак полон; продукция сохранена
Weapon delivery unavailable|无法交付武器|Waffenlieferung nicht verfügbar|Entrega de arma no disponible|Livraison d'arme indisponible|Доставка оружия недоступна
Weapon template is not verified|武器模板未验证|Waffenvorlage nicht verifiziert|Modelo de arma sin verificar|Modèle d'arme non vérifié|Шаблон оружия не подтверждён
Save refused; no changes applied|保存失败，未修改|Speichern verweigert; keine Änderungen|Guardado rechazado; sin cambios|Sauvegarde refusée ; aucun changement|Сохранение отклонено; без изменений
Confirm recipe and material reservation|确认配方与材料消耗|Rezept und Materialreservierung bestätigen|Confirma receta y reserva de materiales|Confirmer recette et réservation|Подтвердите рецепт и резерв материалов
Confirm dismantling this trade weapon|确认拆解这件交易武器|Zerlegung der Handelswaffe bestätigen|Confirma el despiece de esta arma|Confirmer le démontage de l'arme|Подтвердите разбор торгового оружия
Confirm permanent dismantling|确认永久拆解|Endgültige Zerlegung bestätigen|Confirma el despiece permanente|Confirmer le démontage définitif|Подтвердите окончательный разбор
Confirm twice to dismantle|确认两次以拆解|Zweimal bestätigen zum Zerlegen|Confirma dos veces para desmontar|Confirmer deux fois pour démonter|Подтвердите дважды для разбора
Confirm to reserve materials|确认消耗材料|Materialreservierung bestätigen|Confirma para reservar materiales|Confirmer pour réserver les matériaux|Подтвердите резерв материалов
Select and confirm twice to start|选择后确认两次开始|Auswählen und zweimal bestätigen|Selecciona y confirma dos veces|Sélectionner puis confirmer deux fois|Выберите и подтвердите дважды
Industrial production / blueprints|工业生产 / 蓝图|Industrieproduktion / Baupläne|Producción industrial / planos|Production industrielle / plans|Промышленное производство / чертежи
Module batches|模块生产|Modulchargen|Lotes de módulos|Lots des modules|Производство модулей
Open station|打开工作站|Station öffnen|Abrir estación|Ouvrir station|Открыть станцию
Batch table|生产列表|Chargenliste|Lista de lotes|Liste des lots|Список партий
Open Bitcoin Farm|打开比特币矿场|Bitcoin-Farm öffnen|Abrir granja Bitcoin|Ouvrir ferme Bitcoin|Открыть биткоин-ферму
Base overview|基地概览|Basisübersicht|Vista de base|Vue de la base|Обзор базы
Hash rate|算力|Hashrate|Tasa hash|Taux de hachage|Хешрейт
Power draw|耗电量|Leistung|Consumo eléctrico|Puissance|Потребление
Fuel / cycle|每轮燃料|Kraftstoff/Zyklus|Combustible/ciclo|Carburant/cycle|Топливо за цикл
Est. net / hour|预计每小时净收入|Netto pro Stunde|Neto estimado/hora|Revenu net/h estimé|Чистый доход в час
Graphics cards|显卡|Grafikkarten|Tarjetas gráficas|Cartes graphiques|Видеокарты
Facility batch|设施生产|Modulproduktion|Producción de módulo|Production du module|Производство модуля
No GPUs|无显卡|Keine GPUs|Sin GPU|Aucun GPU|Нет GPU
Fuel low|燃料不足|Kraftstoff knapp|Poco combustible|Carburant faible|Мало топлива
GPU rack|显卡机架|GPU-Rack|Rack de GPU|Rack GPU|Стойка GPU
GPU rack / simulated mining|显卡机架 / 模拟挖矿|GPU-Rack / Mining-Simulation|Rack GPU / minería simulada|Rack GPU / minage simulé|Стойка GPU / симуляция майнинга
Buy GPUs from Wrench. Fuel is prepaid per 10-minute cycle.|向扳手购买显卡，每10分钟预付燃料。|GPUs bei Wrench kaufen. Treibstoff je 10-Minuten-Zyklus im Voraus.|Compra GPU a Wrench. Combustible anticipado por ciclo de 10 minutos.|Achetez les GPU chez Wrench. Carburant prépayé par cycle de 10 minutes.|Купите GPU у Ренча. Топливо оплачивается заранее на каждые 10 минут.
Learning consumes one blueprint and permanently unlocks recipes.|学习消耗一张蓝图并永久解锁配方。|Lernen verbraucht einen Bauplan und schaltet Rezepte dauerhaft frei.|Aprender consume un plano y desbloquea recetas permanentemente.|Apprendre consomme un plan et débloque les recettes définitivement.|Изучение расходует чертёж и навсегда открывает рецепты.
Purchase common to rare; higher blueprints come from loot or research.|普通至稀有蓝图可购买，更高级蓝图来自战利品或研究。|Gewöhnliche bis seltene kaufen; höhere aus Beute oder Forschung.|Compra planos comunes a raros; los superiores se obtienen por botín o investigación.|Achetez les plans communs à rares ; les autres viennent du butin ou de la recherche.|Обычные и редкие можно купить; лучшие — из добычи или исследований.
Recover weapon parts, scrap and higher-tier components.|回收武器零件、废料和高级零件。|Waffenteile, Schrott und hochwertige Teile zurückgewinnen.|Recupera piezas de armas, chatarra y componentes superiores.|Récupérez des pièces d'armes, ferraille et composants supérieurs.|Получите оружейные детали, лом и улучшенные компоненты.
Only trade weapons are eligible. Equipped, favorites and ascended weapons are protected.|仅可拆解交易武器，已装备、收藏及飞升武器受保护。|Nur Handelswaffen. Ausgerüstete, favorisierte und aufgestiegene Waffen sind geschützt.|Solo armas de comercio. Equipadas, favoritas y ascendidas están protegidas.|Armes de commerce uniquement. Armes équipées, favorites et ascendantes protégées.|Только торговое оружие. Экипированное, избранное и вознесённое защищено.
Named / Gravitas Boots|重力战靴|Gravitas-Stiefel|Botas Gravitas|Bottes Gravitas|Ботинки Гравитас
Named / Seraph Striders|炽天使战靴|Seraph-Stiefel|Botas Serafín|Bottes Séraphin|Сапоги Серафима
Power grid|电网|Stromnetz|Red eléctrica|Réseau électrique|Энергосеть
Generator capacity|发电机容量|Generatorleistung|Capacidad del generador|Capacité du générateur|Мощность генератора
Total demand|总负载|Gesamtbedarf|Demanda total|Demande totale|Общая нагрузка
Available power|可用功率|Freie Leistung|Potencia disponible|Puissance disponible|Свободная мощность
Utilization|使用率|Auslastung|Utilización|Utilisation|Загрузка
Power history / last 5 minutes|最近5分钟用电记录|Stromverlauf / letzte 5 Minuten|Historial eléctrico / últimos 5 minutos|Historique électrique / 5 dernières minutes|История нагрузки / последние 5 минут
Collecting live samples|正在收集实时数据|Messwerte werden erfasst|Recopilando datos|Collecte des données|Сбор текущих данных
Power limit|功率上限|Leistungsgrenze|Límite de potencia|Limite de puissance|Предел мощности
Overload — existing work continues|过载，当前生产继续|Überlast — laufende Arbeit wird fortgesetzt|Sobrecarga: continúa la producción actual|Surcharge : production en cours maintenue|Перегрузка — текущие работы продолжаются
Standby|待机|Standby|Espera|Veille|Ожидание
Batches|批次|Chargen|Lotes|Lots|Партии
Crafting|制作|Herstellung|Fabricación|Fabrication|Производство
Mining|挖矿|Mining|Minería|Minage|Майнинг
Generator capacity exceeded; upgrade Power plant|超过发电机容量，请升级发电站|Generatorleistung überschritten; Kraftwerk ausbauen|Capacidad excedida; mejora la central|Capacité dépassée ; améliorez la centrale|Мощность превышена; улучшите электростанцию
BUY REFILL|购买燃料|TANK KAUFEN|COMPRAR LLENADO|ACHETER LE PLEIN|КУПИТЬ ТОПЛИВО
CONFIRM REFILL|确认加油|TANKKAUF BESTÄTIGEN|CONFIRMAR LLENADO|CONFIRMER LE PLEIN|ПОДТВЕРДИТЬ ЗАПРАВКУ
WALLET / CONFIRM TWICE|现金 / 确认两次|BARGELD / ZWEIMAL BESTÄTIGEN|EFECTIVO / CONFIRMAR DOS VECES|ESPÈCES / CONFIRMER DEUX FOIS|НАЛИЧНЫЕ / ПОДТВЕРДИТЬ ДВАЖДЫ
INTEL|情报|LAGE|INTEL|RENSEIGNEMENTS|СВОДКА
OUTBREAK INTELLIGENCE|疫情情报|AUSBRUCHSLAGE|INTELIGENCIA DEL BROTE|SUIVI DE L'ÉPIDÉMIE|СВОДКА ЭПИДЕМИИ
DISTRICTS|区域|DISTRIKTE|DISTRITOS|DISTRICTS|РАЙОНЫ
TRANSMISSION|传播|AUSBREITUNG|TRANSMISIÓN|TRANSMISSION|РАСПРОСТРАНЕНИЕ
FACTION DATA|阵营数据|FRAKTIONSDATEN|DATOS DE FACCIONES|DONNÉES DES FACTIONS|ДАННЫЕ ФРАКЦИЙ
LOCATIONS|地点|STANDORTE|UBICACIONES|EMPLACEMENTS|МЕСТА
EST. POPULATION|估计人口|GESCH. BEVÖLKERUNG|POBLACIÓN EST.|POPULATION EST.|ОЦЕНКА НАСЕЛЕНИЯ
UNINFECTED|未感染|NICHT INFIZIERT|NO INFECTADOS|NON INFECTÉS|НЕЗАРАЖЁННЫЕ
DECEASED|死亡|VERSTORBEN|FALLECIDOS|DÉCÉDÉS|ПОГИБШИЕ
INFECTION RATE|感染率|INFEKTIONSRATE|TASA DE INFECCIÓN|TAUX D'INFECTION|ДОЛЯ ЗАРАЖЁННЫХ
POPULATION|人口|BEVÖLKERUNG|POBLACIÓN|POPULATION|НАСЕЛЕНИЕ
INFECTION %|感染率 %|INFEKTION %|INFECCIÓN %|INFECTION %|ЗАРАЖЕНИЕ %
DISTRICT|区域|DISTRIKT|DISTRITO|DISTRICT|РАЙОН
NORTHERN COAST|北部海岸|NORDKÜSTE|COSTA NORTE|CÔTE NORD|СЕВЕРНОЕ ПОБЕРЕЖЬЕ
NORTHERN HIGHLANDS|北部高地|NÖRDLICHES HOCHLAND|TIERRAS ALTAS DEL NORTE|HAUTES TERRES DU NORD|СЕВЕРНЫЕ ВЫСОТЫ
EASTERN COAST|东部海岸|OSTKÜSTE|COSTA ESTE|CÔTE EST|ВОСТОЧНОЕ ПОБЕРЕЖЬЕ
WESTERN HARBOR|西部港口|WESTHAFEN|PUERTO OESTE|PORT OUEST|ЗАПАДНАЯ ГАВАНЬ
CENTRAL BASIN|中央盆地|ZENTRALBECKEN|CUENCA CENTRAL|BASSIN CENTRAL|ЦЕНТРАЛЬНАЯ НИЗМЕННОСТЬ
WESTERN FOOTHILLS|西部丘陵|WESTLICHES HÜGELLAND|COLINAS DEL OESTE|COLLINES DE L'OUEST|ЗАПАДНЫЕ ПРЕДГОРЬЯ
VICE CITY REGION|罪恶城区域|REGION VICE CITY|REGIÓN VICE CITY|RÉGION DE VICE CITY|РАЙОН ВАЙС-СИТИ
BARRIER ISLANDS|屏障岛|BARRIEREINSELN|ISLAS BARRERA|ÎLES BARRIÈRES|БАРЬЕРНЫЕ ОСТРОВА
SOUTHERN WETLANDS|南部湿地|SÜDLICHE FEUCHTGEBIETE|HUMEDALES DEL SUR|MARAIS DU SUD|ЮЖНЫЕ БОЛОТА
SOUTHERN KEYS|南部群岛|SÜDLICHE KEYS|CAYOS DEL SUR|CAYES DU SUD|ЮЖНЫЕ ОСТРОВА
OUTBREAK ACTIVE|疫情进行中|AUSBRUCH AKTIV|BROTE ACTIVO|ÉPIDÉMIE ACTIVE|ЭПИДЕМИЯ АКТИВНА
OUTBREAK PAUSED|疫情暂停|AUSBRUCH PAUSIERT|BROTE EN PAUSA|ÉPIDÉMIE EN PAUSE|ЭПИДЕМИЯ НА ПАУЗЕ
CALIBRATED|已校准|KALIBRIERT|CALIBRADO|CALIBRÉ|ОТКАЛИБРОВАНО
UNREFERENCED|未校准|NICHT KALIBRIERT|SIN CALIBRAR|NON CALIBRÉ|БЕЗ ПРИВЯЗКИ
TRANSMISSION / LAST 5 MINUTES|传播 / 最近5分钟|AUSBREITUNG / LETZTE 5 MIN|TRANSMISIÓN / ÚLTIMOS 5 MIN|TRANSMISSION / 5 DERNIÈRES MIN|РАСПРОСТРАНЕНИЕ / 5 МИН
CONFIRMED TRACKED DEATHS|已确认追踪死亡|BESTÄTIGTE ERFASSTE TOTE|MUERTES REGISTRADAS|DÉCÈS OBSERVÉS|ПОДТВЕРЖДЁННЫЕ СМЕРТИ
FACTION SECTORS / OUTPOSTS|阵营据点|FRAKTIONSSEKTOREN|SECTORES DE FACCIONES|SECTEURS DES FACTIONS|СЕКТОРЫ ФРАКЦИЙ
TACTICAL GRID / N|战术网格 / 北|TAKTIKRASTER / N|CUADRÍCULA TÁCTICA / N|GRILLE TACTIQUE / N|ТАКТИЧЕСКАЯ СЕТКА / С
CLAIMED|已占领|BESETZT|OCUPADO|OCCUPÉ|ЗАХВАЧЕН
SURVEYED|已侦察|ERKUNDET|OBSERVADO|OBSERVÉ|РАЗВЕДАН
MORTALITY|死亡率|STERBLICHKEIT|MORTALIDAD|MORTALITÉ|СМЕРТНОСТЬ
NEW CASES / MIN|新增病例 / 分钟|NEUE FÄLLE / MIN|CASOS NUEVOS / MIN|NOUVEAUX CAS / MIN|НОВЫЕ СЛУЧАИ / МИН
DEATHS / MIN|死亡 / 分钟|TOTE / MIN|MUERTES / MIN|DÉCÈS / MIN|СМЕРТЕЙ / МИН
VITALS|生命状态|Vitalwerte|Signos vitales|Constantes vitales|Жизненные показатели
COMBAT|战斗|Kampf|Combate|Combat|Бой
STATUS|状态|Status|Estado|État|Состояние
LAST KNOWN / PROTECTED|最后记录 / 保护模式|Letzter Stand / geschützt|Último dato / protegido|Dernière lecture / protégé|Последние данные / защита
Native readback / calculated / conditional|原生读数 / 计算值 / 条件效果|Spielwerte / berechnet / bedingt|Datos del juego / cálculo / condicional|Valeurs du jeu / calcul / conditionnel|Данные игры / расчёт / условия
Health / capacity|生命值 / 上限|Gesundheit / Maximum|Salud / capacidad|Santé / capacité|Здоровье / максимум
Stamina / capacity|耐力 / 上限|Ausdauer / Maximum|Resistencia / capacidad|Endurance / capacité|Выносливость / максимум
Focus / capacity|专注 / 上限|Fokus / Maximum|Concentración / capacidad|Concentration / capacité|Концентрация / максимум
Armor points (native)|护甲值（原生）|Rüstungspunkte (Spiel)|Puntos de armadura (juego)|Points d'armure (jeu)|Очки брони (игра)
Health / stamina game ranks|生命 / 耐力游戏等级|Gesundheits- / Ausdauerrang|Nivel de salud / resistencia|Rang santé / endurance|Ранг здоровья / выносливости
Stamina depletion (native)|耐力消耗（原生）|Ausdauerverbrauch (Spiel)|Consumo de resistencia (juego)|Dépense d'endurance (jeu)|Расход выносливости (игра)
Focus recharge / sec (eligible)|专注恢复 / 秒（可用时）|Fokus / Sekunde (wenn aktiv)|Concentración / s (disponible)|Concentration / s (si active)|Восстановление концентрации / с
Maximum health gear bonus|装备生命上限加成|Ausrüstung: Max. Gesundheit|Equipo: salud máxima|Équipement : santé max.|Бонус экипировки к здоровью
Stamina rank gear bonus|装备耐力等级加成|Ausrüstung: Ausdauerrang|Equipo: rango de resistencia|Équipement : rang d'endurance|Бонус экипировки к выносливости
Backpack load / capacity|背包负重 / 容量|Rucksacklast / Kapazität|Carga / capacidad de mochila|Charge / capacité du sac|Вес / вместимость рюкзака
Incoming damage resistance (requested)|伤害抗性（请求值）|Schadensresistenz (angefordert)|Resistencia al daño (solicitada)|Résistance aux dégâts (demandée)|Сопротивление урону (запрос)
Armor contribution (calculated)|护甲减伤（计算值）|Rüstungsschutz (berechnet)|Protección de armadura (cálculo)|Protection d'armure (calcul)|Защита брони (расчёт)
Weapon damage (calculated)|武器伤害（计算值）|Waffenschaden (berechnet)|Daño de arma (cálculo)|Dégâts de l'arme (calcul)|Урон оружия (расчёт)
Critical chance|暴击率|Kritische Trefferchance|Probabilidad de crítico|Chance de critique|Шанс критического удара
Critical total damage|暴击总伤害|Kritischer Gesamtschaden|Daño crítico total|Dégâts critiques totaux|Общий критический урон
Confirmed critical hits / extra HP|已确认暴击 / 额外伤害|Bestätigte Krits / Zusatzschaden|Críticos confirmados / daño extra|Critiques confirmés / dégâts supplémentaires|Критические попадания / доп. урон
Melee factor (unarmed)|近战倍率（徒手）|Nahkampf (waffenlos)|Factor cuerpo a cuerpo (desarmado)|Facteur mêlée (sans arme)|Множитель ближнего боя (без оружия)
Run speed bonus (eligible)|跑速加成（可用时）|Lauftempo (wenn aktiv)|Velocidad de carrera (disponible)|Vitesse de course (si active)|Бонус скорости бега
Jump vertical target|跳跃垂直速度目标|Vertikales Sprungziel|Velocidad vertical de salto|Vitesse verticale du saut|Целевая скорость прыжка
Flight upgrade|飞行升级|Flugupgrade|Mejora de vuelo|Amélioration de vol|Улучшение полёта
No modifier confirmed|未确认修改|Keine Änderung bestätigt|Sin modificador confirmado|Aucun modificateur confirmé|Модификатор не подтверждён
Upgrade not detected on worn shoes|未检测到所穿鞋子的升级|Upgrade an getragenen Schuhen fehlt|Mejora no detectada en el calzado|Amélioration absente des chaussures|Улучшение на надетой обуви не найдено
Clothing powers disabled|服装能力已禁用|Kleidungseffekte deaktiviert|Poderes de ropa desactivados|Pouvoirs vestimentaires désactivés|Эффекты одежды отключены
Shot spread (last requested)|射击散布（最后请求）|Streuung (letzte Anforderung)|Dispersión (última solicitud)|Dispersion (dernière demande)|Разброс (последний запрос)
Movement noise (last requested)|移动噪音（最后请求）|Bewegungslärm (letzte Anforderung)|Ruido (última solicitud)|Bruit (dernière demande)|Шум движения (последний запрос)
Infection resistance (gear)|感染抗性（装备）|Infektionsresistenz (Ausrüstung)|Resistencia infección (equipo)|Résistance à l'infection (équipement)|Защита от инфекции (экипировка)
Bleed resistance (gear)|流血抗性（装备）|Blutungsresistenz (Ausrüstung)|Resistencia sangrado (equipo)|Résistance au saignement (équipement)|Защита от кровотечения (экипировка)
Fracture resistance (gear)|骨折抗性（装备）|Frakturresistenz (Ausrüstung)|Resistencia fracturas (equipo)|Résistance aux fractures (équipement)|Защита от переломов (экипировка)
Regeneration / second (max HP fraction)|生命再生 / 秒（上限比例）|Regeneration / Sek. (Max. HP)|Regeneración / s (salud máx.)|Régénération / s (santé max.)|Регенерация / с (доля макс. HP)
Swim speed|游泳速度|Schwimmtempo|Velocidad de nado|Vitesse de nage|Скорость плавания
Climbing assistance|攀爬辅助|Kletterhilfe|Asistencia de escalada|Aide à l'escalade|Помощь при подъёме
Vehicle torque bonus|车辆扭矩加成|Drehmomentbonus|Bono de par motor|Bonus de couple|Бонус крутящего момента
Equipment XP|装备经验加成|Ausrüstungs-EP|XP de equipo|XP d'équipement|Опыт от экипировки
Artifact / implant / research XP|神器 / 植入体 / 研究经验|Artefakt / Implantat / Forschung EP|XP artefacto / implante / investigación|XP artefact / implant / recherche|Опыт артефакта / импланта / исследований
Held weapon|手持武器|Geführte Waffe|Arma en mano|Arme tenue|Оружие в руках
Weapon workshop level|武器工坊等级|Waffenwerkstattlevel|Nivel de taller de arma|Niveau d'atelier de l'arme|Уровень оружейной мастерской
Weapon ascension|武器飞升|Waffenaufstieg|Ascensión del arma|Ascension de l'arme|Вознесение оружия
Injury movement penalty|伤势移动惩罚|Verletzungs-Malus Bewegung|Penalización de movimiento|Malus de déplacement|Штраф движения от травм
Injury melee penalty|伤势近战惩罚|Verletzungs-Malus Nahkampf|Penalización de combate cercano|Malus de mêlée|Штраф ближнего боя от травм
Health cap requested|请求的生命上限|Angefordertes Gesundheitsmaximum|Salud máxima solicitada|Santé max. demandée|Запрошенный максимум здоровья
Ped health cap / separate|角色生命上限（独立）|Ped-Maximum / separat|Máximo del personaje / separado|Maximum du personnage / distinct|Максимум персонажа / отдельно
Focus availability|专注可用状态|Fokusverfügbarkeit|Disponibilidad de concentración|Disponibilité de concentration|Доступность концентрации
Meter unavailable|数值不可读取|Leiste nicht verfügbar|Medidor no disponible|Jauge indisponible|Шкала недоступна
FOCUS AVAILABILITY UNKNOWN|专注可用状态未知|Fokusverfügbarkeit unbekannt|Disponibilidad desconocida|Disponibilité inconnue|Доступность концентрации неизвестна
FOCUS READBACK UNAVAILABLE|专注读数不可用|Fokuswert nicht verfügbar|Lectura de concentración no disponible|Lecture de concentration indisponible|Нет показаний концентрации
PED CAP ONLY|仅角色生命上限|Nur Ped-Maximum|Solo máximo del personaje|Maximum du personnage uniquement|Только максимум персонажа
LEFT / RIGHT: DETAIL TABS|左 / 右：详细标签|LINKS / RECHTS: DETAILREITER|IZQ. / DER.: PESTAÑAS|GAUCHE / DROITE : ONGLETS|ВЛЕВО / ВПРАВО: ВКЛАДКИ
UP / DOWN: SCROLL DETAILS|上 / 下：滚动详情|HOCH / RUNTER: DETAILS SCROLLEN|ARRIBA / ABAJO: DESPLAZAR|HAUT / BAS : DÉFILER|ВВЕРХ / ВНИЗ: ПРОКРУТКА
UP / DOWN: SELECT ATTRIBUTE|上 / 下：选择属性|HOCH / RUNTER: ATTRIBUT WÄHLEN|ARRIBA / ABAJO: ATRIBUTO|HAUT / BAS : ATTRIBUT|ВВЕРХ / ВНИЗ: АТРИБУТ
LEFT REFUND / RIGHT SPEND|左退回 / 右升级|LINKS ERSTATTEN / RECHTS VERGEBEN|IZQ. DEVOLVER / DER. GASTAR|GAUCHE REMBOURSER / DROITE ATTRIBUER|ВЛЕВО ВОЗВРАТ / ВПРАВО УЛУЧШЕНИЕ
SWITCH TO ATTRIBUTES|切换到属性|ZU ATTRIBUTEN|IR A ATRIBUTOS|VERS ATTRIBUTS|К АТРИБУТАМ
SWITCH TO DETAILS|切换到详情|ZU DETAILS|IR A DETALLES|VERS DÉTAILS|К ДЕТАЛЯМ
EDIT ATTRIBUTES|编辑属性|ATTRIBUTE ÄNDERN|EDITAR ATRIBUTOS|MODIFIER ATTRIBUTS|ИЗМЕНИТЬ АТРИБУТЫ
Equip or unlock items to populate|装备或解锁物品以显示|Gegenstände ausrüsten oder freischalten|Equipa o desbloquea objetos|Équipez ou débloquez des objets|Экипируйте или откройте предметы
]]):gmatch("[^\n]+") do
 local en,zh,de,es,fr,ru=row:match("^([^|]+)|([^|]+)|([^|]+)|([^|]+)|([^|]+)|(.+)$")
 if en then phrase[en:upper()]={en,zh,de,es,fr,ru} end
end
local H
local function hant()
 if not H then H=require("@/fieldkit_hant") end
 return H
end
local newWords={
 ["CLEAR ALL KEYBOARD CONTROLS"]={"Clear all keyboard controls","清除所有键盘绑定","Alle Tastaturbelegungen löschen","Borrar controles de teclado","Effacer les commandes clavier","Сбросить все клавиши","清除所有鍵盤綁定","清除所有鍵盤設定"},
 ["CLEAR ALL CONTROLLER CONTROLS"]={"Clear all controller controls","清除所有手柄绑定","Alle Controllerbelegungen löschen","Borrar controles de mando","Effacer les commandes manette","Сбросить кнопки геймпада","清除所有控制器綁定","清除所有手掣設定"},
 ["OTHER DEVICE REMAINS UNCHANGED"]={"Other device remains unchanged","保留另一设备设置","Anderes Gerät bleibt unverändert","El otro dispositivo no cambia","Autre appareil inchangé","Другие настройки сохранены","保留另一裝置設定","保留另一裝置設定"},
 ["CONFIRM CLEAR"]={"Confirm clear","确认清除","Löschen bestätigen","Confirmar borrado","Confirmer l’effacement","Подтвердить сброс","確認清除","確認清除"},
 ["BATTERY EXPANSION"]={"Battery expansion","电池扩展","Batterieerweiterung","Ampliación de batería","Extension de batterie","Расширение батареи","電池擴充","電池擴充"},
 ["CHARGE BATTERIES"]={"Charge batteries","电池充电","Batterien laden","Cargar baterías","Charger les batteries","Зарядить батареи","電池充電","電池充電"},
 ["BATTERY BACKUP"]={"Battery backup","备用电池","Notstrombatterie","Batería de respaldo","Batterie de secours","Резервная батарея","備用電池","後備電池"},
 ["GENERATOR SWITCH"]={"Generator switch","发电机开关","Generatorschalter","Interruptor del generador","Commande du générateur","Выключатель генератора","發電機開關","發電機開關"},
 ["BATTERY"]={"Battery","电池","Batterie","Batería","Batterie","Батарея","電池","電池"},
}
local L180
local function locale180() if not L180 then L180=require("@/fieldkit_locale180") end;return L180 end
local KO
local function localized(key,lang)
 if lang==9 then if not KO then KO=require("@/fieldkit_ko") end;return KO[key:upper()] end
 local added=locale180().get(key,lang);if added then return added end
 local extra=newWords[key:upper()];if extra then return extra[lang] end
 if lang==7 or lang==8 then
  local v=hant().words[key:upper()]
  return v and v[lang-6]
 end
 local t=phrase[key:upper()]
 return t and t[lang]
end
function S.translate(s,lang)
 if not lang or lang==1 then return s end
 local t=localized(s,lang)
 if t then return t end
 local dynamic=locale180().dynamic(s,lang,localized);if dynamic then return dynamic end
 local title,tail=s:match("^([^:]+):%s*(.*)$")
 local label=title and localized(title,lang)
 if label and tail~="" then return label..": "..tail end
 local prefix,value=s:match("^([%a ]-)%s+([%$%+%-%d].*)$")
 local p=prefix and localized(prefix,lang)
 if p then return p.." "..value end
 do
   local lead,rest=s:match("^([%a /]+)%s+([%$%+%-%d].*)$")
   local known=lead and localized(lead:gsub("%s+$",""),lang)
   if known then return known.." "..rest end
   local head,tail=s:match("^(FIELDKIT / )(.+)$")
   local section=tail and localized(tail,lang)
   if head and section then return head..section end
 end
 return s
end
local localArt={
 ["角色"]={1,66,34},
 ["Персонаж"]={2,160,33},
 ["角色面板"]={3,130,34},
 ["Лист персонажа"]={4,257,33},
 ["天赋"]={5,66,33},
 ["Таланты"]={6,134,26},
 ["物品栏"]={7,98,34},
 ["Инвентарь"]={8,173,33},
 ["商店"]={9,66,34},
 ["Магазин"]={10,134,26},
 ["财务"]={11,66,34},
 ["Финансы"]={12,147,26},
 ["小队"]={13,66,34},
 ["Отряд"]={14,99,33},
 ["宠物"]={15,66,34},
 ["Питомцы"]={16,147,33},
 ["车库"]={17,66,34},
 ["Гараж"]={18,96,33},
 ["图鉴"]={19,66,34},
 ["Кодекс"]={20,112,33},
 ["武器升级"]={21,130,34},
 ["Улучшения оружия"]={22,300,33},
 ["服装升级"]={23,130,34},
 ["Улучшения одежды"]={24,306,33},
 ["建造"]={25,66,34},
 ["Строительство"]={26,237,33},
 ["设置"]={27,66,33},
 ["Настройки"]={28,173,35},
 ["常规"]={29,66,34},
 ["Общие"]={30,110,36},
 ["成长"]={31,66,34},
 ["Развитие"]={32,148,26},
 ["能力"]={33,66,34},
 ["Способности"]={34,208,29},
 ["键盘"]={35,66,34},
 ["Клавиатура"]={36,187,33},
 ["手柄"]={37,66,34},
 ["Геймпад"]={38,133,35},
 ["疫情"]={39,66,34},
 ["Вспышка"]={40,145,26},
 ["音乐"]={41,66,34},
 ["Музыка"]={42,120,33},
 ["裂隙"]={43,66,34},
 ["Разломы"]={44,140,26},
 ["相机"]={45,66,34},
 ["Камера"]={46,118,33},
 ["移动"]={47,66,34},
 ["Движение"]={48,163,33},
 ["战利品"]={49,98,34},
 ["Добыча"]={50,124,36},
 ["语言"]={51,66,34},
 ["Язык"]={52,81,26},
 ["界面语言"]={53,130,34},
 ["Язык интерфейса"]={54,280,35},
 ["第一人称"]={55,130,34},
 ["Вид от первого лица"]={56,324,33},
 ["攀墙"]={57,66,34},
 ["Лазание по стенам"]={58,299,26},
 ["攀爬体力"]={59,130,34},
 ["Расход выносливости"]={60,344,33},
 ["市民密度"]={61,130,34},
 ["Плотность населения"]={62,343,26},
 ["拾取武器"]={63,130,34},
 ["Подбор оружия"]={64,248,36},
 ["最低稀有度"]={65,162,34},
 ["Минимальная редкость"]={66,372,33},
 ["交易"]={67,66,34},
 ["Торговля"]={68,146,33},
 ["保留"]={69,66,34},
 ["Оставить"]={70,148,26},
 ["手动"]={71,66,34},
 ["Вручную"]={72,141,33},
 ["购买"]={73,66,34},
 ["Купить"]={74,113,33},
 ["出售"]={75,66,34},
 ["Продать"]={76,135,33},
 ["弹药"]={77,66,34},
 ["Боеприпасы"]={78,198,33},
 ["提取"]={79,66,34},
 ["Извлечь"]={80,132,26},
 ["附近"]={81,66,34},
 ["Рядом"]={82,101,33},
 ["配装"]={83,66,34},
 ["Снаряжение"]={84,198,33},
 ["全部"]={85,66,34},
 ["Всё"]={86,56,26},
 ["武器"]={87,66,33},
 ["Оружие"]={88,124,33},
 ["护甲"]={89,66,34},
 ["Броня"]={90,100,33},
 ["服装"]={91,66,34},
 ["Одежда"]={92,124,33},
 ["背包"]={93,66,34},
 ["Рюкзак"]={94,119,26},
 ["医疗"]={95,66,34},
 ["Медицина"]={96,163,33},
 ["收藏"]={97,66,34},
 ["Избранное"]={98,176,36},
 ["储物柜"]={99,98,34},
 ["Шкаф"]={100,95,34},
 ["使用"]={101,66,34},
 ["Использовать"]={102,222,26},
 ["取消"]={103,66,34},
 ["Отмена"]={104,121,26},
 ["丢弃一个"]={105,130,34},
 ["Выбросить один"]={106,262,36},
 ["丢弃整组"]={107,130,34},
 ["Выбросить стопку"]={108,289,36},
 ["丢弃数量"]={109,130,34},
 ["Выбрать количество"]={110,326,36},
 ["丢弃武器"]={111,130,34},
 ["Выбросить оружие"]={112,301,36},
 ["拾取"]={113,66,34},
 ["Подобрать"]={114,173,36},
 ["重命名"]={115,98,34},
 ["Переименовать"]={116,250,33},
 ["升级"]={117,66,34},
 ["Улучшить"]={118,152,33},
 ["力量"]={119,66,34},
 ["Сила"]={120,80,26},
 ["心肺"]={121,66,33},
 ["Кардио"]={122,119,33},
 ["专注"]={123,66,34},
 ["Концентрация"]={124,232,33},
 ["活力"]={125,66,34},
 ["Живучесть"]={126,172,33},
 ["体力"]={127,66,34},
 ["Выносливость"]={128,230,26},
 ["枪法"]={129,66,34},
 ["Меткость"]={130,148,26},
 ["潜行"]={131,66,34},
 ["Скрытность"]={132,190,33},
 ["驾驶"]={133,66,34},
 ["Вождение"]={134,162,33},
 ["奔跑速度"]={135,130,34},
 ["Скорость бега"]={136,224,36},
 ["生命值"]={137,98,34},
 ["Здоровье"]={138,153,33},
 ["伤害"]={139,66,34},
 ["Урон"]={140,79,33},
 ["精准度"]={141,98,34},
 ["Точность"]={142,146,26},
 ["射程"]={143,66,34},
 ["Дальность"]={144,169,33},
 ["射速"]={145,66,34},
 ["Скорострельность"]={146,294,33},
 ["空"]={147,34,32},
 ["Пусто"]={148,93,33},
 ["就绪"]={149,66,34},
 ["Готово"]={150,108,26},
 ["开"]={151,34,31},
 ["Вкл."]={152,69,26},
 ["关"]={153,34,34},
 ["Выкл."]={154,93,26},
 ["善恶值"]={155,98,34},
 ["Карма"]={156,101,33},
 ["善良"]={157,66,34},
 ["Добро"]={158,103,36},
 ["邪恶"]={159,66,32},
 ["Зло"]={160,60,26},
 ["中立"]={161,66,34},
 ["Нейтральный"]={162,218,35},
 ["天使"]={163,66,34},
 ["Ангельский"]={164,183,28},
 ["恶魔"]={165,66,34},
 ["Демонический"]={166,236,35},
 ["喂食"]={167,66,34},
 ["Кормить"]={168,139,33},
 ["喂水"]={169,66,34},
 ["Поить"]={170,99,26},
 ["头盔"]={171,66,34},
 ["Шлем"]={172,92,26},
 ["手套"]={173,66,34},
 ["Перчатки"]={174,153,33},
 ["防弹衣"]={175,98,34},
 ["Бронежилет"]={176,197,33},
 ["鞋子"]={177,66,34},
 ["Обувь"]={178,97,36},
 ["裤子"]={179,66,34},
 ["Брюки"]={180,107,33},
 ["上衣"]={181,66,34},
 ["Рубашка"]={182,138,36},
 ["夹克"]={183,66,34},
 ["Куртка"]={184,110,33},
 ["爆炸弹药"]={185,130,34},
 ["Взрывные патроны"]={186,307,33},
 ["火箭爆炸强化"]={187,194,34},
 ["Ракетный взрыв"]={188,257,35},
 ["燃烧弹"]={189,98,34},
 ["Зажигательные патроны"]={190,392,33},
 ["风暴闪电"]={191,130,34},
 ["Молния"]={192,125,26},
 ["念力冲击"]={193,130,34},
 ["Силовой толчок"]={194,256,28},
 ["隐身"]={195,66,34},
 ["Невидимость"]={196,213,33},
 ["武器伤害"]={197,130,34},
 ["Урон оружия"]={198,204,33},
 ["武器等级"]={199,130,34},
 ["Уровень оружия"]={200,258,33},
 ["饥饿"]={201,66,34},
 ["Голод"]={202,93,33},
 ["水分"]={203,66,34},
 ["Гидратация"]={204,186,33},
 ["随身现金"]={205,130,34},
 ["Наличные"]={206,163,26},
 ["身高"]={207,66,34},
 ["Рост"]={208,73,26},
 ["体重"]={209,66,34},
 ["Вес"]={210,57,26},
 ["睡眠"]={211,66,33},
 ["Сон"]={212,62,26},
 ["营养"]={213,66,34},
 ["Питание"]={214,137,26},
 ["热量"]={215,66,34},
 ["Калории"]={216,139,33},
 ["体型"]={217,66,34},
 ["Телосложение"]={218,230,26},
 ["肌肉"]={219,66,34},
 ["Мышцы"]={220,123,33},
 ["体脂"]={221,66,34},
 ["Жир"]={222,71,33},
 ["专注值"]={223,98,34},
 ["Шкала концентрации"]={224,341,33},
 ["已拥有"]={225,98,34},
 ["В наличии"]={226,166,26},
 ["已装备"]={227,98,34},
 ["Экипировано"]={228,215,33},
 ["普通"]={229,66,34},
 ["Обычный"]={230,152,29},
 ["强化"]={231,66,34},
 ["Улучшенный"]={232,201,35},
 ["特殊"]={233,66,34},
 ["Особый"]={234,124,29},
 ["精英"]={235,66,34},
 ["Элитный"]={236,142,28},
 ["传说"]={237,66,34},
 ["Легендарный"]={238,215,35},
 ["锁定"]={239,66,34},
 ["Заблокировано"]={240,250,36},
 ["食物"]={241,66,34},
 ["Еда"]={242,58,33},
 ["饮料"]={243,66,34},
 ["Напитки"]={244,138,26},
 ["药物"]={245,66,34},
 ["Препараты"]={246,178,33},
 ["补剂"]={247,66,34},
 ["Добавки"]={248,138,36},
 ["装备"]={249,66,34},
 ["Экипировка"]={250,193,33},
 ["杂项"]={251,66,34},
 ["Разное"]={252,112,26},
 ["预设"]={253,66,33},
 ["Профили"]={254,150,34},
 ["恢复默认"]={255,130,34},
 ["Сбросить настройки"]={256,326,36},
 ["已启用"]={257,98,34},
 ["Включено"]={258,162,26},
 ["已禁用"]={259,98,33},
 ["Отключено"]={260,181,26},
 ["搜索"]={261,66,34},
 ["Поиск"]={262,99,26},
 ["确认"]={263,66,34},
 ["Подтвердить"]={264,208,33},
 ["关闭"]={265,66,34},
 ["Закрыть"]={266,136,33},
 ["召唤"]={267,66,34},
 ["Призвать"]={268,151,33},
 ["遗弃"]={269,66,34},
 ["击杀"]={270,66,34},
 ["Убить"]={271,94,29},
 ["训练升一级"]={272,162,34},
 ["Тренировка +1"]={273,233,33},
 ["释放或召回"]={274,162,34},
 ["Отпустить/позвать"]={275,302,35},
 ["实时角色资料"]={276,194,34},
 ["Профиль персонажа"]={277,327,34},
 ["个人成长"]={278,130,34},
 ["Личное развитие"]={279,274,33},
 ["最高等级"]={280,130,34},
 ["Макс. уровень"]={281,225,33},
 ["可用点数"]={282,130,34},
 ["Доступные очки"]={283,258,33},
 ["游戏接口未提供"]={284,226,34},
 ["Нет данных игры"]={285,270,33},
 ["裸身感染者"]={286,162,34},
 ["Обнажённые заражённые"]={287,409,36},
 ["模组总开关"]={288,162,34},
 ["Главный переключатель"]={289,387,35},
 ["仅自由模式"]={290,162,34},
 ["Только свободная игра"]={291,366,36},
 ["物品栏菜单"]={292,162,34},
 ["Меню инвентаря"]={293,268,33},
 ["角色菜单"]={294,130,34},
 ["Меню персонажа"]={295,272,33},
 ["幸存者队伍"]={296,162,34},
 ["Отряд выживших"]={297,274,33},
 ["宠物管理"]={298,130,34},
 ["Управление питомцами"]={299,375,33},
 ["实时车库"]={300,130,34},
 ["战斗中打开物品栏"]={301,258,34},
 ["Инвентарь в бою"]={302,270,36},
 ["实验室手机应用"]={303,226,34},
 ["Приложение лаборатории"]={304,418,36},
 ["常规通知"]={305,130,34},
 ["Общие уведомления"]={306,326,36},
 ["加载画面"]={307,130,34},
 ["Изображения загрузки"]={308,364,36},
 ["宠物无敌"]={309,130,34},
 ["Неуязвимость питомцев"]={310,385,33},
 ["替换武器轮盘"]={311,194,34},
 ["Заменить колесо оружия"]={312,395,33},
 ["武器管理"]={313,130,34},
 ["Управление оружием"]={314,337,33},
 ["服装与护甲"]={315,162,34},
 ["Одежда и броня"]={316,256,36},
 ["背包与地面物品"]={317,226,34},
 ["Рюкзак и тайники"]={318,285,28},
 ["医疗和食物"]={319,162,34},
 ["Медицина и еда"]={320,252,33},
 ["物资商店"]={321,130,34},
 ["Магазин припасов"]={322,292,33},
 ["武器柜与后备箱"]={323,226,34},
 ["Шкаф оружия и багажник"]={324,406,36},
 ["敌人随机武器掉落"]={325,258,34},
 ["Случайная добыча оружия"]={326,422,36},
 ["掉落诊断"]={327,130,34},
 ["Диагностика добычи"]={328,333,36},
 ["地面战利品标记"]={329,226,34},
 ["Метки добычи"]={330,227,36},
 ["武器掉落概率 (%)"]={331,252,37},
 ["Шанс выпадения оружия (%)"]={332,454,35},
 ["生效的消耗品"]={333,194,34},
 ["Активные эффекты"]={334,307,34},
 ["扩展物资"]={335,130,34},
 ["Расширенные припасы"]={336,367,33},
 ["消耗品负面效果"]={337,226,34},
 ["Штрафы расходников"]={338,347,34},
 ["自动补充随身弹药"]={339,258,34},
 ["Автопополнение патронов"]={340,425,33},
 ["使用 BUCK ME 支付"]={341,282,34},
 ["Оплата через BUCK ME"]={342,357,33},
 ["经验系统"]={343,130,33},
 ["Система опыта"]={344,237,26},
 ["经验条"]={345,98,33},
 ["Шкала опыта"]={346,209,26},
 ["经验通知"]={347,130,33},
 ["Уведомления об опыте"]={348,362,36},
 ["角色属性效果"]={349,194,34},
 ["Эффекты характеристик"]={350,390,34},
 ["经验倍率"]={351,130,34},
 ["Множитель опыта"]={352,286,26},
 ["等级与属性上限"]={353,226,34},
 ["Предел уровня и характеристик"]={354,505,33},
 ["飞行"]={355,66,34},
 ["Полёт"]={356,97,26},
 ["跳跃强化"]={357,130,34},
 ["Улучшение прыжка"]={358,305,33},
 ["护甲升级"]={359,130,34},
 ["Улучшение брони"]={360,280,36},
 ["无损护甲"]={361,130,34},
 ["Неразрушимая броня"]={362,343,36},
 ["手套升级"]={363,130,34},
 ["Улучшение перчаток"]={364,328,33},
 ["武器升级与能力"]={365,226,34},
 ["Улучшения и силы оружия"]={366,414,33},
 ["火箭爆炸"]={367,130,34},
 ["闪电"]={368,66,33},
 ["武器工坊"]={369,130,34},
 ["Мастерская оружия"]={370,311,33},
 ["商人交易"]={371,130,34},
 ["Торговцы и продажа"]={372,325,33},
 ["附近拾取"]={373,130,34},
 ["Подбор рядом"]={374,228,36},
 ["扩充长枪容量"]={375,194,34},
 ["Дополнительные слоты оружия"]={376,503,33},
 ["飞行提示"]={377,130,34},
 ["Интерфейс полёта"]={378,296,35},
 ["战斗界面"]={379,130,34},
 ["Боевой интерфейс"]={380,299,35},
 ["感染爆发模式"]={381,194,34},
 ["Режим эпидемии"]={382,269,33},
 ["感染者比例 (%)"]={383,220,37},
 ["Доля заражённых (%)"]={384,341,35},
 ["平民抵抗比例 (%)"]={385,252,37},
 ["Доля сопротивления (%)"]={386,391,35},
 ["血迹外观（实验性）"]={387,290,34},
 ["Кровавый облик (эксперимент)"]={388,496,36},
 ["感染者标记"]={389,162,34},
 ["Метки заражённых"]={390,300,33},
 ["感染模式界面"]={391,194,34},
 ["Интерфейс эпидемии"]={392,343,35},
 ["最小生成距离（米）"]={393,290,34},
 ["Мин. дистанция появления (м)"]={394,481,35},
 ["最大活跃感染者数"]={395,258,34},
 ["Макс. активных заражённых"]={396,446,33},
 ["感染者速度"]={397,162,34},
 ["Скорость заражённых"]={398,349,33},
 ["感染者生命倍率"]={399,226,34},
 ["Множитель здоровья заражённых"]={400,538,33},
 ["感染"]={401,66,34},
 ["Заражение"]={402,177,33},
 ["战利品概率 (%)"]={403,220,37},
 ["Шанс добычи (%)"]={404,273,36},
 ["感染警察"]={405,130,34},
 ["Заражённая полиция"]={406,339,33},
 ["感染军人"]={407,130,34},
 ["Заражённые военные"]={408,345,33},
 ["关闭通缉系统"]={409,194,34},
 ["Отключить розыск"]={410,298,33},
 ["末日天气"]={411,130,34},
 ["Апокалиптическая погода"]={412,414,33},
 ["混乱模式"]={413,130,34},
 ["Режим хаоса"]={414,200,26},
 ["感染模式经验倍率"]={415,258,34},
 ["Множитель опыта эпидемии"]={416,450,33},
 ["室内安全区"]={417,162,34},
 ["Безопасные помещения"]={418,382,33},
 ["随机抢劫事件"]={419,194,34},
 ["Случайные ограбления"]={420,370,36},
 ["枪声吸引"]={421,130,34},
 ["Привлечение выстрелами"]={422,413,33},
 ["夜间活动"]={423,130,34},
 ["Ночная активность"]={424,306,26},
 ["补充感染者"]={425,162,34},
 ["Пополнение заражённых"]={426,399,33},
 ["死亡 NPC 复活"]={427,208,34},
 ["Покойники восстают"]={428,332,28},
 ["饥饿与水分"]={429,162,34},
 ["Голод и жажда"]={430,231,33},
 ["随等级增强感染者"]={431,258,34},
 ["Заражённые по уровню"]={432,375,33},
 ["精英与首领感染者"]={433,258,34},
 ["Элитные заражённые и боссы"]={434,471,36},
 ["Street Thrash 精英变体"]={435,336,34},
 ["Элита Street Thrash"]={436,301,27},
 ["精英与首领发光"]={437,226,34},
 ["Свечение элиты и боссов"]={438,398,29},
 ["精英点燃"]={439,130,34},
 ["Возгорание элиты"]={440,289,33},
 ["尸群遭遇"]={441,130,34},
 ["Орды заражённых"]={442,289,33},
 ["Street Thrash 僵尸外观"]={443,336,34},
 ["Облик Street Thrash"]={444,308,29},
 ["保留尸体"]={445,130,34},
 ["Сохранение трупов"]={446,308,33},
 ["生存目标"]={447,130,34},
 ["Задачи выживания"]={448,304,33},
 ["附近感染者最小数量"]={449,290,34},
 ["Мин. заражённых рядом"]={450,384,33},
 ["NPC 遵守交通法规"]={451,265,34},
 ["NPC соблюдают ПДД"]={452,329,36},
 ["感染者血迹"]={453,162,34},
 ["Кровавые следы"]={454,262,33},
 ["僵尸声音"]={455,130,34},
 ["Звуки зомби"]={456,200,36},
 ["感染模式音量 (%)"]={457,252,37},
 ["Громкость эпидемии (%)"]={458,388,35},
 ["感染者移动倍率"]={459,226,34},
 ["Множитель движения заражённых"]={460,547,33},
 ["首领移动倍率"]={461,194,34},
 ["Множитель движения босса"]={462,442,36},
 ["平民恐慌"]={463,130,34},
 ["Паника гражданских"]={464,330,33},
 ["人群恐慌声音"]={465,194,34},
 ["Звуки паники"]={466,218,33},
 ["交通混乱强度"]={467,194,34},
 ["Интенсивность хаоса на дорогах"]={468,515,33},
 ["救护车响应"]={469,162,34},
 ["Реакция скорой помощи"]={470,388,35},
 ["警察响应"]={471,130,34},
 ["Реакция полиции"]={472,278,33},
 ["消防车响应"]={473,162,34},
 ["Реакция пожарных"]={474,301,33},
 ["军事检查站"]={475,162,34},
 ["Военные блокпосты"]={476,320,29},
 ["紧急增援"]={477,130,34},
 ["Экстренное подкрепление"]={478,422,33},
 ["模拟六星活动"]={479,194,34},
 ["Имитация шести звёзд"]={480,359,33},
 ["增加民航班次"]={481,194,34},
 ["Дополнительные авиарейсы"]={482,455,35},
 ["民航频率倍率"]={483,194,34},
 ["Частота авиарейсов"]={484,318,35},
 ["随机飞机故障"]={485,194,34},
 ["Случайные отказы самолётов"]={486,468,35},
 ["飞机故障概率 (%)"]={487,252,37},
 ["Шанс отказа самолёта (%)"]={488,411,35},
 ["保护剧情同伴"]={489,194,34},
 ["Защита сюжетного напарника"]={490,479,33},
 ["锁定原版犯罪档案"]={491,258,34},
 ["Блокировка профиля игры"]={492,428,34},
 ["感染者敌对关系"]={493,226,34},
 ["Враждебность заражённых"]={494,431,36},
 ["自定义背景音乐"]={495,226,34},
 ["Своя музыка"]={496,200,33},
 ["背景音乐音量 (%)"]={497,252,37},
 ["Громкость музыки (%)"]={498,349,35},
 ["循环播放"]={499,130,34},
 ["Повтор музыки"]={500,241,33},
 ["选择 MP3"]={501,137,34},
 ["Выбрать MP3"]={502,209,36},
 ["车载电台时暂停"]={503,226,34},
 ["Пауза при радио"]={504,264,33},
 ["附近音乐时暂停"]={505,226,34},
 ["Пауза при местной музыке"]={506,422,35},
 ["淡入"]={507,66,32},
 ["Плавное появление"]={508,315,26},
 ["淡出"]={509,66,34},
 ["Плавное затухание"]={510,303,33},
 ["恢复延迟"]={511,130,34},
 ["Задержка возобновления"]={512,409,36},
 ["区域半径（米）"]={513,226,34},
 ["Радиус зоны (м)"]={514,249,35},
 ["标记或移除场所"]={515,226,34},
 ["Отметить или убрать место"]={516,432,36},
 ["恢复音乐默认值"]={517,226,34},
 ["Сброс музыки"]={518,221,36},
 ["允许穿模放置"]={519,194,34},
 ["Разрешить пересечение"]={520,383,33},
 ["放置指南"]={521,130,34},
 ["Подсказки строительства"]={522,407,33},
 ["预览透明度"]={523,162,34},
 ["Прозрачность предпросмотра"]={524,479,33},
 ["最大放置距离"]={525,194,34},
 ["Макс. дальность размещения"]={526,463,33},
 ["加载距离"]={527,130,34},
 ["Дистанция подгрузки"]={528,344,33},
 ["庇护所半径"]={529,162,34},
 ["Радиус убежища"]={530,261,36},
 ["放置物体上限"]={531,194,34},
 ["Лимит объектов"]={532,258,29},
 ["旋转速度"]={533,130,34},
 ["Скорость поворота"]={534,304,33},
 ["精确移动速度 (%)"]={535,252,37},
 ["Точная скорость (%)"]={536,321,35},
 ["休息时长"]={537,130,34},
 ["Часы отдыха"]={538,200,33},
 ["自动关门"]={539,130,34},
 ["Автозакрытие ворот"]={540,324,33},
 ["关闭延迟（秒）"]={541,226,34},
 ["Задержка закрытия (с)"]={542,360,35},
 ["自动关闭后上锁"]={543,226,34},
 ["Запереть после закрытия"]={544,407,33},
 ["拾取半径（米）"]={545,226,34},
 ["Радиус подбора (м)"]={546,304,36},
 ["拾取重复武器"]={547,194,34},
 ["Подбирать повторные модели"]={548,480,36},
 ["拾取传说武器"]={549,194,34},
 ["Подбирать легендарное оружие"]={550,508,36},
 ["拾取武器通知"]={551,194,34},
 ["Уведомления о подборе"]={552,380,36},
 ["拾取音效"]={553,130,34},
 ["Звук подбора"]={554,216,36},
 ["背包满后重试（秒）"]={555,290,34},
 ["Повтор при полном рюкзаке (с)"]={556,497,35},
 ["FieldKit 实验室"]={557,220,34},
 ["Лаборатория FieldKit"]={558,334,36},
 ["控制中心"]={559,130,34},
 ["Центр управления"]={560,294,33},
 ["物品操作"]={561,130,34},
 ["Действия с предметом"]={562,357,35},
 ["使用或确认"]={563,162,34},
 ["Использовать / подтвердить"]={564,452,35},
 ["关闭或返回"]={565,162,34},
 ["Закрыть / назад"]={566,254,35},
 ["移除或丢弃"]={567,162,34},
 ["Снять / выбросить"]={568,293,36},
 ["搜索物品"]={569,130,34},
 ["Поиск в инвентаре"]={570,299,33},
 ["物品排序"]={571,130,34},
 ["Сортировка"]={572,191,33},
 ["武器柜"]={573,98,34},
 ["Шкаф оружия"]={574,220,34},
 ["添加收藏"]={575,130,34},
 ["В избранное"]={576,201,36},
 ["收起武器"]={577,130,34},
 ["Убрать оружие"]={578,235,36},
 ["攀爬墙壁或围栏（按住）"]={579,354,34},
 ["Захват стены/забора (удерживать)"]={580,548,36},
 ["重置相机"]={581,130,34},
 ["Сброс камеры"]={582,224,36},
 ["队伍菜单"]={583,130,34},
 ["Меню отряда"]={584,210,33},
 ["放置"]={585,66,34},
 ["Разместить"]={586,182,26},
 ["撤销"]={587,66,34},
 ["Отменить"]={588,157,26},
 ["重做"]={589,66,34},
 ["Повторить"]={590,171,33},
 ["网格"]={591,66,34},
 ["Сетка"]={592,92,26},
 ["升高"]={593,66,34},
 ["Поднять"]={594,136,33},
 ["降低"]={595,66,34},
 ["Опустить"]={596,149,33},
 ["向左旋转"]={597,130,34},
 ["Поворот влево"]={598,237,33},
 ["向右旋转"]={599,130,34},
 ["Поворот вправо"]={600,257,33},
 ["守卫类型"]={601,130,34},
 ["Тип охраны"]={602,183,33},
 ["部署守卫"]={603,130,34},
 ["Поставить охранника"]={604,342,33},
 ["圣洁"]={605,66,34},
 ["Святой"]={606,114,28},
 ["仁慈"]={607,66,33},
 ["Добрый"]={608,128,36},
 ["残忍"]={609,66,34},
 ["Жестокий"]={610,158,28},
 ["极恶"]={611,66,34},
 ["Злобный"]={612,144,29},
 ["阵营"]={613,66,34},
 ["Мировоззрение"]={614,252,33},
 ["已喂食"]={615,98,34},
 ["Питомец накормлен"]={616,322,33},
 ["已喂水"]={617,98,34},
 ["Питомец напоен"]={618,263,33},
 ["ФРАКЦИИ"]={619,158,35},
 ["合约"]={620,68,4},
 ["КОНТРАКТЫ"]={621,197,28},
 ["研究"]={622,68,4},
 ["Исследования"]={623,230,35},
 ["植入体"]={624,100,36},
 ["Импланты"]={625,168,28},
 ["随身相机第一人称"]={626,260,36},
 ["Вид от нагрудной камеры"]={627,411,37},
 ["回车/A切换，关闭菜单后在自由活动时启用。"]={628,644,38},
 ["Enter/A включает режим. Закройте меню в свободной игре."]={629,946,38},
 ["胸部相机"]={630,132,36},
 ["Нагрудная камера"]={631,292,36},
 ["实验性胸部相机，关闭后使用VISE第一人称。"]={632,646,37},
 ["Экспериментальная камера на груди. Выкл.: вид VISE."]={633,853,36},
 ["广角镜头 / 视野"]={634,223,38},
 ["Широкоугольный объектив / FOV"]={635,533,38},
 ["仅胸部相机，VISE第一人称使用自身视野。"]={636,614,37},
 ["Только нагрудная камера; VISE использует свой угол обзора."]={637,960,38},
 ["旋转延迟（毫秒）"]={638,260,36},
 ["Задержка поворота (мс)"]={639,379,36},
 ["轻微视角延迟，瞄准时关闭。"]={640,420,37},
 ["Небольшая задержка; при прицеливании отключается."]={641,881,38},
 ["相机晃动（%）"]={642,225,36},
 ["Движение камеры (%)"]={643,349,36},
 ["脚步、呼吸和后坐力效果，零为稳定视角。"]={644,612,37},
 ["Шаги, дыхание и отдача. Ноль для стабильного вида."]={645,849,37},
 ["使用原生瞄准相机"]={646,260,36},
 ["Штатная камера прицеливания"]={647,506,36},
 ["瞄准时暂停胸部相机，保持原生瞄具。"]={648,548,37},
 ["Пауза нагрудной камеры при прицеливании; штатные прицелы."]={649,1028,37},
 ["镜头边缘（%）"]={650,225,36},
 ["Края объектива (%)"]={651,310,38},
 ["柔和暗角、轻微污渍与边缘色调。"]={652,484,36},
 ["Мягкая виньетка, лёгкие пятна и оттенок краёв."]={653,764,36},
 ["传感器噪点（%）"]={654,257,36},
 ["Зернистость сенсора (%)"]={655,389,36},
 ["模拟轻微数字噪点，零为关闭。"]={656,452,37},
 ["Лёгкий цифровой шум. Ноль отключает эффект."]={657,764,37},
 ["随身相机时间戳"]={658,228,36},
 ["Время нагрудной камеры"]={659,408,37},
 ["模拟实时指示与UTC时间戳，不录制视频。"]={660,610,37},
 ["Индикатор трансляции и время UTC; записи нет."]={661,772,36},
 ["开启 / 关闭菜单后启用"]={662,319,38},
 ["ВКЛ / закройте меню"]={663,336,37},
 ["开启 / 仅安全步行状态"]={664,319,38},
 ["ВКЛ / только безопасно пешком"]={665,511,30},
 ["胸部相机 / 已启用"]={666,255,38},
 ["Нагрудная камера / активна"]={667,448,36},
 ["VISE第一人称 / 已启用"]={668,321,38},
 ["VISE FPS / активен"]={669,287,28},
 ["VISE第一人称 / 原有视角"]={670,353,38},
 ["VISE FPS / прежний вид"]={671,369,37},
 ["原生瞄准 / 胸部相机暂停"]={672,351,38},
 ["Штатный прицел / пауза"]={673,393,37},
 ["正在检查相机 / 请稍候"]={674,319,38},
 ["Проверка камеры"]={675,287,36},
 ["正在检查VISE相机"]={676,262,36},
 ["Проверка камеры VISE"]={677,361,36},
 ["正在检查相机控制权"]={678,292,36},
 ["Проверка управления камерой"]={679,498,37},
 ["正在恢复原有视角"]={680,260,36},
 ["Возврат прежнего вида"]={681,376,36},
 ["正在恢复相机"]={682,196,36},
 ["Восстановление камеры"]={683,392,36},
 ["正在启用VISE第一人称"]={684,326,36},
 ["Включение VISE FPS"]={685,319,28},
 ["请启用VISE本地控制通道"]={686,358,36},
 ["Включите канал управления VISE"]={687,530,36},
 ["控制权未确认，请重试"]={688,324,37},
 ["Управление не подтверждено; повторите"]={689,662,36},
 ["视角恢复未确认，请重试"]={690,356,37},
 ["Возврат не подтверждён; повторите"]={691,578,36},
 ["VISE第一人称不可用"]={692,294,36},
 ["VISE FPS недоступен"]={693,321,36},
 ["VISE连接不可用"]={694,230,36},
 ["Связь с VISE недоступна"]={695,384,36},
 ["藏身处"]={696,100,36},
 ["УБЕЖИЩЕ"]={697,164,35},
 ["FIELDKIT / 行动基地"]={698,293,38},
 ["FIELDKIT / БАЗА ОПЕРАЦИЙ"]={699,431,42},
 ["FIELDKIT / 小队 / 远征"]={700,320,38},
 ["FIELDKIT / ОТРЯД / ЭКСПЕДИЦИЯ"]={701,515,35},
 ["电力"]={702,68,36},
 ["ЭНЕРГИЯ"]={703,147,28},
 ["补给"]={704,68,36},
 ["ПРИПАСЫ"]={705,163,28},
 ["安保"]={706,68,36},
 ["ОХРАНА"]={707,130,28},
 ["发电站"]={708,100,36},
 ["Электростанция"]={709,259,36},
 ["通风"]={710,68,35},
 ["Вентиляция"]={711,194,35},
 ["净水器"]={712,100,36},
 ["Водоочистка"]={713,207,35},
 ["食堂"]={714,68,36},
 ["Столовая"]={715,151,28},
 ["医务室"]={716,100,36},
 ["Медпункт"]={717,159,36},
 ["防御外围"]={718,132,36},
 ["Периметр"]={719,163,36},
 ["工坊"]={720,68,36},
 ["Мастерская"]={721,187,36},
 ["补给库"]={722,100,36},
 ["Склад"]={723,96,35},
 ["宿舍"]={724,68,36},
 ["Казарма"]={725,137,36},
 ["供暖"]={726,68,36},
 ["Отопление"]={727,179,28},
 ["照明"]={728,68,34},
 ["Освещение"]={729,187,34},
 ["卫生设施"]={730,132,36},
 ["Санитария"]={731,174,36},
 ["军械库"]={732,100,36},
 ["Арсенал"]={733,134,36},
 ["训练场"]={734,100,36},
 ["Полигон"]={735,139,28},
 ["装备架"]={736,100,36},
 ["Стойка"]={737,114,29},
 ["情报中心"]={738,132,36},
 ["Разведцентр"]={739,206,36},
 ["生物实验室"]={740,164,36},
 ["Биолаборатория"]={741,269,38},
 ["矿机"]={742,68,36},
 ["Майнинг"]={743,147,29},
 ["回收站"]={744,100,36},
 ["Утилизация"]={745,191,35},
 ["太阳能阵列"]={746,164,36},
 ["Солнечные панели"]={747,307,28},
 ["空气过滤"]={748,132,36},
 ["Фильтрация"]={749,198,36},
 ["档案库"]={750,100,36},
 ["Архив"]={751,99,36},
 ["健身房"]={752,100,36},
 ["Спортзал"]={753,150,36},
 ["战利品陈列"]={754,164,36},
 ["Трофеи"]={755,121,37},
 ["异常室"]={756,100,36},
 ["Аномальная камера"]={757,323,36},
 ["蒸馏室"]={758,100,36},
 ["Дистиллятор"]={759,207,36},
 ["野战诊所"]={760,132,36},
 ["Полевая клиника"]={761,278,28},
 ["储备箱"]={762,100,36},
 ["Резерв"]={763,113,36},
 ["生产"]={764,68,36},
 ["ПРОИЗВОДСТВО"]={765,266,35},
 ["建造设施"]={766,132,36},
 ["ПОСТРОИТЬ"]={767,198,28},
 ["开始生产"]={768,132,36},
 ["НАЧАТЬ"]={769,125,28},
 ["收取产出"]={770,132,36},
 ["ЗАБРАТЬ"]={771,137,28},
 ["确认升级"]={772,132,36},
 ["ПОДТВЕРДИТЬ"]={773,233,35},
 ["产出就绪"]={774,132,36},
 ["ГОТОВО"]={775,132,28},
 ["生产中"]={776,100,36},
 ["В ПРОИЗВОДСТВЕ"]={777,288,35},
 ["幸存者"]={778,100,36},
 ["ВЫЖИВШИЕ"]={779,201,28},
 ["可用任务"]={780,132,36},
 ["ЗАДАНИЯ"]={781,155,35},
 ["搜寻物资"]={782,132,36},
 ["Поиск припасов"]={783,259,36},
 ["资源收集"]={784,132,36},
 ["Сбор ресурсов"]={785,233,38},
 ["侦察"]={786,68,36},
 ["Разведка"]={787,147,35},
 ["医疗支援"]={788,132,36},
 ["Медподдержка"]={789,242,36},
 ["定居点防御"]={790,164,36},
 ["Защита поселения"]={791,300,34},
 ["车辆回收"]={792,132,36},
 ["Поиск машин"]={793,219,28},
 ["研究任务"]={794,132,36},
 ["赏金狩猎"]={795,132,36},
 ["Охота за головами"]={796,299,28},
 ["补给运输"]={797,132,36},
 ["Перевозка"]={798,172,36},
 ["领地巡逻"]={799,132,36},
 ["Патруль"]={800,133,36},
 ["奖励就绪"]={801,132,36},
 ["НАГРАДА ГОТОВА"]={802,278,35},
 ["收据锁定"]={803,132,36},
 ["РАСЧЁТ ЗАБЛОК."]={804,264,34},
 ["商人 / 选择专家"]={805,223,38},
 ["ТОРГОВЦЫ / ВЫБОР"]={806,319,35},
 ["交易网络"]={807,132,36},
 ["Торговая сеть"]={808,222,36},
 ["全部商品"]={809,132,36},
 ["Все товары"]={810,182,36},
 ["武器与弹药"]={811,164,36},
 ["Оружие и патроны"]={812,302,36},
 ["护甲与服装"]={813,164,36},
 ["Броня и одежда"]={814,255,36},
 ["医疗用品"]={815,132,36},
 ["Медтовары"]={816,185,36},
 ["黑市"]={817,68,36},
 ["Чёрный рынок"]={818,240,37},
 ["食品与补给"]={819,164,36},
 ["Еда и припасы"]={820,234,36},
 ["装备与回收"]={821,164,36},
 ["拉撒路技术"]={822,164,36},
 ["Технологии LAZARUS"]={823,332,28},
 ["飞升与提取"]={824,164,36},
 ["Вознесение и обмен"]={825,329,30},
 ["新联系人"]={826,132,36},
 ["НОВЫЙ КОНТАКТ"]={827,275,35},
 ["熟悉"]={828,68,35},
 ["ЗНАКОМЫЙ"]={829,192,35},
 ["可信"]={830,68,36},
 ["ДОВЕРЕННЫЙ"]={831,226,42},
 ["盟友"]={832,68,36},
 ["СОЮЗНИК"]={833,169,28},
 ["核心成员"]={834,132,36},
 ["БЛИЖНИЙ КРУГ"]={835,255,35},
 ["发电机燃料罐"]={836,196,36},
 ["Канистра топлива"]={837,289,36},
 ["加密矿机芯片"]={838,196,36},
 ["Шифрованный чип"]={839,311,37},
 ["发电机燃料"]={840,164,36},
 ["ТОПЛИВО ГЕНЕРАТОРА"]={841,364,28},
 ["背包内燃料"]={842,164,36},
 ["ТОПЛИВО В РЮКЗАКЕ"]={843,350,28},
 ["注入1罐"]={844,118,36},
 ["ЗАЛИТЬ 1"]={845,155,28},
 ["加满油箱"]={846,132,36},
 ["ЗАПОЛНИТЬ БАК"]={847,268,28},
 ["请先建造发电站"]={848,228,36},
 ["СНАЧАЛА ПОСТРОЙТЕ СТАНЦИЮ"]={849,522,42},
 ["回车 / A 转移"]={850,186,38},
 ["ENTER / A ПЕРЕНЕСТИ"]={851,341,28},
 ["上键 / 十字键上 加油"]={852,294,38},
 ["ВВЕРХ / КРЕСТОВИНА ЗАПРАВКА"]={853,509,28},
 ["设施"]={854,68,36},
 ["МОДУЛИ"]={855,145,35},
 ["注入"]={856,68,35},
 ["ЗАПРАВКА"]={857,166,28},
 ["空闲"]={858,68,36},
 ["ПРОСТОЙ"]={859,159,35},
 ["已建造"]={860,100,36},
 ["ПОСТРОЕНО"]={861,201,28},
 ["已选择身体部位"]={862,228,36},
 ["ВЫБРАНА ОБЛАСТЬ ТЕЛА"]={863,397,28},
 ["ESC / B 返回商人"]={864,245,38},
 ["ESC / B ТОРГОВЦЫ"]={865,292,35},
 ["左右选择设施 • 上键加油 / 下键设施 • 回车/A 操作 • Y/右键升级或加满"]={866,1036,38},
 ["ВЛЕВО/ВПРАВО МОДУЛИ • ВВЕРХ ТОПЛИВО / ВНИЗ МОДУЛИ • ENTER/A ДЕЙСТВИЕ • Y/ПКМ УЛУЧШИТЬ ИЛИ ЗАПРАВИТЬ"]={867,1883,42},
 ["上下选择部位 • 右键 / 回车 / A 返回治疗"]={868,579,38},
 ["ВВЕРХ/ВНИЗ ОБЛАСТЬ • ВПРАВО / ENTER / A ЛЕЧЕНИЕ"]={869,842,28},
 ["方向键 / 十字键移动 • 顶行向上选择部位 • 回车 / A 治疗"]={870,817,38},
 ["СТРЕЛКИ / КРЕСТОВИНА • ВВЕРХ С ВЕРХНЕГО РЯДА: ОБЛАСТИ • ENTER / A ПРИМЕНИТЬ"]={871,1347,35},
 ["随身相机预设"]={872,196,36},
 ["Профиль нагрудной камеры"]={873,452,37},
 ["左右键或回车/A应用预设，不自动开启。"]={874,580,38},
 ["Влево/вправо или Enter/A применяет профиль без включения."]={875,1000,38},
 ["随身相机"]={876,132,36},
 ["战术第一人称"]={877,196,36},
 ["Тактический вид"]={878,267,36},
 ["沉浸第一人称"]={879,196,36},
 ["Иммерсивный вид"]={880,300,37},
 ["相机前移（厘米）"]={881,260,36},
 ["Вынос камеры (см)"]={882,301,36},
 ["上身前方距离，增大可减少手臂穿模。"]={883,548,37},
 ["Расстояние перед торсом; большее значение освобождает обзор."]={884,1046,38},
 ["相机高度（厘米）"]={885,260,36},
 ["Высота камеры (см)"]={886,314,36},
 ["上脊柱的垂直偏移。"]={887,292,36},
 ["Вертикальный сдвиг относительно верхней части спины."]={888,915,37},
 ["相机肩部偏移（厘米）"]={889,324,36},
 ["Боковой сдвиг (см)"]={890,299,36},
 ["负值向左，零居中，正值向右。"]={891,452,37},
 ["Минус влево, ноль по центру, плюс вправо."]={892,693,36},
 ["自适应防穿模"]={893,196,36},
 ["Адаптивный зазор тела"]={894,376,37},
 ["根据头部和上臂骨骼调整位置。"]={895,452,36},
 ["Корректирует положение по костям головы и рук."]={896,792,36},
 ["原生视角 / 角度限制"]={897,287,38},
 ["Штатный вид / угол"]={898,314,37},
 ["原生视角 / 身体避让"]={899,287,38},
 ["Штатный вид / зазор тела"]={900,412,37},
 ["原生视角 / 障碍检测"]={901,287,38},
 ["Штатный вид / препятствие"]={902,444,37},
 ["FIELDKIT / 天赋树"]={903,261,38},
 ["FIELDKIT / ДЕРЕВО ТАЛАНТОВ"]={904,463,35},
 ["天赋点"]={905,100,35},
 ["Очки талантов"]={906,237,28},
 ["转生"]={907,68,36},
 ["Престиж"]={908,140,36},
 ["已花费"]={909,100,36},
 ["Потрачено"]={910,177,36},
 ["天赋分支"]={911,132,36},
 ["Ветки талантов"]={912,247,28},
 ["暂无可用天赋"]={913,196,36},
 ["Нет доступных талантов"]={914,387,36},
 ["页"]={915,36,34},
 ["Страница"]={916,156,36},
 ["没有符合筛选条件的天赋"]={917,356,36},
 ["Нет талантов по этому фильтру"]={918,498,37},
 ["等级"]={919,68,36},
 ["Ранг"]={920,76,28},
 ["当前等级"]={921,132,36},
 ["Текущий ранг"]={922,221,37},
 ["前置条件"]={923,132,36},
 ["Требования"]={924,192,38},
 ["冷却时间"]={925,132,36},
 ["Перезарядка"]={926,208,36},
 ["未选择天赋"]={927,164,36},
 ["Талант не выбран"]={928,285,38},
 ["Максимальный ранг"]={929,329,37},
 ["下一级"]={930,100,36},
 ["Следующий ранг"]={931,273,37},
 ["Ур."]={932,52,36},
 ["Уровень"]={933,139,36},
 ["剧情保护模式"]={934,196,36},
 ["Защищённый режим сюжета"]={935,462,37},
 ["此剧情期间暂停实时功能。"]={936,388,36},
 ["Во время этой сцены игровые функции приостановлены."]={937,911,37},
 ["恢复游戏后重新打开 FieldKit 执行操作。"]={938,581,36},
 ["Вернитесь в игровой режим и снова откройте FieldKit."]={939,860,37},
 ["FIELDKIT / 商店"]={940,229,38},
 ["FIELDKIT / МАГАЗИН"]={941,318,28},
 ["现金"]={942,68,36},
 ["DEL / X 返回"]={943,179,37},
 ["DEL / X — назад"]={944,248,35},
 ["Построено"]={945,174,36},
 ["燃料："]={946,100,36},
 ["Топливо:"]={947,144,28},
 ["投入："]={948,100,36},
 ["Вход:"]={949,88,35},
 ["每级增加 5 公斤背包容量"]={950,356,36},
 ["+5 кг к вместимости за уровень"]={951,501,36},
 ["每级增加 10% 远征速度"]={952,339,36},
 ["+10% к скорости экспедиции за уровень"]={953,636,36},
 ["升至 2 级后每批生产少消耗 1 单位燃料"]={954,548,36},
 ["Ур. 2 снижает расход топлива на партию на 1"]={955,720,36},
 ["出血"]={956,68,36},
 ["Кровотечение"]={957,230,36},
 ["骨折"]={958,68,36},
 ["Перелом"]={959,145,36},
 ["缺失"]={960,68,36},
 ["Утрачено"]={961,154,36},
 ["血量"]={962,68,34},
 ["Объём крови"]={963,216,38},
 ["创伤"]={964,68,36},
 ["Травма"]={965,118,36},
 ["FIELDKIT / 医疗"]={966,229,38},
 ["FIELDKIT / МЕДИЦИНА"]={967,353,35},
 ["游戏生命值"]={968,164,36},
 ["Здоровье персонажа"]={969,336,36},
 ["FIELDKIT / LAZARUS 植入体"]={970,406,38},
 ["FIELDKIT / ИМПЛАНТЫ LAZARUS"]={971,501,28},
 ["空槽 / 未启用"]={972,191,38},
 ["Пусто / отключено"]={973,295,36},
 ["升级 +"]={974,93,36},
 ["Улучшить +"]={975,187,36},
 ["FIELDKIT / 队伍"]={976,229,38},
 ["FIELDKIT / ОТРЯД"]={977,270,35},
 ["Выжившие"]={978,180,28},
 ["下一位平民"]={979,164,36},
 ["Следующий гражданский"]={980,407,37},
 ["你的队伍"]={981,132,36},
 ["Ваш отряд"]={982,170,36},
 ["招募 NPC"]={983,139,36},
 ["Нанять NPC"]={984,190,28},
 ["随机生成可用角色模型"]={985,324,36},
 ["Создать случайную доступную модель"]={986,612,37},
 ["添加队员"]={987,132,36},
 ["Добавить бойца"]={988,261,37},
 ["附近的平民"]={989,164,36},
 ["Гражданский поблизости"]={990,403,38},
 ["招募"]={991,68,36},
 ["Нанять"]={992,118,28},
 ["尚未招募幸存者"]={993,228,36},
 ["Нет нанятых выживших"]={994,384,28},
 ["附近没有可招募的平民"]={995,324,36},
 ["Поблизости нет подходящих гражданских"]={996,669,38},
 ["队伍功能已在常规设置中关闭"]={997,420,36},
 ["Отряд отключён в общих настройках FieldKit"]={998,710,38},
 ["FIELDKIT / 金融"]={999,229,38},
 ["FIELDKIT / ФИНАНСЫ"]={1000,332,28},
 ["模拟市场 / 第"]={1001,191,38},
 ["Симуляция рынка / День"]={1002,396,36},
 ["14 天 / 模拟历史"]={1003,234,38},
 ["14 дней / Симулированная история"]={1004,563,37},
 ["7 天 / 随机预测"]={1005,216,38},
 ["7 дней / Случайный сценарий"]={1006,477,37},
 ["今天"]={1007,68,36},
 ["Сегодня"]={1008,132,35},
 ["持有"]={1009,68,36},
 ["进度"]={1010,68,36},
 ["Прогресс"]={1011,149,36},
 ["地点"]={1012,68,36},
 ["Место"]={1013,101,28},
 ["声望"]={1014,68,36},
 ["Репутация"]={1015,170,36},
 ["附近领地预测 / 240 米区域"]={1016,379,38},
 ["Ближайшие территории / секторы 240 м"]={1017,642,37},
 ["自由活动时可查看领地地图。"]={1018,420,36},
 ["Карта территорий доступна в свободной игре."]={1019,737,38},
 ["在幸存者附近击杀感染者：相关派系声望 +2；击杀幸存者：其派系声望 -12。"]={1020,1093,38},
 ["Убийство заражённых рядом с выжившими: +2 к фракции. Убийство выжившего: −12 к его фракции."]={1021,1595,38},
 ["在设置 > 疫情中配置领地冲突。感染者无法成为盟友。"]={1022,772,36},
 ["Настройте борьбу за территории в разделе «Вспышка». Заражённые не могут стать союзниками."]={1023,1541,38},
 ["上一个主标签"]={1024,196,36},
 ["Предыдущая вкладка"]={1025,342,36},
 ["下一个主标签"]={1026,196,36},
 ["Следующая вкладка"]={1027,321,36},
 ["角色 / 天赋"]={1028,159,38},
 ["Персонаж / таланты"]={1029,321,36},
 ["角色 / 任务经验"]={1030,223,38},
 ["Персонаж / опыт заданий"]={1031,410,37},
 ["角色 / 取消任务经验"]={1032,287,38},
 ["Персонаж / отмена опыта заданий"]={1033,551,37},
 ["天赋 / 上一分支"]={1034,223,38},
 ["Таланты / предыдущая ветка"]={1035,459,36},
 ["天赋 / 下一分支"]={1036,223,38},
 ["Таланты / следующая ветка"]={1037,436,36},
 ["天赋 / 筛选"]={1038,159,38},
 ["Таланты / фильтр"]={1039,277,37},
 ["天赋 / 重置"]={1040,159,37},
 ["Таланты / сброс"]={1041,252,38},
 ["天赋 / 转生"]={1042,159,38},
 ["Таланты / престиж"]={1043,296,36},
 ["商店 / 排序"]={1044,159,38},
 ["Магазин / сортировка"]={1045,350,36},
 ["商店 / 文字输入"]={1046,223,38},
 ["Магазин / ввод текста"]={1047,349,35},
 ["商店 / 减少自定义弹药数量"]={1048,383,38},
 ["Магазин / уменьшить количество патронов"]={1049,697,36},
 ["建造 / 扫描附近物体"]={1050,287,38},
 ["Стройка / сканировать объект рядом"]={1051,590,38},
 ["建造 / 收藏"]={1052,159,38},
 ["Стройка / избранное"]={1053,334,38},
 ["墙壁 / 围栏攀爬（按住）"]={1054,351,38},
 ["Захват стены / ограды (удерживать)"]={1055,568,36},
 ["扩展医疗"]={1056,132,36},
 ["Расширенная медицина"]={1057,389,36},
 ["血量储备、内伤、伤口感染、义肢以及研究物品掉落。"]={1058,772,36},
 ["Запас крови, внутренние травмы, инфекции ран, протезы и находки для исследований."]={1059,1394,37},
 ["LAZARUS 植入体"]={1060,244,36},
 ["Импланты LAZARUS"]={1061,315,28},
 ["启用已安装的生物机械强化以及植入体购买。"]={1062,644,36},
 ["Включить установленные биомеханические усиления и покупку имплантов."]={1063,1216,38},
 ["使用现有世界与存档系统的可重复现金合约。"]={1064,644,36},
 ["Повторяемые денежные контракты в существующем мире и системе сохранений."]={1065,1303,37},
 ["显示追踪合约的进度及完成横幅。"]={1066,484,36},
 ["Показывать прогресс отслеживаемого контракта и уведомление о завершении."]={1067,1269,36},
 ["在 VISE 支持时标记追踪目标。"]={1068,436,36},
 ["Отмечать отслеживаемую цель, если VISE это поддерживает."]={1069,967,36},
 ["剧情保护模式可保护任务；安全游戏状态下可进行医疗操作。关闭后允许其他实时操作。"]={1070,1252,38},
 ["Защищённый режим сохраняет ход сюжета; лечение доступно в безопасном состоянии. Выкл. разрешает другие игровые действия."]={1071,2099,38},
 ["显示并启用物品栏快捷键。"]={1072,388,36},
 ["Показывать и разрешать открытие инвентаря."]={1073,746,36},
 ["显示并启用角色界面。"]={1074,324,36},
 ["Показывать и разрешать экран персонажа."]={1075,691,36},
 ["招募平民盟友并在自由活动时部署已保存的队员。"]={1076,708,36},
 ["Нанимать гражданских союзников и развёртывать сохранённый отряд в свободной игре."]={1077,1426,38},
 ["购买、训练及部署持久保存的宠物。"]={1078,516,36},
 ["Покупать, тренировать и выпускать животных из сохранённого списка."]={1079,1138,36},
 ["追踪驾驶过的车辆，并启用可用的车辆服务与改装。"]={1080,740,37},
 ["Отслеживать использованные машины и включать поддерживаемые услуги и тюнинг."]={1081,1380,36},
 ["受伤或被通缉时保持物品栏可用；追捕状态仅可覆盖物品栏的任务限制。"]={1082,1028,38},
 ["Разрешать инвентарь при ранении или розыске; погоня может снять ограничение миссии только для инвентаря."]={1083,1811,36},
 ["暂停模组，保留所有已保存物品和点数。"]={1084,580,37},
 ["Приостановить мод, сохранив предметы и очки."]={1085,772,36},
 ["显示 FieldKit 游戏消息。"]={1086,357,36},
 ["Показывать игровые уведомления FieldKit."]={1087,682,37},
 ["可选的持久分部伤害；模拟命中位置，保留游戏原生生命值。"]={1088,868,38},
 ["Опциональные постоянные травмы частей тела; имитация попадания без замены штатной шкалы здоровья."]={1089,1739,38},
 ["未处理的伤口会恶化，并每五秒减少生命值。"]={1090,644,37},
 ["Необработанные раны ухудшаются и снижают здоровье каждые пять секунд."]={1091,1231,38},
 ["严重肢体损伤需要夹板。"]={1092,356,36},
 ["Тяжёлые травмы конечностей требуют шин."]={1093,706,38},
 ["腿部损伤降低奔跑速度；手臂受伤降低近战威力。"]={1094,708,38},
 ["Травмы ног замедляют бег; травмы рук снижают силу ближнего боя."]={1095,1087,38},
 ["小地图旁显示小型实时伤害人体图。"]={1096,516,36},
 ["Компактная схема травм рядом с мини-картой в реальном времени."]={1097,1089,37},
 ["户外辐射会降低生命值，佩戴仍有滤芯寿命的面罩可防护。"]={1098,836,37},
 ["На улице радиация снижает здоровье, если маска не защищена рабочим фильтром."]={1099,1342,38},
 ["辐射模式下使用游戏原生天气。"]={1100,452,36},
 ["Использовать штатную погоду в режиме радиации."]={1101,823,36},
 ["使用受支持的原生飓风或雷暴代替雾天。"]={1102,580,36},
 ["Использовать поддерживаемый ураган или грозу вместо тумана."]={1103,1039,37},
 ["暴露于辐射的非感染平民会失去生命值；辐射死者不会复活。"]={1104,868,38},
 ["Незаражённые NPC теряют здоровье от облучения; погибшие не оживают."]={1105,1193,38},
 ["受辐射影响的附近户外平民。"]={1106,420,36},
 ["Гражданские рядом на открытом воздухе, подверженные радиации."]={1107,1085,36},
 ["强度越高，累积辐射剂量和滤芯消耗越快。"]={1108,612,37},
 ["Рост интенсивности ускоряет облучение и расход фильтра."]={1109,940,38},
 ["Tab / 肩键武器轮快捷键"]={1110,341,38},
 ["Tab / бамперы: меню оружия"]={1111,461,38},
 ["LAZARUS 遗物"]={1112,212,36},
 ["Артефакты LAZARUS"]={1113,320,37},
 ["普通感染者遗物掉率（%）"]={1114,385,36},
 ["Артефакты с обычных заражённых (%)"]={1115,610,38},
 ["快速感染者遗物掉率（%）"]={1116,385,36},
 ["Артефакты с быстрых заражённых (%)"]={1117,601,38},
 ["精英感染者遗物掉率（%）"]={1118,385,36},
 ["Артефакты с элитных заражённых (%)"]={1119,597,37},
 ["首领遗物掉率（%）"]={1120,289,36},
 ["Артефакты с боссов (%)"]={1121,368,38},
 ["裂变狩猎遗物掉率（%）"]={1122,353,36},
 ["Артефакты с охоты Fracture (%)"]={1123,488,37},
 ["收藏卡牌"]={1124,132,36},
 ["Коллекционные карты"]={1125,362,36},
 ["普通感染者卡牌掉率（%）"]={1126,385,36},
 ["Карты с обычных заражённых (%)"]={1127,536,38},
 ["快速感染者卡牌掉率（%）"]={1128,385,36},
 ["Карты с быстрых заражённых (%)"]={1129,527,38},
 ["精英感染者卡牌掉率（%）"]={1130,385,36},
 ["Карты с элитных заражённых (%)"]={1131,523,36},
 ["首领卡牌掉率（%）"]={1132,289,36},
 ["Карты с боссов (%)"]={1133,294,38},
 ["实验性 UFO 外观"]={1134,242,36},
 ["Экспериментальный внешний вид НЛО"]={1135,634,37},
 ["识别电台关闭状态"]={1136,260,36},
 ["Запомнить отключённое радио"]={1137,504,36},
 ["抑制游戏原声配乐"]={1138,260,36},
 ["Подавление штатной фоновой музыки"]={1139,619,37},
 ["由 VISE 控制相机"]={1140,244,36},
 ["Передать камеру VISE"]={1141,348,36},
 ["飞行 / 降落"]={1142,159,38},
 ["Полёт / посадка"]={1143,253,35},
 ["与目标平民交易"]={1144,228,36},
 ["Торговать с выбранным гражданским"]={1145,601,38},
 ["紧急停止"]={1146,132,36},
 ["Аварийная остановка"]={1147,347,37},
 ["上一个分类"]={1148,164,36},
 ["Предыдущая категория"]={1149,376,36},
 ["下一个分类"]={1150,164,36},
 ["Следующая категория"]={1151,354,36},
 ["菜单向上"]={1152,132,36},
 ["Меню вверх"]={1153,198,36},
 ["菜单向下"]={1154,132,36},
 ["Меню вниз"]={1155,182,28},
 ["菜单向左"]={1156,132,36},
 ["Меню влево"]={1157,199,28},
 ["菜单向右"]={1158,132,36},
 ["Меню вправо"]={1159,220,36},
 ["物品栏上一页"]={1160,196,36},
 ["Предыдущая страница инвентаря"]={1161,541,36},
 ["物品栏下一页"]={1162,196,36},
 ["Следующая страница инвентаря"]={1163,520,36},
 ["向前飞行"]={1164,132,36},
 ["Полёт вперёд"]={1165,220,36},
 ["向后飞行"]={1166,132,36},
 ["Полёт назад"]={1167,197,35},
 ["向左飞行"]={1168,132,36},
 ["Полёт влево"]={1169,200,28},
 ["向右飞行"]={1170,132,36},
 ["Полёт вправо"]={1171,221,36},
 ["飞行上升 / 跳跃"]={1172,223,38},
 ["Полёт вверх / прыжок"]={1173,351,36},
 ["飞行下降"]={1174,132,36},
 ["Полёт вниз"]={1175,182,28},
 ["飞行加速"]={1176,132,36},
 ["Ускорение полёта"]={1177,288,36},
 ["建造 / 放置"]={1178,159,38},
 ["Стройка / разместить"]={1179,343,37},
 ["建造 / 下一个物体"]={1180,255,38},
 ["Стройка / следующий объект"]={1181,466,38},
 ["建造 / 复制目标"]={1182,223,38},
 ["Стройка / копировать цель"]={1183,432,37},
 ["建造 / 避难所"]={1184,191,38},
 ["Стройка / убежище"]={1185,308,38},
 ["建造 / 撤销"]={1186,159,38},
 ["Стройка / отменить"]={1187,314,37},
 ["建造 / 重做"]={1188,159,38},
 ["Стройка / повторить"]={1189,329,37},
 ["建造 / 网格"]={1190,159,38},
 ["Стройка / сетка"]={1191,246,37},
 ["建造 / 精细调整"]={1192,223,38},
 ["Стройка / точная настройка"]={1193,444,37},
 ["建造 / 向左旋转"]={1194,223,38},
 ["Стройка / повернуть влево"]={1195,430,37},
 ["建造 / 向右旋转"]={1196,223,38},
 ["Стройка / повернуть вправо"]={1197,451,37},
 ["建造 / 移远"]={1198,159,38},
 ["Стройка / дальше"]={1199,283,37},
 ["建造 / 移近"]={1200,159,38},
 ["Стройка / ближе"]={1201,262,38},
 ["建造 / 升高"]={1202,159,38},
 ["Стройка / поднять"]={1203,293,37},
 ["建造 / 降低"]={1204,159,38},
 ["Стройка / опустить"]={1205,304,37},
 ["建造 / 守卫类型"]={1206,223,38},
 ["Стройка / тип охранника"]={1207,396,37},
 ["建造 / 设置守卫"]={1208,223,38},
 ["Стройка / поставить охранника"]={1209,501,37},
 ["建造 / 移除守卫"]={1210,223,38},
 ["Стройка / убрать охранника"]={1211,448,38},
 ["建造 / 复制上一个"]={1212,255,38},
 ["Стройка / дублировать последний объект"]={1213,664,38},
 ["建造 / 移动上一个"]={1214,255,38},
 ["Стройка / переместить последний объект"]={1215,665,38},
 ["建造 / 切换或退出放置"]={1216,319,38},
 ["Стройка / переключить или выйти из размещения"]={1217,805,37},
 ["模块生产"]={1218,132,36},
 ["Производство модулей"]={1219,370,37},
 ["打开工作站"]={1220,164,36},
 ["Открыть станцию"]={1221,285,36},
 ["生产列表"]={1222,132,36},
 ["Список партий"]={1223,238,37},
 ["打开比特币矿场"]={1224,228,36},
 ["Открыть биткоин-ферму"]={1225,392,38},
 ["基地概览"]={1226,132,36},
 ["Обзор базы"]={1227,189,38},
 ["算力"]={1228,68,36},
 ["Хешрейт"]={1229,143,37},
 ["耗电量"]={1230,100,36},
 ["Потребление"]={1231,214,38},
 ["每轮燃料"]={1232,132,36},
 ["Топливо за цикл"]={1233,262,35},
 ["预计每小时净收入"]={1234,260,36},
 ["Чистый доход в час"]={1235,311,36},
 ["显卡"]={1236,68,36},
 ["Видеокарты"]={1237,196,36},
 ["设施生产"]={1238,132,36},
 ["Производство модуля"]={1239,350,36},
 ["无显卡"]={1240,100,36},
 ["Нет GPU"]={1241,135,28},
 ["燃料不足"]={1242,132,36},
 ["Мало топлива"]={1243,227,28},
 ["显卡机架"]={1244,132,36},
 ["Стойка GPU"]={1245,188,29},
 ["显卡机架 / 模拟挖矿"]={1246,287,38},
 ["Стойка GPU / симуляция майнинга"]={1247,551,37},
 ["情报"]={1248,68,36},
 ["СВОДКА"]={1249,132,35},
 ["生命状态"]={1250,132,36},
 ["Жизненные показатели"]={1251,378,28},
 ["战斗"]={1252,68,36},
 ["Бой"]={1253,64,30},
 ["状态"]={1254,68,35},
 ["Состояние"]={1255,171,28},
 ["最后记录 / 保护模式"]={1256,287,38},
 ["Последние данные / защита"]={1257,446,37},
 ["原生读数 / 计算值 / 条件效果"]={1258,410,38},
 ["Данные игры / расчёт / условия"]={1259,501,37},
 ["生命值 / 上限"]={1260,191,38},
 ["Здоровье / максимум"]={1261,338,37},
 ["耐力 / 上限"]={1262,159,38},
 ["Выносливость / максимум"]={1263,415,37},
 ["专注 / 上限"]={1264,159,38},
 ["Концентрация / максимум"]={1265,417,37},
 ["护甲值（原生）"]={1266,228,36},
 ["Очки брони (игра)"]={1267,291,38},
 ["生命 / 耐力游戏等级"]={1268,287,38},
 ["Ранг здоровья / выносливости"]={1269,485,37},
 ["耐力消耗（原生）"]={1270,260,36},
 ["Расход выносливости (игра)"]={1271,447,37},
 ["专注恢复 / 秒（可用时）"]={1272,351,38},
 ["Восстановление концентрации / с"]={1273,541,37},
 ["装备生命上限加成"]={1274,260,36},
 ["Бонус экипировки к здоровью"]={1275,482,35},
 ["装备耐力等级加成"]={1276,260,36},
 ["Бонус экипировки к выносливости"]={1277,554,35},
 ["背包负重 / 容量"]={1278,223,38},
 ["Вес / вместимость рюкзака"]={1279,430,37},
 ["伤害抗性（请求值）"]={1280,292,36},
 ["Сопротивление урону (запрос)"]={1281,490,37},
 ["护甲减伤（计算值）"]={1282,292,36},
 ["Защита брони (расчёт)"]={1283,363,38},
 ["武器伤害（计算值）"]={1284,292,36},
 ["Урон оружия (расчёт)"]={1285,340,37},
 ["暴击率"]={1286,100,36},
 ["Шанс критического удара"]={1287,411,35},
 ["暴击总伤害"]={1288,164,36},
 ["Общий критический урон"]={1289,410,38},
 ["已确认暴击 / 额外伤害"]={1290,319,38},
 ["Критические попадания / доп. урон"]={1291,567,37},
 ["近战倍率（徒手）"]={1292,260,36},
 ["Множитель ближнего боя (без оружия)"]={1293,616,38},
 ["跑速加成（可用时）"]={1294,292,36},
 ["Бонус скорости бега"]={1295,325,38},
 ["跳跃垂直速度目标"]={1296,260,36},
 ["Целевая скорость прыжка"]={1297,416,35},
 ["飞行升级"]={1298,132,36},
 ["Улучшение полёта"]={1299,292,35},
 ["未确认修改"]={1300,164,36},
 ["Модификатор не подтверждён"]={1301,489,36},
 ["未检测到所穿鞋子的升级"]={1302,356,36},
 ["Улучшение на надетой обуви не найдено"]={1303,646,38},
 ["服装能力已禁用"]={1304,228,36},
 ["Эффекты одежды отключены"]={1305,469,36},
 ["射击散布（最后请求）"]={1306,324,36},
 ["Разброс (последний запрос)"]={1307,450,38},
 ["移动噪音（最后请求）"]={1308,324,36},
 ["Шум движения (последний запрос)"]={1309,557,37},
 ["感染抗性（装备）"]={1310,260,36},
 ["Защита от инфекции (экипировка)"]={1311,551,37},
 ["流血抗性（装备）"]={1312,260,36},
 ["Защита от кровотечения (экипировка)"]={1313,611,37},
 ["骨折抗性（装备）"]={1314,260,36},
 ["Защита от переломов (экипировка)"]={1315,562,37},
 ["生命再生 / 秒（上限比例）"]={1316,383,38},
 ["Регенерация / с (доля макс. HP)"]={1317,495,37},
 ["游泳速度"]={1318,132,36},
 ["Скорость плавания"]={1319,309,35},
 ["攀爬辅助"]={1320,132,36},
 ["Помощь при подъёме"]={1321,344,35},
 ["车辆扭矩加成"]={1322,196,36},
 ["Бонус крутящего момента"]={1323,413,35},
 ["装备经验加成"]={1324,196,36},
 ["Опыт от экипировки"]={1325,327,35},
 ["神器 / 植入体 / 研究经验"]={1326,346,38},
 ["Опыт артефакта / импланта / исследований"]={1327,692,37},
 ["手持武器"]={1328,132,36},
 ["Оружие в руках"]={1329,246,35},
 ["武器工坊等级"]={1330,196,36},
 ["Уровень оружейной мастерской"]={1331,508,37},
 ["武器飞升"]={1332,132,35},
 ["Вознесение оружия"]={1333,315,35},
 ["伤势移动惩罚"]={1334,196,36},
 ["Штраф движения от травм"]={1335,424,36},
 ["伤势近战惩罚"]={1336,196,36},
 ["Штраф ближнего боя от травм"]={1337,483,38},
 ["暂无条目"]={1338,132,36},
 ["Нет записей"]={1339,196,30},
 ["装备或解锁物品以显示"]={1340,324,36},
 ["Экипируйте или откройте предметы"]={1341,577,37},
 ["ВВЕРХ / ВНИЗ: АТРИБУТ"]={1342,372,36},
 ["ВВЕРХ / ВНИЗ: ПРОКРУТКА"]={1343,419,36},
 ["ВЛЕВО / ВПРАВО: ВКЛАДКИ"]={1344,432,37},
 ["ВЛЕВО ВОЗВРАТ / ВПРАВО УЛУЧШЕНИЕ"]={1345,612,36},
 ["Доступность концентрации"]={1346,440,35},
 ["Доступность концентрации неизвестна"]={1347,628,35},
 ["Запрошенный максимум здоровья"]={1348,548,37},
 ["ИЗМЕНИТЬ АТРИБУТЫ"]={1349,353,28},
 ["К АТРИБУТАМ"]={1350,215,28},
 ["К ДЕТАЛЯМ"]={1351,180,35},
 ["Максимум персонажа / отдельно"]={1352,517,37},
 ["Нет показаний концентрации"]={1353,473,37},
 ["Только максимум персонажа"]={1354,456,35},
 ["Шкала недоступна"]={1355,298,35},
 ["上 / 下：滚动详情"]={1356,255,38},
 ["上 / 下：选择属性"]={1357,255,38},
 ["专注可用状态"]={1358,196,36},
 ["专注可用状态未知"]={1359,260,36},
 ["专注读数不可用"]={1360,228,36},
 ["仅角色生命上限"]={1361,228,36},
 ["切换到属性"]={1362,164,36},
 ["切换到详情"]={1363,164,36},
 ["左 / 右：详细标签"]={1364,255,38},
 ["左退回 / 右升级"]={1365,223,38},
 ["数值不可读取"]={1366,196,36},
 ["编辑属性"]={1367,132,36},
 ["角色生命上限（独立）"]={1368,324,36},
 ["请求的生命上限"]={1369,228,36},
}
local fonts={}
local G
local function glyphs() if not G then G=require("@/fieldkit_glyph_renderer") end;return G end
local function complexLang(lang) return lang==2 or lang==6 or lang==7 or lang==8 or lang==9 end
local art181,koArt
local function raster(content,lang)
 if lang==9 then if not koArt then koArt=require("@/fieldkit_ko_art") end;return koArt[content] end
 if lang and lang~=1 then
  if not art181 then art181=require("@/fieldkit_locale180_art") end
  local a=art181[lang] and art181[lang][content];if a then return a end
 end
 if lang==7 or lang==8 then return hant().art[lang-6][content] end
 if lang==2 or lang==6 then return localArt[content] end
end
function S.labelWidth(s,lang,size)
 s=S.translate(tostring(s),lang)
 local art=raster(s,lang)
 if art then return art[2]*size/32 end
 if lang and lang~=1 and s:find("[\128-\255]") then local w=glyphs().width(s,lang,size);if w then return w end end
 local w=0
 for ch in s:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
  w=w+(#ch>1 and ((lang==2 or lang==7 or lang==8 or lang==9) and 1.08 or .86) or ch==" " and .38 or ch:match("[ilI1.,:;!]") and .38 or ch:match("[MW@]") and .98 or .76)
 end
 return w*size
end
function S.fitLabel(s,lang,size,width)
 local full=S.labelWidth(s,lang,size)
 if full<=width or full==0 then return size end
 return size*width/full
end
function S.trim(s,n)
 s=tostring(s)
 local count,i,cut=0,1,1
 while i<=#s do
   count=count+1
   if count==math.max(1,n-2) then cut=i end
   local b=string.byte(s,i)
   local step=b<128 and 1 or b>=194 and b<=223 and 2 or b>=224 and b<=239 and 3 or b>=240 and b<=244 and 4 or 0
   if step==0 or i+step-1>#s then return "?" end
   for j=i+1,i+step-1 do local v=string.byte(s,j);if v<128 or v>=192 then return "?" end end
   if step>=3 then
     local v=string.byte(s,i+1)
     if (b==224 and v<160) or (b==237 and v>=160) or (b==240 and v<144) or (b==244 and v>=144) then return "?" end
   end
   i=i+step
 end
 if count<=n then return s end
 return s:sub(1,cut-1).."..."
end
function S.drawLocalized(ui,lang,x,y,content,size,c,align)
 if not lang or lang==1 or not content:find("[\128-\255]") then return false end
 local art=raster(content,lang)
 if art and ui.draw_image then
   local w,h=art[2]*size/32,art[3]*size/32
   local ok,shown=pcall(ui.draw_image,"fieldkit_assets/fonts/"..(type(art[1])=="string" and art[1] or string.format("label_%04d.png",art[1])),x-w*(align==1 and .5 or align==2 and 1 or 0),y,w,h,c[1],c[2],c[3],c[4])
   if ok and shown==true then return true end
 end
 if ui.draw_rect then
  local ok,shown=pcall(glyphs().draw,ui,lang,x,y,content,size,c,align,art and art[2]*size/32)
  return ok and shown==true
 end
 if not ui.load_font or not ui.draw_text then return false end
 local px=math.clamp(math.floor(size/4)*4,8,48)
 local fontFile=lang==7 and "FieldKitSansTW.otf" or lang==8 and "FieldKitSansHK.otf" or lang==9 and "FieldKitSansKO.otf" or "FieldKitSans.otf"
 local cacheKey=fontFile..":"..px
 local id=fonts[cacheKey]
 if not id then
   local ok,v=pcall(ui.load_font,"fieldkit_assets/fonts/"..fontFile,px)
   if not ok or type(v)~="number" or v<=0 then return false end
   id=v;fonts[cacheKey]=id
 end
 if ui.push_font and ui.pop_font then
   local ok,ready=pcall(ui.push_font,id)
   if not ok or not ready then return false end
   if align~=0 and ui.measure_text then local a,w=pcall(ui.measure_text,content,id);if a and type(w)=="number" then x=x-w*(align==1 and .5 or 1) end end
   local done,shown=pcall(ui.draw_text,x,y,content,c[1],c[2],c[3],c[4],id)
   pcall(ui.pop_font)
   return done and shown~=false
 end
 return false
end
-- Never send unsupported CJK/Cyrillic through the default overlay atlas.
function S.safeFallback(original,translated,lang)
 if not complexLang(lang) or not translated:find("[\128-\255]") then return translated end
 if not original:find("[\128-\255]") then return original end
 local out={}
 local ok=pcall(function()
  for _,cp in utf8.codes(original) do
   out[#out+1]=cp<128 and string.char(cp) or string.format("[U+%04X]",cp)
  end
 end)
 return ok and table.concat(out) or "Unreadable text"
end
-- The same eight-row viewport follows the selection in live, pause,
-- and protected story settings. Page changes and shrinking lists stay valid.
function S.scroll(X,n)
 if n<=0 then X.pauseIndex=1;X.pauseFirst=1;return end
 X.pauseIndex=math.clamp(X.pauseIndex or 1,1,n)
 X.pauseFirst=math.clamp(X.pauseFirst or 1,math.max(1,X.pauseIndex-7),math.min(X.pauseIndex,math.max(1,n-7)))
end
function S.rows(X,cfg,pack)
 if X.pausePage==15 then return S.tabRows end
 if X.pausePage==14 then return X.addons:rows(cfg.language) end
 if X.pausePage>=10 then return ({S.cameraMenu,S.movement,S.pickups,S.languages})[X.pausePage-9] end
 if X.buildOptions==2 then return S.cameraMenu end
 if X.buildOptions then return S.buildRows end
 if X.pausePage==9 then return X.FrUI.rows(cfg,X.fracture,pack) end
 if X.pausePage==8 then return S.groups[6] end
 if X.pausePage==7 then return S.groups[5] end
 if X.pausePage<=4 then return S.groups[X.pausePage] end
 return S.bindingRows(X.pausePage==5 and "keyboard" or "controller")
end
function S.panel(X,cfg,txt,rect,palette,trim)
 local Settings=S
	local rows=X.pauseRows()
	for i,label in ipairs(Settings.pages) do
		local w=1380/#Settings.pages
		local x=110+(i-1)*w
		rect(x,169,w-8,46,i==X.pausePage and palette.selected or palette.panel,4)
		if i==X.pausePage then rect(x,211,w-8,4,palette.accent) end
		txt(x+(w-8)/2,182,label,S.fitLabel(label,cfg.language,13,w-18),i==X.pausePage and palette.accent or palette.muted,true,1)
	end
	rect(110,232,1380,489,palette.panel,5)
 if X.pausePage==14 and X.addons then X.addons:draw(X,cfg.language,txt,rect,palette);return end
	S.scroll(X,#rows)
	local first=X.pauseFirst
	for lineNo=0,7 do
		local i=first+lineNo; local row=rows[i]; if not row then break end
		local y=246+lineNo*57; local selected=i==X.pauseIndex
		rect(126,y,1348,51,selected and palette.selected or palette.card,4)
		if selected then rect(126,y,4,51,palette.accent) end
		txt(144,y+7,row[2],S.fitLabel(row[2],cfg.language,18,780),palette.text,true)
		if X.pausePage<=4 or X.pausePage>=7 then
			txt(144,y+29,row[3],S.fitLabel(row[3],cfg.language,12,780),palette.muted,false)
			local v=cfg[row[1]]
			if row[7] then txt(1450,y+15,trim(row[8],72),S.fitLabel(trim(row[8],72),cfg.language,16,480),palette.accent,true,2)
			elseif Settings.Fracture.actions[row[1]] then txt(1450,y+15,X.fracture.confirm==row[1] and "CONFIRM / A" or "ENTER / A",16,palette.accent,true,2)
			elseif Settings.Fracture.value(cfg,row[1]) then txt(1450,y+15,Settings.Fracture.value(cfg,row[1]),16,palette.accent,true,2)
			elseif row[1]=="language" then
                local name=Settings.badge("language",v) or "English"
                rect(1000,y+8,450,34,palette.dark,4)
                txt(1020,y+15,"<",18,palette.accent,true)
                txt(1225,y+15,name,S.fitLabel(name,cfg.language,19,370),palette.accent,true,1)
                txt(1430,y+15,">",18,palette.accent,true,2)
            elseif row[4] then
                local frac=math.clamp((v-row[4])/(row[5]-row[4]),0,1)
				rect(945,y+21,330,7,palette.dark,3)
				if frac>0 then rect(945,y+21,330*frac,7,palette.accent,3) end
				rect(940+330*frac,y+15,10,18,palette.accent,3)
				txt(1450,y+15,Settings.badge(row[1],v) or row[1]=="musicSlot" and string.format("%02d.mp3",v) or (row[1]=="musicIn" or row[1]=="musicOut" or row[1]=="musicDelay") and string.format("%.1f s",v/10) or (row[1]=="xpRate" or row[1]=="outbreakXP") and string.format("x%.2f",v) or row[1]=="outbreakSpeed" and ({"SLOW","FAST","MIXED"})[v+1] or row[1]=="outbreakWeather" and ({"GAME","FOG","STORM","OVERCAST"})[v+1] or tostring(v),19,palette.accent,true,2)
			else
				local action=row[1]=="musicCal" or row[1]=="musicZone" or row[1]=="musicReset"
				if row[1]=="musicScore" or (not action and type(v)~="boolean") then
					rect(1327,y+8,125,34,palette.dark,4);txt(1389,y+15,"N/A",16,palette.muted,true,1)
				elseif action then
					rect(1327,y+8,125,34,palette.dark,4);txt(1389,y+15,"ENTER / A",16,palette.accent,true,1)
				else Settings.Toggle.draw(rect,txt,1327,y+8,125,34,v,cfg.language,Settings.fitLabel) end
			end
		else
			local clear=row[1]=="clearAllBindings"
			local name=clear and (X.pauseClear==X.pausePage and "CONFIRM CLEAR" or "ENTER / A") or (X.pausePage==5 and cfg.bindKeys[row[1]] or cfg.bindPads[row[1]])
			txt(144,y+29,clear and "Other device remains unchanged" or row[5]=="game" and "Gameplay shortcut" or row[5]=="flight" and "Flight control" or "Inventory / menu navigation",12,palette.muted,false)
			rect(1130,y+8,322,34,palette.dark,4)
			txt(1291,y+15,selected and X.capture and "PRESS NEW BIND..." or name,16,palette.accent,true,1)
		end
	end
end
return S

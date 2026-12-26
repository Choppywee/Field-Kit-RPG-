--!nonstrict
-- FieldKit 1.0.8 | VISE native Luau | Offline single-player only.
-- Uses VISE ABI 1.10; no external injector, static patch, or memory writes.
local Model=require("@/fieldkit_model")
local Catalog=require("@/fieldkit_catalog")
local Backpack=require("@/fieldkit_backpack")
local Powers=require("@/fieldkit_powers")
local Combat=require("@/fieldkit_combat")
local state=Model.new()
local UI=vise.ui
local Settings=require("@/fieldkit_settings")
local cfg=Settings.defaults(vise.storage.get("settings_v1"))
local X={}
X.Screen=require("@/fieldkit_screen")
X.screen=X.Screen.new()
X.weaponArt={}
for _,e in ipairs(Catalog.weapons) do X.weaponArt[e.hash]=string.format("w%08X",e.hash) end
X.AmmoShop=require("@/fieldkit_ammo_shop")
X.Book=require("@/fieldkit_codex")
X.FrUI=require("@/fieldkit_fracture_ui")
X.Equipment=require("@/fieldkit_equipment_talents");X.UpgradeSheet=require("@/fieldkit_upgrade_sheet")
if not vise.storage.get("character_ls_091") then
	if cfg.bindPads.character=="RB+X" then cfg.bindPads.character="LS" end
	pcall(vise.storage.set,"settings_v1",cfg)
	pcall(vise.storage.set,"character_ls_091",true)
end
if not vise.storage.get("inventory_l1triangle_091c") then
	for _,a in ipairs(Settings.actions) do
		if a[1]~="inventory" and a[5]=="game" and cfg.bindPads[a[1]]=="LB+Y" then
			cfg.bindPads[a[1]]="NONE"
		end
	end
	cfg.bindPads.inventory="LB+Y"
	cfg.physicalWheel=false
	pcall(vise.storage.set,"settings_v1",cfg)
	pcall(vise.storage.set,"inventory_l1triangle_091c",true)
end
if not vise.storage.get("unified_tabs_099c") then
	if cfg.bindPads.prev=="LB" then Settings.setBind(cfg,"prev","controller","LT") end
	if cfg.bindPads.next=="RB" then Settings.setBind(cfg,"next","controller","RT") end
	pcall(vise.storage.set,"settings_v1",cfg)
	pcall(vise.storage.set,"unified_tabs_099c",true)
end
X.Progress=require("@/fieldkit_progress")
X.Talent=require("@/fieldkit_talents").new(require("@/fieldkit_talent_catalog"),require("@/fieldkit_talent_config"))
X.Progress.setTalents(X.Talent)
X.talentUI=require("@/fieldkit_talent_ui").new(X.Talent)
X.talentMods={}
function X.talentPrice(d)
	local m=X.talentMods or {}
	local extra=d.kind=="medical" and (m.medicalDiscount or 0) or (d.kind=="drug" or d.kind=="valuable") and (m.wholesaleDiscount or 0) or d.id=="ammo_cache" and (m.ammoDiscount or 0) or 0
	return math.max(1,math.floor(d.price*(1-math.min(.25,(m.buyDiscount or 0)+extra))+0.5))
end
function X.talentSale(d)
	local m=X.talentMods or {}
	return math.max(1,math.floor(d.sell*(1+math.min(.25,(m.saleBonus or 0)+(d.kind=="valuable" and (m.valueSale or 0) or d.kind=="drug" and (m.drugSale or 0) or 0)))+0.5))
end
X.Progress.configure(cfg.levelCap,cfg.xpRate)
X.characterOpen=false
X.characterIndex=1
X.migrated=vise.storage.get("settings_06_migrated")==true
if not X.migrated then cfg.enabled=true end
X.settingDefs={
	{"enabled","Enable FieldKit inventory","Main inventory and all gameplay effects"},
	{"replace","Replace weapon wheel","Suppress the stock wheel; use the inventory shortcut"},
	{"freeRoam","Free roam only","Disable inventory during story missions"},
	{"physicalWheel","Also open with Tab / LB","Additional wheel-input shortcut"},
	{"powers","Enable clothing upgrade effects","Equipped garment stats and flight"},
	{"combat","Enable combat and perk effects","Weapon modifiers, force push and invisibility"}
}
X.pauseOpen=false
X.pauseNative=false
X.pausePending=false
X.pauseIndex=1
X.pausePage=1
X.pauseFirst=1
X.capture=nil
X.pauseDebounce=0
X.pauseBeat=0
X.readyBeat=5
X.pauseInstalled=false
X.settingsDirty=false
X.phoneSample=nil
X.labGrid=nil
X.phoneReason=""
local open=false
local labOpen=false
local labNative=false
local labIndex=1
local labPage=1
local labTile=nil
local labIcon=nil
local labRetry=0
local labRect=nil
local phoneIsOpen=false
local labStatus="Phone tile pending"
local labRows={}
local context=nil
local nativePass=0
local nativeCounts={}
local medicalClock=0
local medicalReady=false
local hpNow,hpMax=nil,nil
local px,py,pz=nil,nil,nil
local status="Waiting for player..."
local note=""
local noteTime=0
local focus="bag"
local cursor=1
local gearCursor=1
local filterIndex=1
local filters={"All","Weapons","Clothing","Armor","Pack","Medical","Nearby","Favorites","Locker"}
local function refreshFilters()
	local old=filters[filterIndex]
	filters=cfg.backpack and {"Nearby","Loadout","All"} or {"Loadout","All"}
	for _,v in ipairs({{"Weapons","weapons"},{"Clothing","clothing"},{"Armor","clothing"},{"Pack","backpack"},{"Medical","medical"},{"Favorites","favorites"},{"Locker","locker"},{"Trade","dealers"}}) do
		if cfg[v[2]] then table.insert(filters,v[1]) end
	end
	filterIndex=table.find(filters,old) or 1
end
refreshFilters()
X.searchText=""
X.searching=false
X.sortMode=1
X.sortLabels={"Native order","Name A-Z","Category"}
X.favorites=vise.storage.get("favorites_06")
if type(X.favorites)~="table" then X.favorites={} end
function X.itemKey(item)
	if not item then return nil end
	return item.type..":"..tostring(item.id or item.hash)
end
function X.isFavorite(item) local k=X.itemKey(item); return k~=nil and X.favorites[k]==true end
local visible={}
local page=1
local gearPage=1
X.BAG_COLS=3
local BAG_SIZE=9
local GEAR_SIZE=16
local player=nil
local currentCharacter=nil
local live=false
local safe=false
local outfitReady=false
local wardrobeSupported=false
local weaponsReady=false
local dirty=true
local scanIndex=1
local scanClock=0
local scanPending={}
local scanFirst=true
local wardrobeIndex=0
local wardrobeCount=0
local wardrobeClock=0
local wardrobePending={}
local clothesFirst=true
local clothingCache={}
local removedClothes={}
local outfitClock=0
local outfitJob=nil
local wheelWas=false
local pendingSettings={}
local sectionId=nil
local settingRows={}
local settingsRetry=0
local nativeErrors={}
local trainerSeen=false
local hasMissionProbe=vise.story and type(vise.story.is_mission_active)=="function"
local unarmed=vise.joaat("WEAPON_UNARMED")
local nativeSupplies={
	{label="Zombix",kind="medical",name="consumable_pocket_pills_001"},
	{label="Adrenaline",kind="medical",name="consumable_pocket_bullshark_001"},
	{label="Vitality Manifestick",kind="medical",name="consumable_pocket_manifestick_001"},
	{label="Pure Manifestick",kind="medical",name="consumable_pocket_manifestick_002"},
	{label="Raine Water",kind="drink",name="consumable_drink_water_bottle_001"},
	{label="Protein Shake",kind="drink",name="consumable_drink_bottle_protein_shake_001"},
	{label="Fuel Tank Protein Bar",kind="food",name="consumable_food_energy_bar_001"},
	{label="Throb Protein Bar",kind="food",name="consumable_food_energy_bar_002"},
	{label="Candybox",kind="food",name="consumable_food_candy_bar_001"},
	{label="Meteorite Bar",kind="food",name="consumable_food_candy_bar_002"},
}
for _,d in ipairs(nativeSupplies) do d.hash=vise.joaat(d.name);d.art="n_"..d.name end
local groupNames={GROUP_PISTOL="side",GROUP_REVOLVER="side",GROUP_SMG="long",GROUP_SHOTGUN="long",
 GROUP_RIFLE="long",GROUP_SNIPER="long",GROUP_HEAVY="long",GROUP_LAUNCHER="long",GROUP_THROWN="throw",GROUP_MELEE="melee"}
local groupKinds={}
for n,k in pairs(groupNames) do groupKinds[vise.joaat(n)]=k end
local weaponList={}
local weaponMap={}
local function putWeaponEntry(entry)
	if type(entry)~="table" then return end
	if type(entry.hash)=="number" and entry.hash>=-2147483648 and entry.hash<0 and entry.hash==math.floor(entry.hash) then entry.hash=entry.hash%4294967296 end
	if not Backpack.validHash(entry.hash) then return end
	if type(entry.kind)~="string" then entry.kind="utility" end
	if type(entry.label)~="string" or entry.label=="" then entry.label=(Model.weaponLabels[entry.category] or Model.labels[entry.kind] or "Weapon").." "..string.format("%08X",entry.hash) end
	if entry.hash and entry.hash~=0 and entry.hash~=unarmed and not weaponMap[entry.hash] then
		weaponMap[entry.hash]=entry
		table.insert(weaponList,entry)
	end
end
for _,e in ipairs(Catalog.weapons) do putWeaponEntry(e) end
local function log(s)
	vise.log("FieldKit: "..string.sub(tostring(s),1,230))
end
local function notify(s)
	note=s
	noteTime=4
	log(s)
end
local power=Powers.new(vise,notify)
local combat=Combat.new(vise,notify)
local function labClose()
	if labNative and labTile and vise.gameui and vise.gameui.phone and vise.gameui.phone.overlay_set then
		pcall(vise.gameui.phone.overlay_set,labTile,false)
	end
	labOpen=false; labNative=false; labRect=nil; X.labGrid=nil; X.labWeapon=nil; X.labPicker=nil; X.labClothingTargets=nil; X.labClothingPicker=nil; labRows={}
end
local function unregisterLab()
	labClose()
	if labTile and vise.gameui and vise.gameui.phone and vise.gameui.phone.app_remove then
		local ok,r,why=pcall(vise.gameui.phone.app_remove,labTile)
		if ok and (r==true or why=="not_found") then labTile=nil end
	end
end
local function call(name,sig,...)
	if not vise.native.available() then return false,nil end
	local ok,result,b,c=pcall(vise.native.call,name,sig,...)
	if not ok then
		if not nativeErrors[name] then
			nativeErrors[name]=true
			log(name..": "..tostring(result))
		end
		return false,nil
	end
	return true,result,b,c
end
X.gear=require("@/fieldkit_gear").new(vise,call,notify,Catalog,Model)
X.mid=require("@/fieldkit_midnight")
X.loading=require("@/fieldkit_loading").new(call,UI,log,vise.time and vise.time.clock)
X.scanClock=0;X.scanNext={}
X.poolFallback=require("@/fieldkit_pool_fallback").new(vise,call)
X.scanHost=setmetatable({events=setmetatable({emit=function(name,payload)
	local interval=name=="fieldkit.progress.scan" and .30 or name=="fieldkit.response.scan" and .48 or nil
	if interval then
		if X.scanClock<(X.scanNext[name] or 0) then return true end
		X.scanNext[name]=X.scanClock+interval
        local kind=name=="fieldkit.progress.scan" and 0 or 1
        local handler=kind==0 and X.receivePeds or X.receiveVehicles
        if handler then
            local ok,result=pcall(X.poolFallback.scan,X.poolFallback,kind,X.scanClock,player)
            if ok and result then handler(result,true) end
        end
	end
	if vise.events and vise.events.emit then return vise.events.emit(name,payload) end
end},{__index=function(_,k)return vise.events and vise.events[k] end})},{__index=function(_,k)return vise[k] end})
X.music=require("@/fieldkit_music").new(X.scanHost,call)
X.progress=X.Progress.runtime(X.scanHost,call,notify)
X.profileLock=require("@/fieldkit_outbreak_profile").new(call,log)
X.featureFailures={}
function X.runFeature(name,manager,method,...)
	local retry=X.featureFailures[name]
	if retry and X.scanClock<retry then return false end
	local ok,err=pcall(method,manager,...)
	if not ok then
		X.featureFailures[name]=X.scanClock+5
		if manager.suspend then pcall(manager.suspend,manager) elseif manager.reset then pcall(manager.reset,manager,"isolated component error") end
		log(name.." temporarily paused after error: "..tostring(err))
		return false
	end
	X.featureFailures[name]=nil;return true
end
function X.talentModules()
	return {inventory=cfg.enabled and cfg.backpack, combat=cfg.enabled and cfg.xp and cfg.combat and cfg.rpgEffects,
		stats=cfg.enabled and cfg.xp and cfg.rpgEffects, outbreak=cfg.enabled and cfg.outbreak, progress=cfg.enabled and cfg.xp}
end
function X.refreshTalents()
	local p=X.progress.ready and X.progress.data or nil
	local ledger=p and p.talents or nil
	local modules=X.talentModules()
	local sig=tostring(modules.inventory)..tostring(modules.combat)..tostring(modules.stats)..tostring(modules.outbreak)..tostring(modules.progress)
	if ledger~=X.talentCache or sig~=X.talentSig then
		X.talentCache=ledger;X.talentSig=sig
		X.talentMods=X.Talent:modifiers(ledger,modules)
		Backpack.setTalentModifiers(X.talentMods)
	end
	X.outbreak.talentMods=X.talentMods
end
function X.talentHealthTick(dt,allowed)
	local m=X.talentMods
	if not allowed or not X.progress.ready or not next(m) then
		X.talentRatio=nil;X.talentLastHP=nil;X.talentStandUntil=nil;X.talentHealthClock=0;X.talentRegenCarry=0;return
	end
	X.talentHealthClock=(X.talentHealthClock or 0)+dt
	if X.talentHealthClock<0.5 then return end
	local elapsed=X.talentHealthClock;X.talentHealthClock=0
	X.talentSession=(X.talentSession or 0)+elapsed
	local ok,hp=call("ENTITY::GET_ENTITY_HEALTH","h->i32",player)
	local yes,max=call("ENTITY::GET_ENTITY_MAX_HEALTH","h,b->i32",player,false)
	if not ok or not yes or type(hp)~="number" or type(max)~="number" or hp<=0 or max<=0 then X.talentRatio=nil;return end
	if not X.talentLastHP or hp<X.talentLastHP then X.talentDamageAt=X.talentSession end
	X.talentLastHP=hp;X.talentRatio=hp/max
	if (m.lastStand or 0)>0 and X.talentRatio<=.2 and os and os.time then
		local timeOK,now=pcall(os.time);local s=X.progress.data.talents
		if timeOK and type(now)=="number" and s and now>=s.cooldown then
			local t=X.Talent:copy(s);t.cooldown=now+90
			if X.progress:saveTalent(t,false) then X.talentStandUntil=X.talentSession+8;notify("Last Stand activated • 8 seconds") end
		end
	end
	if (m.regen or 0)>0 and X.talentRatio<.9 and X.talentSession-(X.talentDamageAt or X.talentSession)>12 and X.talentSession>=(X.talentRegenAt or 0) then
		X.talentRegenAt=X.talentSession+5
		X.talentRegenCarry=(X.talentRegenCarry or 0)+max*m.regen
		local whole=math.floor(X.talentRegenCarry);X.talentRegenCarry=X.talentRegenCarry-whole
		local target=math.min(math.floor(max*.9),hp+whole)
		if target>hp then call("ENTITY::SET_ENTITY_HEALTH","h,i32,u64,u64,b,b->",player,target,"0x0000000000000000","0x0000000000000000",false,false) end
	end
end
function X.talentDamage(entry)
	local m=X.talentMods;local r=X.talentRatio
	if not entry then return 0 end
	return math.min(.35,(m.firearmDamage or 0)+(entry.kind=="side" and (m.sideDamage or 0) or entry.kind=="long" and (m.longDamage or 0) or 0)+(r and r>=.9 and (m.fullDamage or 0) or 0)+(r and r<.3 and (m.criticalDamage or 0) or 0))
end
function X.talentNativeMods()
	local m=table.clone(X.talentMods);local e=X.liveWeapon
	m.accuracy=math.min(.35,(e and (e.kind=="side" and (m.sideAccuracy or 0) or e.kind=="long" and (m.longAccuracy or 0) or 0) or 0)+(X.talentRatio and X.talentRatio<.4 and (m.injuryAccuracy or 0) or 0))
	return m
end
X.builder=require("@/fieldkit_build").new(vise,call,notify)
X.frontier=require("@/fieldkit_frontier")
X.outbreak=require("@/fieldkit_outbreak").new(X.scanHost,call,log,require("@/fieldkit_response"),require("@/fieldkit_horde"),require("@/fieldkit_horde_models"),require("@/fieldkit_corpses"))
X.PartyStore=require("@/fieldkit_party_store")
X.RecruitCatalog=require("@/fieldkit_recruit_catalog")
X.SpawnPoint=require("@/fieldkit_spawn_point")
function X.prioritizeCompanion()
	if X.outbreak.hordeSpawn and X.outbreak.hordeSpawn.cancelSpawn then X.outbreak.hordeSpawn:cancelSpawn() end
	if X.outbreak.response.cancelSpawn then X.outbreak.response:cancelSpawn() end
	if X.aviation and X.aviation.cancelSpawn then X.aviation:cancelSpawn() end
end
X.party=require("@/fieldkit_party").new(X.scanHost,call,notify,log,X.PartyStore,{
	eligible=function(h) return X.outbreak:canRecruit(h) end,
	deployEligible=function(h) return X.outbreak:canDeployAlly(h) end,
	detach=function(h) return X.outbreak:detachAlly(h) end,
	paymentLabel=function() return X.paymentLabel() end,
	debit=function(n) return X.debit(n) end,
	refund=function(r) return X.refund(r) end,
	threat=function(h,p) return X.outbreak:partyThreat(h,p) end,
	prioritize=X.prioritizeCompanion,
},X.RecruitCatalog,X.SpawnPoint)
X.outbreak.party=X.party
X.guards=require("@/fieldkit_guards").new(vise,call,notify,X.RecruitCatalog,X.PartyStore,X.outbreak)
X.builder.guards=X.guards
X.outbreak.guardHandles=X.guards.owned
X.PetCatalog=require("@/fieldkit_pet_catalog")
X.pets=require("@/fieldkit_pets").new(X.scanHost,call,notify,log,X.PartyStore,X.PetCatalog,{
	paymentLabel=function() return X.paymentLabel() end,debit=function(n)return X.debit(n) end,refund=function(r)return X.refund(r) end,prioritize=X.prioritizeCompanion
},X.SpawnPoint)
X.pets:setInvincible(cfg.petInvincible)
X.CompanionUI=require("@/fieldkit_companion_ui")
X.Garage=require("@/fieldkit_garage")
X.garage=X.Garage.new(vise,call,notify,log,X.PartyStore)
X.outbreak.pets=X.pets
X.aviation=require("@/fieldkit_aviation").new(X.scanHost,call,log,X.PartyStore,X.SpawnPoint,X.RecruitCatalog)
X.outbreak.aviation=X.aviation
X.progress.enabled=cfg.xp
if vise.events and vise.events.on then
	vise.events.on("vise:ped_spawn",function(payload) if X.outbreak.hordeSpawn then X.outbreak.hordeSpawn:observeSpawn(payload) end; X.pets:observeSpawn(payload) end)
	X.receivePeds=function(payload,fallback)
		X.progress:receive(payload)
		local function decode(h)
			if type(h)~="string" or #h~=32 or not h:match("^%x+$") then return nil end
			return (h:gsub("..",function(b) return string.char(tonumber(b,16)) end))
		end
		if type(payload)=="table" and decode(payload.player)==player and type(payload.peds)=="table" and #payload.peds<=64 then
            if not fallback then X.poolFallback:note(0,X.scanClock) end
			X.tradePeds={}; X.tradeAge=0
			for _,str in ipairs(payload.peds) do local h=decode(str); if h then table.insert(X.tradePeds,h) end end
			X.outbreak:receive(player,X.tradePeds); X.outbreak.response:receivePeds(player,X.tradePeds); X.party:receive(player,X.tradePeds); X.pets:receive(player,X.tradePeds); X.aviation:receivePeds(player,X.tradePeds)
		end
	end
    vise.events.on("fieldkit.progress.peds",X.receivePeds)
    X.receiveVehicles=function(payload,fallback)
		if type(payload)~="table" or type(payload.player)~="string" or #payload.player~=32 or not payload.player:match("^%x+$") or type(payload.vehicles)~="table" or #payload.vehicles>64 then return end
		local function decode(h)
			if type(h)~="string" or #h~=32 or not h:match("^%x+$") then return nil end
			return (h:gsub("..",function(b) return string.char(tonumber(b,16)) end))
		end
		if decode(payload.player)~=player then return end
        if not fallback then X.poolFallback:note(1,X.scanClock) end
		local list={}
		for _,str in ipairs(payload.vehicles) do local h=decode(str); if h then table.insert(list,h) end end
		X.music:receive(player,list);X.outbreak.response:receiveVehicles(player,list); X.party:receiveVehicles(player,list); X.pets:receiveVehicles(player,list); X.aviation:receiveVehicles(player,list)
		if X.outbreak.hordeSpawn then X.outbreak.hordeSpawn:receiveVehicles(player,list) end
	end
    vise.events.on("fieldkit.response.vehicles",X.receiveVehicles)
	vise.events.on("fieldkit.quest.completed",function(payload) X.progress:externalQuest(payload) end)
	vise.events.on("fieldkit.locker.result",function(payload)
		local j=X.equipJob
		if j and type(payload)=="table" and type(payload.data)=="string" and payload.data==j.storageToken then
			j.storageResult=payload.accepted==true
			j.storageReason=type(payload.reason)=="string" and payload.reason or "unknown"
			log("Equip: native trunk response "..j.storageReason.." accepted="..tostring(j.storageResult))
		end
	end)
end
local function validHandle(h)
	return type(h)=="string" and vise.native.handle_valid(h)
end
local function validCollection(c)
	return type(c)=="number" and c%65536~=65535
end
local function release(c)
	if validCollection(c) then call("MISC::_RELEASE_OUTFIT_COLLECTION","i32->",c) end
end
local function copyOutfit(p)
	local ok,c=call("MISC::_REQUEST_OUTFIT_COLLECTION","->i32")
	if not ok or not validCollection(c) then return nil end
	local copied,r=call("MISC::_COPY_PED_OUTFIT_TO_COLLECTION","h,i32->b",p,c)
	if not copied or r~=true then release(c); return nil end
	return c
end
local function parsePair(pair)
	if type(pair)~="string" or not string.match(pair,"^0[xX]%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x%x$") then return nil end
	local h=tonumber(string.sub(pair,11,18),16)
	local v=tonumber(string.sub(pair,3,10),16)
	if not h or h==0 then return nil end
	return h,v
end
local function clothingLabel(kind,hash)
	return (Model.labels[kind] or "Clothing").." "..string.format("%04X",hash%65536)
end
local function readWorn(p)
	local c=copyOutfit(p)
	if not c then return nil end
	local items={}
	local ended=false
	local okAll=true
	for i=0,127 do
		local ok,pair=call("VISE::_GET_OUTFIT_COLLECTION_ITEM","i32,i32->u64",c,i)
		if not ok then okAll=false; break end
		local kit,var=parsePair(pair)
		if not kit then ended=true; break end
		local kind=Catalog.clothing[kit]
		if not kind then
			for _,cl in pairs(state.clothes) do if cl.kit==kit then kind=cl.kind; break end end
		end
		if kind and kind~="other" then
			table.insert(items,{type="clothing",hash=kit,kit=kit,pair=pair,variant=var,kind=kind,label=clothingLabel(kind,kit)})
		end
	end
	release(c)
	if not okAll or not ended then return nil end
	return items
end
local function refreshWorn()
	if not player or outfitJob then return end
	local w=readWorn(player)
	outfitReady=w~=nil
	if w then state.worn=w; dirty=true end
end
local function resolveClothing(hash)
	if clothingCache[hash] then return clothingCache[hash] end
	local kind=Catalog.clothing[hash]
	local kit=hash
	local rec=buffer.create(128)
	local ok,filled=call("ITEMDATABASE::ITEMDATABASE_FILLOUT_ITEM_INFO","u32,buf->b",hash,rec)
	if ok and filled==true then
		local k=buffer.readu32(rec,0x18)
		if k~=0 then kit=k; kind=kind or Catalog.clothing[k] end
	end
	if not kind or kind=="other" then return nil end
	local item={type="clothing",hash=hash,kit=kit,kind=kind,label=clothingLabel(kind,hash),
		pair=string.format("0x%08X%08X",0x44E21C90,kit)}
	clothingCache[hash]=item
	return item
end
local function saveSettings()
	local ok,result=pcall(vise.storage.set,"settings_v1",cfg)
	if not ok or result~=true then log("Settings not saved; check VISE storage") end
end
function X.syncMenuFlags()
	open,X.characterOpen,X.pauseOpen,X.pauseNative=X.screen:flags()
end
local function close()
	X.gear.edit=nil
	local native=X.screen:close()
	X.syncMenuFlags()
	context=nil;X.searching=false;X.menuHP=nil;X.ammoSession=nil;X.autoAmmoDone=nil;X.autoAmmoOK=nil;X.autoAmmoPriority=nil;X.autoAmmoClock=0;X.upgradeWeapon=nil;X.upgradePicker=nil;X.upgradeClothingTargets=nil;X.upgradeClothingPicker=nil
	X.talentUI:close();X.capture=nil;X.pendingMenuTab=nil;X.partyDismiss=nil
	X.inventoryEntered=nil;X.partyEntered=nil;X.settingsEntered=nil;X.petEntered=nil;X.garageEntered=nil;X.petConfirm=nil
	X.pauseRendered=false
	if native and X.event then X.event("fieldkit.pause.close") end
end
local function abortOutfit(reason)
	if outfitJob then release(outfitJob.coll); outfitJob=nil; notify(reason) end
end
local function setSetting(k,v,fromStock)
	if type(v)~="boolean" or type(cfg[k])~="boolean" or cfg[k]==v then return end
	cfg[k]=v
	if (k=="party" or k=="enabled") and not v then X.party:suspend() end
	if k=="enabled" and not v then X.aviation:reset() end
	if k=="worldSecurity" and not v and not cfg.outbreak then X.outbreak.response:reset() end
	if k=="airCrashes" and not v then X.aviation.pending={};X.aviation.rolled={} end
	if (k=="pets" or k=="enabled") and not v then X.pets:suspend() end
	if k=="petInvincible" then X.pets:setInvincible(v) end
	if (k=="garage" or k=="enabled") and not v then X.garage:reset();X.progress.effects:reset() end
	if (k=="outbreak" or k=="enabled" or k=="frEnabled") and not v and X.fracture and X.fracture.mission then X.fracture:finishFailure(cfg,"Hunts disabled",false) end
	if (k=="outbreak" or k=="enabled") and not v then X.outbreak:reset("disabled") end
	if (k=="outbreak" or k=="enabled" or k=="outbreakMorality") and not v then X.profileLock:reset() end
	if k=="outbreakCorpses" and not v then X.outbreak:releaseCorpses() end
	if k=="outbreakTrafficLaws" and v then X.outbreak:restoreTraffic() end
	if k=="outbreakAudio" and not v then X.outbreak:stopAudio() end
	if not cfg.enabled then if not X.pauseOpen then close() end; power:reset(); combat:reset(true); X.progress.effects:reset(); abortOutfit("Inventory disabled"); if labOpen then labPage=3; labIndex=1 end end
	if k=="powers" and not v then power:reset() end
	if k=="flight" and not v then power:stopFlight() end
	if (k=="carry" or k=="enabled") and not v and X.carryId then call("INVENTORY::_RESET_LONGARM_CARRY_LIMIT","i32->b",X.carryId); X.carryId=nil end
	if k=="showInventory" and not v and open then close() end
	if k=="showCharacter" and not v and X.characterOpen then close() end
	if k=="showLab" and not v or k=="phoneTile" and not v then unregisterLab() end
	if k=="xp" then X.progress.enabled=v; X.progress.hud=X.Progress.newHud(X.progress.data and X.progress.data.xp or nil) end
	if k=="rpgEffects" and not v then X.progress.effects:reset(); power:reset() end
	if k=="ghost" and not v then combat:reset(true) end
	refreshFilters(); dirty=true
	if k=="combat" then if not v then combat:reset(true) else combat.suspended=false end end
	if k=="enabled" and v then weaponsReady=false; scanIndex=1; scanPending={}; scanFirst=true end
	saveSettings()
	if not fromStock then X.settingsDirty=true end
end
if not X.migrated then saveSettings(); pcall(vise.storage.set,"settings_06_migrated",true) end
function X.removeSettings()
	local a=vise.gameui and vise.gameui.settings
	if a and sectionId then
		for _,id in ipairs(settingRows) do pcall(a.row_remove,id) end
		pcall(a.section_remove,sectionId)
	end
	sectionId=nil; settingRows={}
end
local function registerSettings()
	if sectionId or not vise.gameui or not vise.gameui.settings then return end
	local s=vise.gameui.settings
	local ok,id=pcall(s.section_add,"FieldKit")
	if not ok or type(id)~="number" or id<=0 then return end
	local ids={}
	local labels=X.settingDefs
	for _,row in ipairs(labels) do
		local k=row[1]
		local success,r=pcall(s.row_add,id,row[2],"bool",cfg[k],function(v) pendingSettings[k]=v end)
		if success and type(r)=="number" and r>0 then table.insert(ids,r)
		else
			for _,old in ipairs(ids) do pcall(s.row_remove,old) end
			pcall(s.section_remove,id)
			return
		end
	end
	sectionId=id
	settingRows=ids
	log("Settings > Display > FieldKit Inventory registered")
end
local function refreshCatalog()
	if vise.weapon and vise.weapon.is_available and vise.weapon.catalog then
		local ok,c=pcall(vise.weapon.catalog)
		if ok and type(c)=="table" and c.available and type(c.weapons)=="table" then
			for _,e in ipairs(c.weapons) do
				if type(e.hash)=="number" then
					local old=weaponMap[e.hash]
					if old then old.defaultAmmo=e.default_ammo
					else putWeaponEntry({hash=e.hash,kind=groupNames[e.group] or groupKinds[e.group_hash] or "utility",category=e.group or "utility",defaultAmmo=e.default_ammo}) end
				end
			end
		end
	end
end
local pack=nil
local packMode=nil
local packKey=nil
local packGen=nil
local packReady=false
local packStatus="Waiting for backpack"
local packClock=0
local transferWait=0
local transferStable=0
local transferObserved=nil
local WALLET=0x96F2DE61
local BANK=0x545AA73A
local ACQUIRE_REASON=0xE5191663
local function clearPackBinding()
	pack=nil; packReady=false; packMode=nil; packKey=nil; packGen=nil
	packStatus="Waiting for character backpack"
	transferWait=0; transferStable=0; transferObserved=nil; X.ammoSession=nil; X.autoAmmoDone=nil;X.autoAmmoOK=nil;X.autoAmmoPriority=nil;X.autoAmmoClock=0;packClock=0; dirty=true
end
local function commitPack(next)
	if not packMode or not packKey or not next then return false end
	local payload=Backpack.encode(next)
	local bank,reason=Backpack.publish(payload,X.packBank,function(suffix,data)
		local ok,result
		if packMode=="story" then
			ok,result=pcall(vise.gameui.save_set,packKey..suffix,packGen,data)
		else
			ok,result=pcall(vise.storage.set,packKey..suffix,data)
		end
		return ok and result==true
	end)
	if not bank then
		packStatus="Backpack save failed "..tostring(reason).." bytes="..#payload
		if X.packFailure~=packStatus then log(packStatus);X.packFailure=packStatus end
		return false
	end
	if bank~="" and not X.packPaged then log("Backpack expanded bytes="..#payload);X.packPaged=true end
	X.packBank=bank
	pack=next
	X.lastLootMarkers=nil;X.lootMarkers={};X.lootMarkerTime=1
	packReady=true
	dirty=true
	packStatus=packMode=="story" and "Story-save backpack" or "Local VISE backpack"
	return true
end
local function loadPackBlob(payload)
	local data,bank=Backpack.restore(payload,function(suffix)
		if packMode=="story" then
			local ok,g,chunk,reason=pcall(vise.gameui.save_get,packKey..suffix)
			if ok and g==packGen and reason~="not_read" then return chunk end
		else
			local ok,chunk=pcall(vise.storage.get,packKey..suffix)
			if ok then return chunk end
		end
		return nil
	end)
	if not bank then
		packReady=false;packStatus="Backpack page unavailable or corrupt"
		if X.packFailure~=packStatus then log(packStatus);X.packFailure=packStatus end
		return
	end
	X.packBank=bank
	local p,err=Backpack.decode(data)
	if not p then
		packReady=false; packStatus="Invalid backpack data: "..tostring(err)
		log(packStatus); return
	end
	pack=p
	if payload==nil and not commitPack(p) then packReady=false; return end
	packReady=true; dirty=true
	packStatus=packMode=="story" and "Story-save backpack" or "Local VISE backpack"
	transferWait=0; transferStable=0; transferObserved=nil;X.ammoSession=nil
end
local function readBackend()
	if not Backpack.validHash(currentCharacter) then
		packReady=false; packStatus="Player identity unavailable"; return
	end
	local key=string.format("fieldkit.pack.%08X",currentCharacter)
	if key~=packKey then clearPackBinding(); packKey=key end
	if packMode~="local" and vise.gameui and vise.gameui.save_get and vise.gameui.save_set then
		local ok,gen,payload,reason=pcall(vise.gameui.save_get,key)
		if ok and type(gen)=="number" then
			packMode="story"
			if reason=="not_read" then
				packReady=false; packStatus="Story backpack could not be read"; return
			end
			if gen~=packGen or not pack or not packReady then
				if packGen~=nil and gen~=packGen then
					close(); labClose(); power:reset(); combat:reset(true); weaponsReady=false; scanIndex=1; scanPending={}; scanFirst=true
					X.lastGun=nil; X.labWeapon=nil
					log("Story-save generation changed")
				end
				packGen=gen
				loadPackBlob(payload)
			end
			return
		end
		if packMode=="story" then
			packReady=false; packStatus="Waiting for story-save bridge"; return
		end
		if not ok or (payload~="unavailable" and payload~="game ui bridge unavailable" and payload~="not_supported") then
			packReady=false; packStatus="Waiting for story-save bridge"; return
		end
	elseif packMode=="story" then
		packReady=false; packStatus="Story-save bridge lost"; return
	end
	if packMode==nil then packMode="local" end
	if packMode=="local" and (not pack or not packReady) then
		local ok,payload=pcall(vise.storage.get,key)
		if not ok then packReady=false; packStatus="Local backpack read failed"; return end
		loadPackBlob(payload)
	end
end
local function ammoCount(hash)
	local ok,n=call("WEAPON::GET_PED_AMMO_BY_TYPE","h,u32->i32",player,hash)
	if ok and type(n)=="number" and n>=0 and n<=1000000 and n==math.floor(n) then return n end
	return nil
end
function X.ammoTypeForWeapon(w,live)
	if not w or (w.kind~="long" and w.kind~="side" and w.kind~="throw") then return nil end
	if live and not phoneIsOpen and not labOpen and (X.rawCurrent==w.hash or (X.workshopLiveItem and X.workshopLiveItem.hash==w.hash and X.workshopLiveWeapon and X.workshopLiveWeapon.hash==X.rawCurrent)) then
		local guid=buffer.create(16)
		local ok,found=call("WEAPON::_GET_CURRENT_PED_WEAPON_GUID","h,buf->b",player,guid)
		if ok and found==true then
			local a,t=call("WEAPON::_GET_CURRENT_AMMO_TYPE_FROM_GUID","h,buf->u32",player,guid)
			if a and Backpack.validHash(t) then return t end
		end
	end
	local a,t=call("WEAPON::GET_PED_AMMO_TYPE_FROM_WEAPON","h,u32->u32",player,w.hash)
	if a and Backpack.validHash(t) then return t end
	a,t=call("WEAPON::_GET_DEFAULT_AMMO_TYPE_FOR_WEAPON","u32->u32",w.hash)
	if a and Backpack.validHash(t) then return t end
    -- VISE 1.0 verified read-only metadata; never fabricate a pool or capacity.
    local known,resolved=pcall(vise.native.resolve,"VISE::_WEAPON_INFO_GET_U32")
    if known and resolved then
        local ok,found,value=call("VISE::_WEAPON_INFO_GET_U32","u32,u32->b,u32",w.hash,0xE66BD2F8)
        if ok and found==true and Backpack.validHash(value) then return value end
    end
end
function X.refreshAmmoRows(hash,n)
	if n==nil then return end
	for _,rows in ipairs({state.weapons,scanPending}) do
		for _,w in pairs(rows) do if w.ammoType==hash then w.ammo=n end end
	end
	dirty=true
end
local function readyForPackAction()
	if not safe or not packReady or not pack then notify("Backpack storage unavailable"); return false end
	if pack.pending then notify("Wait for ammunition transfer to settle"); return false end
	if outfitJob then notify("Wait for the current equipment change"); return false end
	if packMode=="story" then
		local ok,g,_,reason=pcall(vise.gameui.save_get,packKey)
		if not ok or g~=packGen or reason=="not_read" then
			packReady=false; notify("Save changed; backpack refreshing"); return false
		end
	end
	return true
end
local function beginAmmo(hash,deposit,amount,automatic)
	if not readyForPackAction() then return end
	X.autoAmmoDone=X.autoAmmoDone or {};X.autoAmmoDone[hash]=true
	local items=X.AmmoShop.find(hash,X,state.weapons)
	if #items==0 then if not automatic then notify("Equip a compatible weapon in Weapons / Locker first") else log(string.format("Auto ammo %08X: retained in pack; no carried weapon",hash)) end; return end
	if not deposit and (pack.ammo[hash] or 0)<=0 then notify("No stored rounds");return end
	local before=ammoCount(hash)
	if before==nil then if not automatic then notify("Game ammunition count unavailable; reserve unchanged") else log(string.format("Auto ammo %08X: live count unavailable; reserve unchanged",hash)) end; return end
	X.refreshAmmoRows(hash,before)
	local qty,limit,source
	if deposit then
		qty=math.min(amount or Backpack.batch,math.max(0,before-1),Backpack.room(pack,"ammo",hash))
	else
		limit,source=X.AmmoShop.capacity(call,player,hash,items)
		if not limit then log(string.format("Ammo transfer: capacity unavailable for %08X (%s); reserve unchanged",hash,items[1].label));notify("Game ammunition capacity unavailable; reserve unchanged"); return end
		qty=math.min(amount or Backpack.batch,pack.ammo[hash] or 0,math.max(0,limit-before))
	end
	if qty<=0 then if not automatic then notify(deposit and "No spare rounds or backpack is full" or "Game ammo is full") end; return end
	local target=deposit and before-qty or before+qty
	local updated=Backpack.beginTransfer(pack,deposit and "deposit" or "withdraw",hash,before,target)
	if not updated or not commitPack(updated) then notify("Could not save transaction; no ammo changed"); return end
	transferWait=0; transferStable=0; transferObserved=nil
	X.ammoSession=true;X.ammoStableTime=0;X.ammoAutomatic=automatic==true;X.ammoLoadLimit=limit
	log(string.format("Ammo transfer %s %08X: %d -> %d | capacity %s (%s)",deposit and "deposit" or "withdraw",hash,before,target,tostring(limit or "-"),source or "deposit"))
	local ok=call("WEAPON::SET_PED_AMMO_BY_TYPE","h,u32,i32,u32->",player,hash,target,ACQUIRE_REASON)
	notify(ok and (automatic and "Loading compatible on-hand ammunition..." or "Transferring ammunition...") or "Ammo request failed; checking transaction")
	return true
end
local function pollAmmo(dt)
	if not open or not packReady or not pack or not pack.pending or not safe then return end
	local j=pack.pending
	transferWait+=dt
	local observed=ammoCount(j.hash)
	if observed~=nil and observed~=transferObserved then X.refreshAmmoRows(j.hash,observed) end
	if observed~=nil and observed==transferObserved then transferStable+=1;X.ammoStableTime=(X.ammoStableTime or 0)+dt
	else transferObserved=observed; transferStable=0;X.ammoStableTime=0 end
	local exact=observed==j.target and transferStable>=2
	if not exact and transferWait<8 then return end
	local partial=X.ammoSession==true and (X.ammoStableTime or 0)>=1 and observed~=nil and observed~=j.before
		and observed>=math.min(j.before,j.target) and observed<=math.max(j.before,j.target)
	local updated,result,qty=Backpack.finishTransfer(pack,exact and observed or partial and observed or nil,partial)
	if updated and commitPack(updated) then
		if result=="success" or result=="partial" then
			notify((j.dir=="deposit" and "Stored " or X.ammoAutomatic and "Loaded on hand: " or "Withdrew ")..qty.." rounds"..(result=="partial" and " (partial; reserve reconciled)" or ""))
		else notify(result=="unconfirmed_reserved" and "Ammo withdrawal unconfirmed; reserved rounds not refunded" or "Ammo deposit unconfirmed; no backpack credit") end
		log("Ammo transfer settled: "..result.." | observed "..tostring(observed).." | requested "..j.target)
		X.autoAmmoDone=X.autoAmmoDone or {};X.autoAmmoDone[j.hash]=true
		if X.ammoAutomatic and X.ammoSession and exact then
			X.autoAmmoOK=X.autoAmmoOK or {};X.autoAmmoOK[j.hash]=true
			if (pack.ammo[j.hash] or 0)>0 and observed<(X.ammoLoadLimit or observed) then X.queueAutoAmmo(j.hash) end
		end
		transferWait=0;transferStable=0;X.ammoSession=nil;X.ammoAutomatic=nil
	end
end
function X.queueAutoAmmo(hash)
	if not cfg.autoAmmo then return end
	X.autoAmmoDone=X.autoAmmoDone or {}
	if Backpack.validHash(hash) then X.autoAmmoDone[hash]=nil;X.autoAmmoPriority=hash end
	X.autoAmmoClock=0.4
end
function X.autoAmmoTick(dt)
	if not cfg.autoAmmo or not cfg.weapons or not cfg.backpack or not open or not safe or not weaponsReady
		or not packReady or not pack or pack.pending or not next(pack.ammo) or X.equipJob or outfitJob or context or X.searching then return end
	local hash=X.AmmoShop.nextAuto(X,pack.ammo,dt)
	if hash then beginAmmo(hash,false,X.autoAmmoOK and X.autoAmmoOK[hash] and Backpack.maxTransfer or 30,true) end
end
local function updateLocation()
	local ok,x,y,z=pcall(vise.native.call,"ENTITY::GET_ENTITY_COORDS","h,b->v3",player,true)
	if ok and Backpack.validPosition(x,y,z) then px,py,pz=x,y,z; return true end
	px,py,pz=nil,nil,nil
	return false
end
local function refreshMedical()
	local ok,hp=call("ENTITY::GET_ENTITY_HEALTH","h->i32",player)
	local om,m=call("ENTITY::GET_ENTITY_MAX_HEALTH","h,b->i32",player,false)
	hpNow=ok and type(hp)=="number" and hp or nil
	hpMax=om and type(m)=="number" and m>0 and m or nil
	local oi,inv=call("INVENTORY::_INVENTORY_GET_INVENTORY_ID_FROM_PED","h->i32",player)
	medicalReady=oi and type(inv)=="number" and inv~=0 and inv~=-1
	local next={}
	if medicalReady then
		for _,d in ipairs(nativeSupplies) do
			local okQ,n=call("INVENTORY::_INVENTORY_GET_ITEM_QUANTITY_WITH_ITEMID","i32,u32,b->u64",inv,d.hash,false)
			if type(n)=="string" then n=tonumber(n) end
			if not okQ or type(n)~="number" or n<0 or n>1000 or n~=math.floor(n) then
				medicalReady=false; next={}; break
			end
			next[d.hash]=n
			if nativeCounts[d.hash]~=nil and n>nativeCounts[d.hash] then notify("Game pickup: "..d.label.." x"..(n-nativeCounts[d.hash])) end
		end
	end
	nativeCounts=next
	if open then updateLocation(); dirty=true end
end
local function appendStacks(rows,d,qty,kind,index)
	while qty>0 do
		local n=math.min(qty,Backpack.stackMax)
		table.insert(rows,{type=kind,hash=d.hash or index,kind=d.kind,label=d.label,id=d.id,count=n,weight=d.weight,art=d.art})
		qty-=n
	end
end
function X.packRow()
	local level=packReady and pack and pack.packLevel or 0
	return {type="packupgrade",hash=0,kind="pack",label="Backpack capacity upgrade",level=level,price=level<Backpack.packMax and 2500*(level+1) or 0}
end
function X.ammoLabel(hash)
	local best
	for _,w in pairs(state.weapons) do if w.ammoType==hash and (not best or w.label<best.label) then best=w end end
	return best and (best.label..(best.kind=="throw" and " reserve" or " ammo")) or ("Ammo "..string.format("%08X",hash))
end
local function supplyRows(filter)
	local rows={}
	if filter=="Trade" then
		if packReady and pack then for _,d in ipairs(Backpack.supplies) do if d.sell and d.sell>0 then appendStacks(rows,d,pack.supplies[d.id] or 0,"supply",1) end end end
		return rows
	end
	if filter=="Nearby" then
		if packReady and pack and px then
			for _,row in ipairs(X.weaponLoot:rows(pack,px,py,pz)) do table.insert(rows,row) end
			for _,g in ipairs(pack.cashDrops or {}) do
				if Backpack.near(g,px,py,pz) then table.insert(rows,{type="cashdrop",kind="misc",hash=g.key,label="Cash $"..g.amount,count=g.amount}) end
			end
			for _,g in ipairs(pack.ground) do
				if Backpack.near(g,px,py,pz) then
					if g.ammo then
						table.insert(rows,{type="ground",hash=g.key,kind="ammo",label=X.ammoLabel(g.ammo),ammoType=g.ammo,count=g.count,weight=Backpack.ammoWeight})
					else
						local d=Backpack.byId[g.id]
						table.insert(rows,{type="ground",hash=g.key,kind=d.kind,label=d.label,id=g.id,count=g.count,weight=d.weight})
					end
				end
			end
		end
		if cfg.pickup and X.nearby then for _,it in pairs(X.nearby) do table.insert(rows,it) end end
		return rows
	end
	if filter~="Shop" and not packReady then
		if filter=="All" or filter=="Pack" or filter=="Medical" then
			for _,d in ipairs(nativeSupplies) do
				if filter~="Medical" or d.kind=="medical" then appendStacks(rows,d,nativeCounts[d.hash] or 0,"native") end
			end
		end
		return rows
	end
	if filter=="Shop" then
		if cfg.weapons and cfg.backpack then
			for _,row in ipairs(X.AmmoShop.rows(state.weapons,weaponMap,X.talentPrice)) do
				local n,price=X.AmmoShop.quote(row,packReady and pack and Backpack.room(pack,"ammo",row.hash) or 0,X.talentPrice)
				row.buyQty=n;row.price=price or row.price
				table.insert(rows,row)
			end
		end
		if cfg.backpack then table.insert(rows,X.packRow()) end
		if cfg.weapons then
			for _,e in ipairs(weaponList) do
				if e.kind=="throw" and not state.weapons[e.hash] then table.insert(rows,{type="gunshop",hash=e.hash,kind=e.kind,label=e.label,price=65}) end
			end
		end
		for i,d in ipairs(Backpack.supplies) do
			if not d.lootOnly then table.insert(rows,{type="shop",hash=i,kind=d.kind,label=d.label,id=d.id,price=X.talentPrice(d),weight=d.weight}) end
		end
		if cfg.weapons then
			for _,e in ipairs(weaponList) do
				if e.kind~="utility" and e.kind~="throw" and not X.weaponLoot:isUnique(e.hash) and not state.weapons[e.hash] then table.insert(rows,{type="gunshop",hash=e.hash,kind=e.kind,label=e.label or ("Weapon "..string.format("%08X",e.hash)),price=e.kind=="side" and 650 or e.kind=="long" and 1600 or 250}) end
			end
		end
		return rows
	end
	for i,d in ipairs(Backpack.supplies) do
		local qty=pack.supplies[d.id] or 0
		if filter~="Medical" or d.kind=="medical" then appendStacks(rows,d,qty,"supply",i) end
	end
	if filter=="Medical" then
		for _,d in ipairs(nativeSupplies) do
			if d.kind=="medical" then appendStacks(rows,d,nativeCounts[d.hash] or 0,"native") end
		end
		return rows
	end
	local types={}
	for _,w in pairs(state.weapons) do
		if Backpack.validHash(w.ammoType) then
			local old=types[w.ammoType]
			if not old or w.label<old.label then types[w.ammoType]=w end
		end
	end
	for h,n in pairs(pack.ammo) do if not types[h] then types[h]=false end end
	local hashes={}
	for h,_ in pairs(types) do table.insert(hashes,h) end
	table.sort(hashes)
	for _,h in ipairs(hashes) do
		local w=types[h]; local qty=pack.ammo[h] or 0
		if qty>0 or (filter=="Pack" and w) then
			table.insert(rows,{type="ammo",hash=h,kind="ammo",label=w and (w.kind=="throw" and w.label.." reserve" or w.label.." ammo") or "Ammo "..string.format("%04X",h%65536),
				art=w and (w.kind=="throw" and (X.weaponArt[w.hash] or "ammo_throw") or X.AmmoShop.art[(weaponMap[w.hash] or {}).category]) or "ammo",
				weaponLabel=w and w.label or "No matching weapon owned",count=qty,gameAmmo=w and w.ammo or nil})
		end
	end
	for _,d in ipairs(nativeSupplies) do appendStacks(rows,d,nativeCounts[d.hash] or 0,"native") end
	if filter=="Pack" and cfg.backpack then
		table.insert(rows,X.packRow())
		for _,v in ipairs(X.weaponLoot:rows(pack)) do table.insert(rows,v) end
	end
	if filter=="All" or filter=="Pack" then
		local cash=X.readWallet and X.readWallet()
		if cash then table.insert(rows,{type="cash",kind="misc",label="Cash $"..cash,id="wallet",count=cash}) end
	end
	return rows
end
local function readCurrency(bucket)
	local ok,n=call("VISE::_ADD_CASH","u32,i64->i64",bucket,0)
	if ok and type(n)=="number" and n>=0 and n==math.floor(n) then return n end
end
local function readWallet() return readCurrency(WALLET) end
X.readWallet=readWallet
function X.paymentAccount(forceWallet)
	if cfg.payBuckMe and not forceWallet then return BANK,"BUCK ME" end
	return WALLET,"Wallet"
end
function X.paymentLabel()
	local _,label=X.paymentAccount(); return label
end
function X.debit(price,forceWallet)
	if type(price)~="number" or price~=math.floor(price) or price<=0 then return nil end
	local bucket,label=X.paymentAccount(forceWallet)
	local balance=readCurrency(bucket)
	if balance==nil then notify(label.." unavailable"); return nil end
	if balance<price then notify("Insufficient "..label.." funds"); return nil end
	local ok,after=call("VISE::_ADD_CASH","u32,i64->i64",bucket,-price)
	if not ok or type(after)~="number" or after<0 then notify(label.." debit unconfirmed"); return nil end
	local taken=balance-after
	if taken~=price then
		if taken>0 and taken<price then
			local yes,restored=call("VISE::_ADD_CASH","u32,i64->i64",bucket,taken)
			notify(yes and restored==balance and "Partial debit refunded" or "Partial debit refund unconfirmed")
		else notify(label.." debit refused or unexpected") end
		return nil
	end
	return {bucket=bucket,label=label,price=price,balance=balance,ped=player}
end
function X.refund(receipt)
	if receipt.ped~=player then return false end
	local ok,returned=call("VISE::_ADD_CASH","u32,i64->i64",receipt.bucket,receipt.price)
	return ok and returned==receipt.balance
end
function X.purchaseUpgrade(updated,price,label,forceWallet)
	if not updated then notify("Upgrade unavailable or garment limit reached"); return false end
	if price==0 then
		if commitPack(updated) then notify(label.." saved"); return true end
		notify("Upgrade save refused"); return false
	end
	local receipt=X.debit(price,forceWallet)
	if not receipt then return false end
	if not commitPack(updated) then
		notify(X.refund(receipt) and "Save refused; "..receipt.label.." refunded" or "Save refused; refund unconfirmed")
		return false
	end
	notify(label.." purchased for $"..price.." via "..receipt.label); return true
end
function X.upgradePack()
	if not cfg.backpack or not cfg.shop then notify("Enable backpack and shop to upgrade capacity");return end
	if not readyForPackAction() then return end
	local updated,price=Backpack.packUpgrade(pack)
	if not updated then notify("Backpack capacity is at maximum");return end
	X.purchaseUpgrade(updated,price,"Backpack capacity +5 kg")
end
function X.priceText(n)
	return n>0 and ("$"..n) or "OWNED"
end
local function buySupply(id)
	if not readyForPackAction() then return end
	local d=Backpack.byId[id]
	if not d or d.lootOnly or Backpack.room(pack,"supply",id)<1 then notify("Backpack or stack is full"); return end
	local next=Backpack.copy(pack)
	if not Backpack.add(next,"supply",id,1) then return end
	X.purchaseUpgrade(next,X.talentPrice(d),d.label)
end
function X.buyAmmo(item)
	if not cfg.shop or not cfg.weapons or not cfg.backpack or not readyForPackAction() then return end
	local w=state.weapons[item.weaponHash]
	if not w or not X.owned(w.hash) or w.ammoType~=item.hash then notify("Compatible weapon not verified; refresh shop");return end
	local h=X.ammoTypeForWeapon(w,true)
	if h~=item.hash then notify("Native ammunition type changed; refresh shop");return end
	local qty,price=X.AmmoShop.quote(item,Backpack.room(pack,"ammo",item.hash),X.talentPrice)
	if not qty or qty~=item.buyQty or price~=item.price then notify("Pack capacity or price changed. Review again");return end
	local updated=Backpack.copy(pack)
	if not Backpack.add(updated,"ammo",item.hash,qty) then notify("Backpack full");return end
	if X.purchaseUpgrade(updated,price,item.label.." x"..qty) then dirty=true; X.queueAutoAmmo(item.hash) end
end
function X.buyWeapon(item)
	if not readyForPackAction() or not cfg.shop or not cfg.weapons then return end
	if X.purchasePending then notify("Wait for pending game purchase"); return end
	if X.owned(item.hash) then notify("Already owned"); return end
	local ov,v=call("WEAPON::IS_WEAPON_VALID","u32->b",item.hash)
	if not ov or v~=true then notify("Weapon cannot be verified"); return end
	local receipt=X.debit(item.price); if not receipt then return end
	local got,result=call("VISE::_GIVE_ITEM_TO_PED","h,u32,i32,i32->i32",player,item.hash,1,3)
	if got and result==0 then notify(X.refund(receipt) and "Game refused weapon; "..receipt.label.." refunded" or "Game refused weapon; refund unconfirmed"); return end
	X.purchasePending={hash=item.hash,ped=player,remaining=5,label=item.label}; notify("Weapon purchase submitted; awaiting ownership")
end
function X.purchaseTick(dt)
	local q=X.purchasePending; if not q then return end
	if q.ped~=player then X.purchasePending=nil; return end
	if X.owned(q.hash) then notify(q.label.." now owned"); X.purchasePending=nil; scanClock=1; dirty=true; return end
	q.remaining-=dt
	if q.remaining<=0 then X.purchasePending=nil; notify("Purchase not confirmed; check native inventory/wallet before retry") end
end
function X.target()
	local ok,id=call("PLAYER::PLAYER_ID","->u64"); id=tonumber(id)
	if not ok or not id or id<0 or id>255 then return nil end
	local out=buffer.create(16)
	local a,b=call("PLAYER::GET_ENTITY_PLAYER_IS_FREE_AIMING_AT","i32,buf->b",id,out)
	if not a or b~=true then a,b=call("PLAYER::GET_PLAYER_TARGET_ENTITY","i32,buf->b",id,out) end
	if a and b==true then local h=buffer.readstring(out,0,16); if validHandle(h) and h~=player then return h end end
end
function X.nearbyTick(dt)
	if not open or not cfg.pickup or filters[filterIndex]~="Nearby" or not updateLocation() then X.nearby={}; X.pickProbe=nil; return end
	X.nearby=X.nearby or {}
	for h,it in pairs(X.nearby) do
		it.life-=dt
		if it.life<=0 or not validHandle(h) then X.nearby[h]=nil; dirty=true end
	end
	local q=X.pickProbe
	if q then
		q.age+=dt
		local hit,pt,normal,ent=buffer.create(4),buffer.create(16),buffer.create(16),buffer.create(16)
		local ok,result=call("SHAPETEST::GET_SHAPE_TEST_RESULT","i32,buf,buf,buf,buf,b->u32",q.id,hit,pt,normal,ent,false)
		if ok and result==2 then
			X.pickProbe=nil
			if buffer.readi32(hit,0)~=0 then
				local h=buffer.readstring(ent,0,16)
				if validHandle(h) and h~=player then
					local a,obj=call("ENTITY::IS_ENTITY_AN_OBJECT","h->b",h)
					if a and obj==true then
						local b,weapon=call("OBJECT::IS_PICKUP_WEAPON_OBJECT_VALID","h->b",h)
						local c,id=call("OBJECT::_GET_OBJECT_ITEM_ID","h->u64",h); id=tonumber(id)
						local e=b and weapon==true and weaponMap[id] or nil
						if b and weapon==true and not e then local ow,w=call("WEAPON::_GET_WEAPON_TYPE_FROM_OBJECT","h->i32",h); if ow and type(w)=="number" then e=weaponMap[w%4294967296] end end
						local d=nil
						for _,item in ipairs(nativeSupplies) do if item.hash==id then d=item; break end end
						if e or (c and d) then
							X.nearby[h]={type="worldpickup",id=h,hash=(e and e.hash or d.hash),kind=e and e.kind or d.kind,label=(e and e.label or d and d.label) or "Weapon pickup",life=2.8,weapon=e~=nil}
							dirty=true
						end
					end
				end
			end
		elseif not ok or result~=1 or q.age>.4 then X.pickProbe=nil end
	end
	if not X.pickProbe then
		X.pickSector=((X.pickSector or 0)+1)%24
		local a=X.pickSector*math.pi/6; local range=X.pickSector<12 and 2.4 or 4.5
		local ok,id=call("SHAPETEST::START_SHAPE_TEST_CAPSULE","v3,v3,f32,i32,h,i32->i32",px,py,pz+0.6,px+math.cos(a)*range,py+math.sin(a)*range,pz-0.5,0.3,16,player,7)
		if ok and type(id)=="number" and id>0 then X.pickProbe={id=id,age=0} end
	end
end
function X.pickWorld(item)
	if not cfg.pickup or not safe or not updateLocation() or not validHandle(item.id) then return end
	local b,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",item.id,true)
	if not b or not Backpack.validPosition(x,y,z) or (px-x)^2+(py-y)^2+(pz-z)^2>25 then notify("Pickup out of reach"); return end
	local a,obj=call("ENTITY::IS_ENTITY_AN_OBJECT","h->b",item.id)
	if not a or obj~=true then return end
	if item.weapon then local ok,yes=call("OBJECT::IS_PICKUP_WEAPON_OBJECT_VALID","h->b",item.id); if not ok or not yes then return end
	else local ok,id=call("OBJECT::_GET_OBJECT_ITEM_ID","h->u64",item.id); if not ok or tonumber(id)~=item.hash then return end end
	local ok=call("PED::GIVE_PED_PICKUP_OBJECT","h,h,b->",player,item.id,false)
	if ok then X.nearby[item.id]=nil; scanClock=1; medicalClock=1; dirty=true; notify("Pickup requested; game inventory will refresh") end
end
function X.customer(h)
	if X.outbreak:isInfected(h) or X.party:isMember(h) then return false end
	if not validHandle(h) or h==player or not updateLocation() then return false end
	local a,ped=call("ENTITY::IS_ENTITY_A_PED","h->b",h)
	local b,cop=call("PED::_IS_PED_A_COP","h->b",h)
	local d,human=call("PED::IS_PED_HUMAN","h->b",h)
	local e,isPlayer=call("PED::IS_PED_A_PLAYER","h->b",h)
	local f,dead=call("ENTITY::IS_ENTITY_DEAD","h->b",h)
	local g,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
	return a and ped==true and b and cop==false and d and human==true and e and isPlayer==false and f and dead==false and g and Backpack.validPosition(x,y,z) and (px-x)^2+(py-y)^2+(pz-z)^2<=36
end
function X.findCustomer()
	local aimed=X.target()
	if X.customer(aimed) then return aimed end
	if (X.tradeAge or 9)>1.5 or not updateLocation() then return nil end
	local ok,_,_,yaw=call("CAMERA::GET_GAMEPLAY_CAM_ROT","i32->v3",2)
	if not ok or type(yaw)~="number" then return nil end
	local fx,fy=-math.sin(yaw),math.cos(yaw); local best,bestDist=nil,36
	for _,h in ipairs(X.tradePeds or {}) do
		if h~=player and validHandle(h) then
			local yes,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
			if yes and Backpack.validPosition(x,y,z) then
				local dx,dy,dz=x-px,y-py,z-pz; local d=dx*dx+dy*dy+dz*dz
				if d<bestDist and dx*fx+dy*fy>math.sqrt(d)*0.45 and X.customer(h) then best,bestDist=h,d end
			end
		end
	end
	return best
end
function X.sell(item)
	if not cfg.dealers or not readyForPackAction() then return end
	if not X.customer(X.tradeTarget) then notify("Aim at a nearby non-police pedestrian and open Trade first"); return end
	local d=Backpack.byId[item.id]; if not d or not d.sell or d.sell<=0 then return end
	local bal=readWallet(); if not bal then notify("Wallet unavailable"); return end
	local next=Backpack.copy(pack)
	if not Backpack.take(next,"supply",item.id,1) or not commitPack(next) then notify("Sale could not be saved"); return end
	local price=X.talentSale(d)
	local ok,after=call("VISE::_ADD_CASH","u32,i64->i64",WALLET,price)
	notify(ok and after==bal+price and ("Sold "..d.label.." for $"..price) or "Goods reserved; wallet credit unconfirmed")
	dirty=true
end
function X.cashDrop(amount)
	if not readyForPackAction() or not updateLocation() then return end
	local bal=readWallet(); amount=math.floor(math.min(amount,bal or 0,100000000)); if amount<1 then return end
	local next=Backpack.copy(pack); if #next.cashDrops>=24 then notify("Cash cache limit reached"); return end
	local used={}; for _,g in ipairs(next.cashDrops) do used[g.key]=true end
	local k=1; while used[k] do k+=1 end
	table.insert(next.cashDrops,{key=k,amount=amount,x=px,y=py,z=pz})
	X.purchaseUpgrade(next,amount,"Cash cache",true); dirty=true
end
function X.cashPickup(item)
	if not readyForPackAction() or not updateLocation() then return end
	local bal=readWallet(); if not bal then return end
	local next=Backpack.copy(pack)
	for i,g in ipairs(next.cashDrops) do
		if g.key==item.hash and Backpack.near(g,px,py,pz) then
			table.remove(next.cashDrops,i)
			if commitPack(next) then
				local ok,n=call("VISE::_ADD_CASH","u32,i64->i64",WALLET,g.amount)
				notify(ok and n==bal+g.amount and ("Recovered $"..g.amount) or "Cash credit unconfirmed")
			end
			dirty=true; return
		end
	end
end
X.outbreak.onLoot=function(pos,roll,special,body)
	if pack and pack.pending and packReady then X.weaponLoot:deferSupply(X.outbreak.onLoot,pos,roll,special,body);return end
	if not cfg.backpack or not packReady or not pack or pack.pending or not packMode then return end
	local ids={"ration","snack","water","bandage","medkit","adrenaline","antidote","ammo_cache","cash"}
	local id=ids[math.floor(roll/100)%#ids+1]
	local m=X.talentMods or {}
	if math.floor(roll/900)%100<(m.rareLoot or 0)*100 then id="rare_kit"
	elseif math.floor(roll/7000)%100<(m.medicalLoot or 0)*100 then id=({"bandage","medkit","adrenaline","antidote"})[roll%4+1] end
	if special=="boss" or special=="objective" then id="rare_kit"
	elseif special=="elite" and roll%3==0 then id="rare_kit" end
	local n=special=="boss" and 2 or special=="elite" and 2 or (1+(roll%3==0 and 1 or 0))
	local next
	n=math.min(Backpack.stackMax,n+math.floor((m.quantityLoot or 0)+0.5))
	if id=="cash" then next=Backpack.groundCash(pack,math.floor((10+roll%91)*(1+(m.cashLoot or 0))),pos.x,pos.y,pos.z)
	else next=Backpack.groundLoot(pack,id,n,pos.x,pos.y,pos.z) end
	X.weaponLoot.tag(pack,next,body)
	X.weaponLoot:trace("supply "..id.." x"..n.." registered="..tostring(next and commitPack(next) or false))
end
local function useSupply(id,discard)
	if not readyForPackAction() then return end
	local d=Backpack.byId[id]
	if not d or (pack.supplies[id] or 0)<=0 then return end
	if discard then
		if not updateLocation() then notify("Cannot locate ground cache"); return end
		local next=Backpack.drop(pack,id,1,px,py,pz)
		if next and commitPack(next) then notify("Dropped "..d.label.." - recover in Nearby")
		else notify("Ground cache full or save refused") end
		return
	end
	if id=="antidote" then
		if not cfg.outbreakInfection or not X.outbreak.active or X.outbreak.exposure<=0 then notify("No active infection"); return end
		local next=Backpack.copy(pack)
		if Backpack.take(next,"supply",id,1) and commitPack(next) then X.outbreak:treat(100); notify("Infection cleared") end
		return
	end
	if id=="ammo_cache" or id=="rare_kit" then
		local gun=X.liveWeapon
		if not X.isGun(gun) or not X.owned(gun.hash) then notify("Draw an owned firearm before using this item"); return end
		local next=Backpack.copy(pack)
		if not Backpack.take(next,"supply",id,1) then return end
		if id=="ammo_cache" then
			local hash=X.ammoTypeForWeapon(gun,true)
			if not Backpack.validHash(hash) then notify("Ammo type unavailable"); return end
			local n=math.min(math.floor(30*(1+(X.talentMods.ammoYield or 0))),Backpack.room(next,"ammo",hash))
			if n<=0 or not Backpack.add(next,"ammo",hash,n) then notify("Ammo storage full"); return end
			if commitPack(next) then notify("Stored "..n.." rounds for "..gun.label) end
		elseif cfg.workshop then
			local progressed=0
			for _=1,2 do
				local r=Backpack.rank(next,gun.hash); local index=1
				for i=2,4 do if r[i]<r[index] then index=i end end
				local upgraded=Backpack.workshop(next,gun.hash,index,1)
				if upgraded then next=upgraded; progressed+=1 end
			end
			if progressed>0 and commitPack(next) then notify(gun.label.." earned +"..progressed.." workshop ranks") else notify("No rank available") end
		else notify("Weapon Workshop disabled") end
		return
	end
	if d.heal<=0 then notify("Stored utility item; no gameplay effect yet"); return end
	local ok,hp=call("ENTITY::GET_ENTITY_HEALTH","h->i32",player)
	local okMax,max=call("ENTITY::GET_ENTITY_MAX_HEALTH","h,b->i32",player,false)
	if not ok or not okMax or type(hp)~="number" or type(max)~="number" or hp<=0 or max<=0 then notify("Health unavailable"); return end
	local treats=cfg.outbreak and cfg.outbreakInfection and X.outbreak.active and X.outbreak.exposure>0 and d.kind=="medical"
	local feeds=cfg.outbreakSurvival and X.outbreak.active and ((d.kind=="food" and X.outbreak.hunger<100) or (d.kind=="drink" and X.outbreak.hydration<100))
	if hp>=max and not treats and not feeds then notify("Health is already full"); return end
	local mod=X.talentMods or {}
	local healBonus=0
	if d.kind=="medical" then
		healBonus=(mod.medical or 0)+(id=="medkit" and (mod.medkit or 0) or id=="bandage" and (mod.bandage or 0) or id=="adrenaline" and (mod.adrenaline or 0) or 0)
		if hp/max<.3 then healBonus+=(mod.criticalHeal or 0) end
	end
	local target=math.min(max,hp+math.max(1,math.floor(max*d.heal*(1+math.min(.75,healBonus)))))
	local next=Backpack.copy(pack)
	if not Backpack.take(next,"supply",id,1) or not commitPack(next) then notify("Couldn't save item use"); return end
	if feeds then
		local base=id=="ration" and 35 or id=="water" and 40 or 15
		local bonus=d.kind=="food" and ((mod.food or 0)+(id=="ration" and (mod.ration or 0) or 0)) or (mod.hydration or 0)
		X.outbreak:feed(d.kind,base*(1+math.min(.6,bonus)))
		notify("Consumed "..d.label)
		if hp>=max and not treats then return end
	end
	if treats then
		X.outbreak:treat((id=="medkit" and 50 or id=="bandage" and 20 or 10)*(1+(mod.treatment or 0)))
		notify("Infection reduced to "..X.outbreak.exposure.."%")
		if hp>=max then return end
	end
	local changed=call("ENTITY::SET_ENTITY_HEALTH","h,i32,u64,u64,b,b->",player,target,
		"0x0000000000000000","0x0000000000000000",false,false)
	local verified,after=call("ENTITY::GET_ENTITY_HEALTH","h->i32",player)
	if changed and verified and type(after)=="number" and after>hp then
		notify("Used "..d.label.." (+"..tostring(after-hp).." health)")
	else
		notify("Item consumed; health effect unconfirmed")
	end
end
local function dropStack(item)
	if not readyForPackAction() or not updateLocation() then return end
	local n=math.min(item.count,pack.supplies[item.id] or 0,Backpack.stackMax)
	local next=Backpack.drop(pack,item.id,n,px,py,pz)
	if next and commitPack(next) then notify("Dropped "..n.." "..item.label.." - recover in Nearby")
	else notify("Ground cache full or save refused") end
end
function X.dropAmmo(item,all)
	if not readyForPackAction() then return end
	if not updateLocation() then notify("Cannot locate ground cache");return end
	local n=math.min(pack.ammo[item.hash] or 0,all and Backpack.ammoLimit+200 or Backpack.batch)
	if n<=0 then notify("No stored rounds to drop");return end
	local updated=Backpack.dropAmmo(pack,item.hash,n,px,py,pz)
	if updated and commitPack(updated) then X.autoAmmoDone=X.autoAmmoDone or {};X.autoAmmoDone[item.hash]=true;notify("Dropped "..n.." rounds - recover in Nearby")
	else notify("Ground cache full or save refused; reserve unchanged") end
end
local function pickup(item)
	if not readyForPackAction() or not updateLocation() then return end
	local next,n=Backpack.pickup(pack,item.hash,px,py,pz)
	local saved=next and commitPack(next);X.weaponLoot:trace("pickup "..item.label.." saved="..tostring(saved==true))
	if saved then notify("Picked up "..n.." "..item.label);if item.ammoType then X.queueAutoAmmo(item.ammoType) end
	else notify("Out of reach, backpack full, or save refused") end
end
local function nativeUse(item)
	if not safe or not medicalReady or (nativeCounts[item.hash] or 0)<1 then notify("Native item unavailable"); return end
	close()
	nativePass=20
	notify("Stock wheel enabled for 20s: select "..item.label.." normally")
end
local function resetPlayer(p,character)
    X.builder:reset()
	if X.fracture then X.fracture:reset() end
	X.party:reset();X.pets:reset();X.garage:reset();X.aviation:reset();X.scanNext={};X.poolFallback:reset();X.recruitClick=nil;X.invDelay=0; X.outbreak:reset("player changed")
	X.progress:clear(); X.talentUI:close();X.talentCache=nil;X.talentSig=nil;X.talentMods={};Backpack.setTalentModifiers({});X.talentRatio=nil;X.talentStandUntil=nil;X.talentLastHP=nil;X.talentSession=0;X.talentDamageAt=0;X.talentRegenAt=0;X.talentRegenCarry=0
	local previous=player
	if X.storageCancel then X.storageCancel(X.equipJob) end
	X.equipJob=nil; X.lastGun=nil; X.labWeapon=nil; X.liveWeapon=nil; X.selectedWeapon=nil; X.rawCurrent=nil; X.rawWielded=nil;X.workshopLiveItem=nil;X.workshopLiveWeapon=nil;X.workshopIdentityCache=nil
	if character~=currentCharacter or p==nil then clearPackBinding() end
	labClose(); power:reset(); combat:reset(true)
	player=p
	currentCharacter=character
	X.gear:bind(character)
	nativeCounts={}; medicalReady=false; medicalClock=0; nativePass=0; hpNow=nil; hpMax=nil; px=nil
	X.trunkCache=nil; X.trunkWait=0; X.wornGrace=0; X.lastPowerStats=nil
	close()
	abortOutfit("Outfit update cancelled: player changed")
	state=Model.new(); dirty=true
	scanIndex=1; scanPending={}; scanFirst=true; weaponsReady=false
	wardrobeIndex=0; wardrobeCount=0; wardrobePending={}; clothesFirst=true;X.wardrobeIndices={};X.wardrobeKits={};X.wardrobePendingIndices={};X.wardrobePendingKits={}
	clothingCache={}; outfitReady=false; wardrobeSupported=false
	scanClock=0; wardrobeClock=0; outfitClock=0
	if previous~=p then log("Player changed; refreshing live inventory") end
	refreshCatalog()
end
local function getActive()
	state.active=X.liveWeapon and X.liveWeapon.hash or X.rawCurrent or 0
	local oa,armor=call("PED::_GET_PED_TOTAL_ARMOUR","h->f32",player)
	if oa and type(armor)=="number" then state.armor=math.max(0,armor) else state.armor=nil end
end
function X.inventoryId()
	local ok,id=call("INVENTORY::_INVENTORY_GET_INVENTORY_ID_FROM_PED","h->i32",player)
	if ok and type(id)=="number" and id~=0 and id~=-1 then return id end
end
function X.quantity(inv,h)
	if not inv then return 0 end
	local ok,n=call("INVENTORY::_INVENTORY_GET_ITEM_QUANTITY_WITH_ITEMID","i32,u32,b->u64",inv,h,false); n=tonumber(n)
	return ok and n and n>=0 and n<=100000 and math.floor(n) or 0
end
function X.characterInventoryId()
	if not currentCharacter then return nil end
	local ok,id=call("INVENTORY::_INVENTORY_GET_INVENTORY_OF_CHARACTER","u32->i32",currentCharacter)
	if ok and type(id)=="number" and id~=0 and id~=-1 then return id end
end
function X.owned(h)
	local carriedOk,carried=call("WEAPON::IS_PED_CARRYING_WEAPON","h,u32->b",player,h)
	if carriedOk and carried==true then return true,true end
	local ok,yes=call("WEAPON::HAS_PED_GOT_WEAPON","h,u32,i32,b->b",player,h,0,false)
	if ok and yes==true then return true,not carriedOk or carried~=false end
	if cfg.locker then
		local inv=X.inventoryId()
		if X.quantity(inv,h)>0 then return true,false end
		local id=X.characterInventoryId()
		if id and id~=inv and X.quantity(id,h)>0 then return true,false end
	end
	return false,false
end
function X.lootOwnership(h)
	if X.owned(h) then return true end
	return X.quantity(X.inventoryId(),h)>0 or X.quantity(X.characterInventoryId(),h)>0
end
X.weaponLoot=require("@/fieldkit_weapon_loot").new(vise,Backpack,{
	get=function() return packReady and pack or nil end,
	commit=function(p)
		if not packReady or not packKey or not p then return false end
		if packMode=="story" then
			local ok,g,_,why=pcall(vise.gameui.save_get,packKey)
			if not ok or g~=packGen or why=="not_read" then return false end
		end
		return commitPack(p)
	end,
	lookup=function(h) return weaponMap[h] end,
	art=function(h) return X.weaponArt[h] end,
	registered=function(h)
		if not vise.weapon or not vise.weapon.is_registered then return false end
		local ok,v=pcall(vise.weapon.is_registered,h);return ok and v==true
	end,
	add=function(h,e,label)
		local v=weaponMap[h]
		if v then v.label=label;v.kind=e.kind;v.category=e.category;v.defaultAmmo=e.defaultAmmo
		else putWeaponEntry({hash=h,label=label,kind=e.kind,category=e.category,defaultAmmo=e.defaultAmmo});dirty=true end
		X.weaponArt[h]=X.weaponArt[e.hash]
	end,
	pool=function()
		local now=vise.time and vise.time.clock and vise.time.clock() or 0
		if X.lootPool and now<(X.lootPoolUntil or 0) then return X.lootPool end
		local pool={}
		for _,e in ipairs(Catalog.weapons) do
			if e.kind=="long" or e.kind=="side" then
				local ok,yes=call("WEAPON::IS_WEAPON_VALID","u32->b",e.hash)
				if ok and yes==true then table.insert(pool,e) end
			end
		end
		X.lootPool=pool;X.lootPoolUntil=now+15
		return pool
	end,
	ammo=function()
		local e=X.liveWeapon
		if e then local h=X.ammoTypeForWeapon(e,true);if Backpack.validHash(h) then return h end end
		for _,w in pairs(state.weapons) do if (w.kind=="long" or w.kind=="side") and Backpack.validHash(w.ammoType) then return w.ammoType end end
		if vise.weapon and vise.weapon.default_ammo then
			for _,e in ipairs(Catalog.weapons) do if e.kind=="side" or e.kind=="long" then
				local ok,h=pcall(vise.weapon.default_ammo,e.hash);if ok and Backpack.validHash(h) then return h end
			end end
		end
	end,
	exists=function(h) local ok,v=call("ENTITY::DOES_ENTITY_EXIST","h->b",h);return not ok or v==true end,
	debug=function()return cfg.lootDebug end,owned=X.lootOwnership,
	give=function(h) return call("VISE::_GIVE_ITEM_TO_PED","h,u32,i32,i32->i32",player,h,1,2) end,
	notice=notify,log=log
})
X.fracture=require("@/fieldkit_fractured").new(vise,Backpack,call,{
    get=function()return packReady and pack or nil end,commit=commitPack,log=log,notice=notify,blocked=function(p)return X.builder:inside(p) end,
    clear=function()X.outbreak:clearHunt() end,
    rewards=function(p,pos,s,body)return X.weaponLoot:huntRewards(p,pos,s,body) end,
    questXP=X.Progress.questXP,xpAward=function(id,n)return X.progress:fractureAward(id,n) end})
X.outbreak.shelter=function(p)return #X.builder.zones>0 and p and X.builder:inside(p) end
X.outbreak.onHuntDeath=function(h,p,ready)X.fracture:dead(h,p,ready) end
X.outbreak.suppressHuntLoot=function(h)return X.fracture:suppress(h) end
if X.outbreak.hordeSpawn then X.outbreak.hordeSpawn.onHuntSpawn=function(h,j)return X.fracture:spawned(h,j) end end
function X.lootMarkerTick(dt)
	X.lootMarkers={}
	if not cfg.lootMarkers or not cfg.backpack or not packReady or not pack or not X.xpHud or open or X.screen.tab or labOpen or power.flight then X.weaponLoot:glow(call,nil);X.lastLootMarkers=nil;return end
	X.lootMarkerTime=(X.lootMarkerTime or 0)+dt
	if X.lootMarkerTime<0.15 then X.lootMarkers=X.lastLootMarkers or {};return end
	X.lootMarkerTime=0
	local ok,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",player,true)
	if ok and Backpack.validPosition(x,y,z) then X.lootMarkers=X.weaponLoot:markers(pack,x,y,z,call,cfg.frLootHUD) end
	X.weaponLoot:glow(call,X.lootMarkers)
	X.lastLootMarkers=X.lootMarkers
end
function X.enemyLootClass(h)
	if h==player or X.party:isMember(h) then return nil end
	local r=X.outbreak.records[h]
	if r and r.role=="zombie" then return {zombie=true,special=r.special} end
	local a,human=call("PED::IS_PED_HUMAN","h->b",h)
	local b,isPlayer=call("PED::IS_PED_A_PLAYER","h->b",h)
	if not a or human~=true or not b or isPlayer~=false then return nil end
	local c,inCombat=call("PED::IS_PED_IN_COMBAT","h,h->b",h,player)
	if c and inCombat==true then return {zombie=false} end
	local d,rel=call("PED::GET_RELATIONSHIP_BETWEEN_PEDS","h,h->i32",h,player)
	if d and (rel==4 or rel==5) then return {zombie=false} end
end
function X.enemyLootDeath(h,pos,info)
	if X.fracture:suppress(h) then return end
	if not cfg.backpack or not packReady or not pack or not currentCharacter then X.weaponLoot:trace("ineligible / save or backpack unavailable");return end
	if not info.zombie and (not cfg.weaponDrops or not cfg.weapons) then return end
	local ok,err=pcall(X.weaponLoot.death,X.weaponLoot,h,pos,info.zombie,info.special,cfg.weaponDrops and cfg.weapons,cfg.weaponDropChance)
	if not ok then X.weaponLoot:trace("generation error "..tostring(err)) end
end
X.progress.classifyEnemy=X.enemyLootClass
X.progress.onEnemyDeath=function(h,info)
	local ok,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
	if ok and Backpack.validPosition(x,y,z) and (x~=0 or y~=0 or z~=0) then X.enemyLootDeath(h,{x=x,y=y,z=z},info)
	elseif info.zombie then
		local rec=X.outbreak.records[h]
		if rec and rec.pos and (rec.pos.x~=0 or rec.pos.y~=0 or rec.pos.z~=0) then X.enemyLootDeath(h,rec.pos,info) end
	end
end
X.outbreak.onEnemyDeath=function(h,pos,special,chance,roll)
	if cfg.lootDebug then
		local ok,k=call("PED::GET_PED_SOURCE_OF_DEATH","h->h",h)
		local id=h:gsub(".",function(v)return string.format("%02X",string.byte(v))end)
		X.weaponLoot:trace(string.format("zombie=%s dead=true killer=%s eligible=%s table=%s roll=%d chance=%.1f xyz=%.2f %.2f %.2f",id,ok and (k==player and "player" or "other") or "unknown",tostring(cfg.backpack and packReady),special or "normal",roll,chance,pos.x,pos.y,pos.z))
	end
	X.enemyLootDeath(h,pos,{zombie=true,special=special})
end
function X.combatEntry(h)
	if type(h)~="number" then return nil end
	h=h%4294967296
	if not Backpack.validHash(h) or h==unarmed then return nil end
	local e=weaponMap[h]
	if e and (e.kind=="side" or e.kind=="long" or e.kind=="throw" or e.kind=="melee") then
		e.label=e.label or (Model.labels[e.kind].." "..string.format("%04X",h%65536))
		return e
	end
	if e and e.ordinal then return nil end
	X.unknownWeaponKinds=X.unknownWeaponKinds or {}
	if X.unknownWeaponKinds[h] then return nil end
	local ok,valid=call("WEAPON::IS_WEAPON_VALID","u32->b",h)
	local a,group=call("WEAPON::GET_WEAPONTYPE_GROUP","u32->i32",h)
	local kind=a and type(group)=="number" and groupKinds[group%4294967296] or nil
	if ok and valid==true and kind then
		if not e then
			e={hash=h,kind=kind,category=kind}
			putWeaponEntry(e)
		else e.kind=kind; e.category=kind end
		if state.weapons[h] then state.weapons[h].kind=kind; state.weapons[h].label=e.label or (Model.labels[kind].." "..string.format("%04X",h%65536)) end
		e.label=e.label or (Model.labels[kind].." "..string.format("%04X",h%65536))
		dirty=true
		return e
	end
	if ok and a then X.unknownWeaponKinds[h]=true end
	return nil
end
function X.isGun(e)
	return e~=nil and (e.kind=="long" or e.kind=="side")
end
function X.sampleWeapons()
	local b=buffer.create(4)
	local ok,yes=call("WEAPON::GET_CURRENT_PED_WEAPON","h,buf,i32,b->b",player,b,0,false)
	X.rawCurrent=ok and yes==true and buffer.readu32(b,0) or nil
	local ow,w=call("WEAPON::_GET_WIELDED_PED_WEAPON","h,b->u32",player,false)
	X.rawWielded=ow and type(w)=="number" and w%4294967296 or nil
	local os,sel=call("WEAPON::GET_SELECTED_PED_WEAPON","h->u32",player)
	X.rawSelected=os and type(sel)=="number" and sel%4294967296 or nil
	local actual=X.combatEntry(X.rawWielded) or X.combatEntry(X.rawCurrent)
	local selected=X.combatEntry(X.rawSelected)
	X.liveWeapon=actual
	X.selectedWeapon=selected
	if not actual and selected and X.rawCurrent~=unarmed and X.rawWielded~=unarmed and not phoneIsOpen and not labOpen then
		local owned,carried=X.owned(selected.hash)
		if owned and carried then X.liveWeapon=selected end
	end
end
function X.rememberGun(dt)
	if not safe or phoneIsOpen or labOpen or open or X.characterOpen or power.flight then return end
	local w=X.workshopLiveItem or X.liveWeapon
	if X.isGun(w) then
		local owned=X.owned(w.hash)
		if owned then X.lastGun=w; X.gunMissing=0; return end
	end
	if not w and X.isGun(X.selectedWeapon) then
		local owned,carried=X.owned(X.selectedWeapon.hash)
		if owned and carried then X.lastGun=X.selectedWeapon; X.gunMissing=0; return end
	end
	X.gunMissing=(X.gunMissing or 0)+dt
	if w or X.gunMissing>0.35 then X.lastGun=nil end
end
function X.tradeOwned(h)
	return packReady and pack and pack.weaponLoot[h] and pack.weaponLoot[h].state=="s"
end
function X.workshopTarget()
	local w=X.labWeapon
	if not X.isGun(w) or not player or not safe then return nil end
	if X.tradeOwned(w.hash) then return w end
	local owned,carried=X.owned(w.hash)
	if not owned or (not carried and not cfg.locker) then X.labWeapon=nil; return nil end
	return w
end
function X.workshopPicker(target)
	return {rows={},cursorHash=target and target.hash or nil,selecting=target==nil}
end
function X.refreshWorkshopPicker(picker,target)
	if not picker then return end
	local snapshot=state.weapons
	local targetHash=target and target.hash or nil
	if picker.pack~=pack or picker.snapshot~=snapshot or picker.targetHash~=targetHash or picker.character~=currentCharacter then
		local rows,seen={},{}
		for _,w in pairs(snapshot) do
			if X.isGun(w) and Backpack.validHash(w.hash) and (cfg.locker or not w.stored) then
				rows[#rows+1]=w;seen[w.hash]=true
			end
		end
		picker.pack=pack
		if packReady and pack then for _,v in ipairs(X.weaponLoot:rows(pack)) do
			if not seen[v.hash] then rows[#rows+1]=v;seen[v.hash]=true end
		end end
		if X.isGun(target) and not seen[target.hash] and safe then
			local owned,carried=X.owned(target.hash)
			if owned and (cfg.locker or carried) then
				rows[#rows+1]={type="weapon",hash=target.hash,kind=target.kind,label=target.label,stored=not carried}
			end
		end
		table.sort(rows,function(a,b)
			local al,bl=a.label:lower(),b.label:lower()
			if al~=bl then return al<bl end
			return a.hash<b.hash
		end)
		picker.rows=rows;picker.snapshot=snapshot;picker.targetHash=targetHash;picker.character=currentCharacter
	end
	local index=nil;local targetIndex=nil
	for i,w in ipairs(picker.rows) do
		if w.hash==picker.cursorHash then index=i end
		if w.hash==targetHash then targetIndex=i end
	end
	picker.index=index or targetIndex or 1
	picker.cursorHash=picker.rows[picker.index] and picker.rows[picker.index].hash or nil
end
function X.workshopPickerInput(picker,target)
	X.refreshWorkshopPicker(picker,target)
	if X.bind("context") then
		picker.selecting=not picker.selecting
		if picker.selecting then
			picker.cursorHash=target and target.hash or picker.cursorHash
			X.refreshWorkshopPicker(picker,target)
		end
		return true,nil
	end
	if not picker.selecting then
		if X.bind("confirm") then picker.selecting=true;picker.cursorHash=target and target.hash or picker.cursorHash;X.refreshWorkshopPicker(picker,target);return true,nil end
		return false,nil
	end
	local n=#picker.rows
	if n==0 then return true,nil end
	local delta=X.bind("up") and -1 or X.bind("down") and 1 or X.bind("pageup") and -6 or X.bind("pagedown") and 6 or 0
	if delta~=0 then
		picker.index=(picker.index-1+delta)%n+1;picker.cursorHash=picker.rows[picker.index].hash
	elseif X.bind("confirm") then
		local candidate=picker.rows[picker.index]
		if safe and candidate and X.isGun(candidate) then
			if X.tradeOwned(candidate.hash) then picker.selecting=false;return true,candidate end
			local owned,carried=X.owned(candidate.hash)
			if owned and (cfg.locker or carried) then
				picker.selecting=false
				log("Workshop selection: "..candidate.label.." ["..string.format("%08X",candidate.hash).."] "..(carried and "carried" or "locker"))
				return true,{type="weapon",hash=candidate.hash,kind=candidate.kind,label=candidate.label,stored=not carried}
			end
		end
		notify("Weapon no longer owned or accessible; choose another")
	end
	return true,nil
end
function X.workshopWindow(picker,maxRows,target)
	local rows=picker and picker.rows or {}
	local index=picker and picker.index or 1
	if picker and not picker.selecting and target then
		for i,w in ipairs(rows) do if (w.kit or w.hash)==(target.kit or target.hash) then index=i;break end end
	end
	local first=math.clamp(index-maxRows+1,1,math.max(1,#rows-maxRows+1))
	return rows,first,index
end
function X.carryTick(dt)
	X.carryClock=(X.carryClock or 0)+dt
	if X.carryClock<1 then return end
	X.carryClock=0
	local inv=X.inventoryId()
	if cfg.carry and cfg.enabled and inv then
		if X.carryId~=inv then
			if X.carryId then call("INVENTORY::_RESET_LONGARM_CARRY_LIMIT","i32->b",X.carryId) end
			local ok,yes=call("INVENTORY::_SET_LONGARM_CARRY_LIMIT","i32,u32->b",inv,50)
			X.carryId=ok and yes==true and inv or nil
		end
	elseif X.carryId then call("INVENTORY::_RESET_LONGARM_CARRY_LIMIT","i32->b",X.carryId); X.carryId=nil end
end
local function scanWeapons()
	local newCount=0
	local limit=10
	for _=1,limit do
		local e=weaponList[scanIndex]
		if not e then
			local old=state.weapons
			for h,_ in pairs(scanPending) do if not old[h] then newCount+=1 end end
			state.weapons=scanPending; dirty=true
			scanPending={}
			scanIndex=1
			Model.reconcile(state)
			weaponsReady=true
			if not scanFirst and newCount>0 then notify(tostring(newCount).." new weapon(s) acquired") end
			scanFirst=false
			break
		end
		local has,carried=X.owned(e.hash)
		if has then
			local ammo=nil
			local ammoType=X.ammoTypeForWeapon(e,true)
			if Backpack.validHash(ammoType) then
				local okA,a=call("WEAPON::GET_PED_AMMO_BY_TYPE","h,u32->i32",player,ammoType)
				if okA and type(a)=="number" then ammo=math.max(0,a) end
			end
			local label=e.label or (Model.weaponLabels[e.category] or Model.labels[e.kind] or "Weapon").." "..string.format("%04X",e.hash%65536)
			scanPending[e.hash]={type="weapon",hash=e.hash,kind=e.kind,label=label,ammo=ammo,ammoType=ammoType,stored=not carried}
		end
		scanIndex+=1
	end
end
local function scanWardrobe()
	if not vise.wardrobe or not vise.wardrobe.count or not vise.wardrobe.get then return end
	if wardrobeIndex==0 then
		local ok,n=pcall(vise.wardrobe.count,player)
		if not ok or type(n)~="number" or n<0 then wardrobeSupported=false; return end
		wardrobeSupported=true
		wardrobeCount=math.min(n,4096)
		wardrobePending={};X.wardrobePendingIndices={};X.wardrobePendingKits={}
	end
	for _=1,16 do
		if wardrobeIndex>=wardrobeCount then
			local previous=state.clothes
			local count=0
			for h,_ in pairs(wardrobePending) do if not previous[h] then count+=1 end end
			state.clothes=wardrobePending; X.gear:merge(state,resolveClothing);dirty=true
			X.wardrobeIndices=X.wardrobePendingIndices;X.wardrobeKits=X.wardrobePendingKits
			wardrobePending={}; wardrobeIndex=0
			if not clothesFirst and count>0 then notify(tostring(count).." new wardrobe item(s)") end
			clothesFirst=false
			return
		end
		local ok,h=pcall(vise.wardrobe.get,player,wardrobeIndex)
		if not ok then wardrobeSupported=false; wardrobeIndex=0; return end
		if type(h)=="number" and h~=0 then
			local item=resolveClothing(h)
			if item then
				wardrobePending[h]=item;X.wardrobePendingIndices[h]=wardrobeIndex
				local old=X.wardrobePendingKits[item.kit]
				if not old or h<old.hash then X.wardrobePendingKits[item.kit]={hash=h,index=wardrobeIndex} end
			end
		end
		wardrobeIndex+=1
	end
end
function X.garmentWorn(item)
	if not outfitReady or not item then return false end
	for _,w in ipairs(state.worn) do if w.kit==item.kit and w.kind==item.kind then return true end end
	return false
end
function X.garmentOwned(item)
	if not item or not Backpack.upgradeKinds[item.kind] or not Backpack.validHash(item.kit) then return false end
	if X.garmentWorn(item) or X.gear.owned[tostring(item.hash)] then return true end
	if not wardrobeSupported or not vise.wardrobe or not vise.wardrobe.get then return false end
	local ref=X.wardrobeKits and X.wardrobeKits[item.kit]
	local exact=X.wardrobeIndices and X.wardrobeIndices[item.hash]
	local function matches(index)
		if type(index)~="number" then return false end
		local ok,h=pcall(vise.wardrobe.get,player,index)
		if not ok or not Backpack.validHash(h) then return false end
		local got=resolveClothing(h)
		return got~=nil and got.kit==item.kit and got.kind==item.kind
	end
	return matches(exact) or (ref~=nil and ref.index~=exact and matches(ref.index)) or false
end
function X.refreshClothingPicker(picker,row)
	if not row then return nil end
	local target=row.item
	local targetKit=target and target.kit or nil
	if not picker or picker.kind~=row.kind then
		picker={kind=row.kind,rows={},cursorHash=targetKit,selecting=false,label=row.label}
	end
	local wornKit=nil
	if outfitReady then
		for _,w in ipairs(state.worn) do if w.kind==row.kind then wornKit=w.kit;break end end
	end
	if picker.snapshot~=state.clothes or picker.wornKit~=wornKit or picker.character~=currentCharacter then
		local byKit={}
		if outfitReady then
			for _,w in ipairs(state.worn) do
				if w.kind==row.kind and Backpack.validHash(w.kit) then byKit[w.kit]=w end
			end
		end
		if X.wardrobeKits then
			for kit,ref in pairs(X.wardrobeKits) do
				local c=state.clothes[ref.hash]
				if not byKit[kit] and c and c.kind==row.kind and Backpack.validHash(kit) then byKit[kit]=c end
			end
		end
		for h in pairs(X.gear.owned) do
            local piece=state.clothes[tonumber(h)]
            if piece and piece.kind==row.kind and not byKit[piece.kit] then byKit[piece.kit]=piece end
        end
        local rows={}
        for _,c in pairs(byKit) do rows[#rows+1]=c end
		table.sort(rows,function(a,b)
			if a.label~=b.label then return a.label<b.label end
			return a.kit<b.kit
		end)
		picker.rows=rows;picker.snapshot=state.clothes;picker.wornKit=wornKit;picker.character=currentCharacter
	end
	local index,targetIndex=nil,nil
	for i,c in ipairs(picker.rows) do
		if c.kit==picker.cursorHash then index=i end
		if c.kit==targetKit then targetIndex=i end
	end
	picker.index=index or targetIndex or 1
	picker.cursorHash=picker.rows[picker.index] and picker.rows[picker.index].kit or nil
	return picker
end
function X.clothingPickerInput(picker,row)
	if not picker or not row then return false,nil end
	if X.bind("context") or (not picker.selecting and row.kind~="feet" and X.bind("confirm")) then
		picker.selecting=not picker.selecting
		if picker.selecting then
			picker.cursorHash=row.item and row.item.kit or picker.cursorHash
			X.refreshClothingPicker(picker,row)
		end
		return true,nil
	end
	if not picker.selecting then return false,nil end
	local n=#picker.rows
	if n==0 then return true,nil end
	local delta=X.bind("up") and -1 or X.bind("down") and 1 or X.bind("pageup") and -6 or X.bind("pagedown") and 6 or 0
	if delta~=0 then
		picker.index=(picker.index-1+delta)%n+1;picker.cursorHash=picker.rows[picker.index].kit
	elseif X.bind("confirm") then
		local candidate=picker.rows[picker.index]
		if safe then refreshWorn() end
		if safe and candidate and X.garmentOwned(candidate) then
			picker.selecting=false
			log("Clothing upgrade selection: "..candidate.label.." kit="..string.format("%08X",candidate.kit))
			return true,candidate
		end
		notify("Garment no longer verified; wait for wardrobe scan")
	end
	return true,nil
end
local function startOutfit(item,remove)
	if not outfitReady or not player or not safe then notify("Outfit controls unavailable right now"); return end
	if outfitJob then notify("Wait for the previous outfit change"); return end
	if item.kind=="other" or item.kind=="outfit" then notify("Full outfits and unclassified pieces are protected"); return end
	local wornNow=readWorn(player)
	if not wornNow then notify("Could not read current outfit"); return end
	state.worn=wornNow
	if not remove and not item.offer and not state.clothes[item.hash] and not Model.isWorn(state,item) then
		notify("Item is not in your owned wardrobe"); return
	end
	if remove and not Model.isWorn(state,item) then notify("Item is no longer worn"); return end
	local c=copyOutfit(player)
	if not c then notify("Could not copy outfit"); return end
	local removed=0
	local exactPair=(removedClothes[item.kit] and removedClothes[item.kit].pair) or item.pair
	local removedItems={}
	for _,w in ipairs(wornNow) do
		if w.kind==item.kind then
			if w.kit==item.kit then exactPair=w.pair end
			if not remove or w.kit==item.kit then
				local ok,r=call("MISC::_REMOVE_OUTFIT_COLLECTION_ITEM","i32,u32->b",c,w.kit)
				if not ok or not r then release(c); notify("Clothing removal refused"); return end
				removed+=1; table.insert(removedItems,w)
			end
		end
	end
	if remove and removed==0 then release(c); notify("Nothing to remove"); return end
	if not remove then
		local ok,inserted=call("MISC::_INSERT_OUTFIT_COLLECTION_ITEM","i32,u64->b",c,exactPair)
		if not ok or not inserted then release(c); notify("This clothing piece is not loaded or compatible"); return end
	end
	local ok,accepted=call("VISE::_LOAD_OUTFIT_COLLECTION","i32->b",c)
	if not ok or accepted~=true then release(c); notify("VISE outfit loading unavailable or refused"); return end
	outfitJob={coll=c,ped=player,elapsed=0,remove=remove,item=item,exactPair=exactPair,removedItems=removedItems}
	notify(item.offer and "Checking gear compatibility..." or "Streaming outfit change...")
end
local function pollOutfit(dt)
	if not outfitJob then return end
	local j=outfitJob
	j.elapsed+=dt
	if j.ped~=player or not safe or not cfg.enabled or j.elapsed>5 then
		abortOutfit("Outfit change cancelled or timed out"); return
	end
	local ok,req=call("MISC::_GET_APPEARANCE_OF_OUTFIT_COLLECTION","i32->h",j.coll)
	if not ok then abortOutfit("Outfit request unavailable"); return end
	if not validHandle(req) then return end
	local okL,loaded=call("MISC::_HAS_OUTFIT_REQUEST_LOADED","h->b",req)
	if not okL then abortOutfit("Outfit streaming failed"); return end
	if loaded==true then
        if j.item.offer then
            release(j.coll);outfitJob=nil
            if X.screen.tab=="shop" and cfg.shop and cfg.clothing and X.paymentLabel()==j.item.account and readyForPackAction() and not state.clothes[j.item.hash] and not X.garmentWorn(j.item) then
                if X.gear:buy(j.item.offer,X) then X.gear:merge(state,resolveClothing);dirty=true end
            else notify("Shop changed. Purchase cancelled") end
            return
        end
        local okA,applied=call("INVENTORY::_APPLY_INVENTORY_ITEM_TO_PED","h,h,b->b",player,req,false)
		release(j.coll); outfitJob=nil
		if okA and applied==true then
			for _,w in ipairs(j.removedItems) do removedClothes[w.kit]=w end
			if not j.remove then removedClothes[j.item.kit]=nil end
			dirty=true
			notify(j.remove and "Clothing removed; retained in session" or "Clothing applied")
			outfitClock=0.6
		else notify("Game refused outfit change") end
	end
end
function X.guidBuffer(raw)
	if type(raw)~="string" or #raw~=16 or raw==string.rep(string.char(0),16) then return nil end
	local b=buffer.create(32); buffer.writestring(b,0,raw); return b
end
function X.guidOrder(b)
	local alt=buffer.create(32)
	for offset=0,8,8 do
		buffer.copy(alt,offset,b,offset+4,4); buffer.copy(alt,offset+4,b,offset,4)
	end
	return alt
end
function X.guidRead(id,guid)
	if not guid then return nil end
	local rec=buffer.create(128)
	local ok,yes=call("INVENTORY::INVENTORY_GET_INVENTORY_ITEM","i32,buf,buf,b->b",id,guid,rec,false)
	if ok and yes==true then return rec end
end
function X.refreshWorkshopIdentity()
	X.workshopLiveItem=nil;X.workshopLiveWeapon=nil
	if (not cfg.workshop and not (cfg.backpack and cfg.weapons)) or not player or phoneIsOpen or labOpen then return end
	local raw=X.rawCurrent
	if not Backpack.validHash(raw) or raw==unarmed then X.workshopIdentityCache=nil;return end
	local actual=X.liveWeapon
	if actual and (actual.hash~=raw or not X.isGun(actual)) then X.workshopIdentityCache=nil;return end
	local catalog=weaponMap[raw]
	if not actual and (X.rawWielded~=raw or (catalog and catalog.ordinal and not X.isGun(catalog))) then X.workshopIdentityCache=nil;return end
	local guid=buffer.create(32)
	local ok,found=call("WEAPON::_GET_CURRENT_PED_WEAPON_GUID","h,buf->b",player,guid)
	local bytes=ok and found==true and buffer.readstring(guid,0,16) or nil
	if not bytes or not X.guidBuffer(bytes) then X.workshopIdentityCache=nil;return end
	local cached=X.workshopIdentityCache
	local now=vise.time and vise.time.clock and vise.time.clock() or 0
	if not cached or cached.raw~=raw or cached.guid~=bytes or cached.ped~=player or cached.character~=currentCharacter or cached.gen~=packGen or now>=(cached.retry or 0) then
		cached={raw=raw,guid=bytes,ped=player,character=currentCharacter,gen=packGen,retry=now+1}
		local typeOK,typ=call("WEAPON::_GET_WEAPONTYPE_OF_PED_WEAPON_GUID","h,buf->i32",player,guid)
		if typeOK and type(typ)=="number" and typ%4294967296==raw then
			local inv,charInv=X.inventoryId(),X.characterInventoryId()
			for _,id in ipairs({inv or false,charInv~=inv and charInv or false}) do
				if id and not cached.item then
					for _,g in ipairs({guid,X.guidOrder(guid)}) do
						local rec=X.guidRead(id,g)
						if rec then
							local itemHash=buffer.readu32(rec,0x10)
							local item=state.weapons[itemHash] or weaponMap[itemHash]
							if X.isGun(item) and item.hash==itemHash and X.quantity(id,itemHash)>0 then
								cached.item={type="weapon",hash=itemHash,kind=item.kind,label=item.label or clothingLabel(item.kind,itemHash),stored=false}
							end
							break
						end
					end
				end
			end
		end
		X.workshopIdentityCache=cached
	end
	if cached.item then
		X.workshopLiveItem=cached.item
		X.workshopLiveWeapon=actual or {hash=raw,kind=cached.item.kind,label=cached.item.label}
	end
end
X.aura={}
function X.ascensionPath()
    local id=X.Progress.characters[currentCharacter]
    if not id then return nil end
    local ok,c=call("PLAYER::_GET_STORY_CHARACTER_TEMPERAMENT_CONDITION","u32->i32",id.key)
    if not ok or type(c)~="number" then return nil end
    if c==3 then return "Demonic" end
    local yes,l=call("PLAYER::_GET_STORY_CHARACTER_TEMPERAMENT_LEVEL","u32->i32",id.key)
    if yes and l==7 then return "Angelic" end
    return nil
end
function X.workshopRankHash(actual)
	if not actual then return nil end
	local item=X.workshopLiveItem
	if item and X.workshopLiveWeapon and X.workshopLiveWeapon.hash==actual and pack and (pack.weaponRanks[item.hash] or pack.weaponLevels[item.hash] or pack.demonic[item.hash] or pack.angelic[item.hash]) then return item.hash end
	return actual
end
function X.recordGuid(rec)
	return X.guidBuffer(buffer.readstring(rec,0,16))
end
function X.startGuidSearch(j)
	local pedInv,charInv=X.inventoryId(),X.characterInventoryId()
	local ids={}
	for _,id in ipairs({pedInv or false,charInv~=pedInv and charInv or false}) do
		if id then
			local quantity=X.quantity(id,j.hash)
			log("Equip: inventory "..tostring(id).." item "..string.format("%08X",j.hash).." quantity="..quantity)
			if quantity>0 then
				table.insert(ids,id)
				local signed=j.hash>=2147483648 and j.hash-4294967296 or j.hash
				local ok,raw=call("INVENTORY::_INVENTORY_FIND_GUID_FROM_ITEMID","i32,i32->h",id,signed)
				local guid=ok and X.guidBuffer(raw) or nil
				if guid then
					for i,g in ipairs({guid,X.guidOrder(guid)}) do
						local rec=X.guidRead(id,g)
						if rec and buffer.readu32(rec,0x10)==j.hash then
							j.inv,j.guid=id,g
							log("Equip: verified direct GUID (order "..i..") "..j.label)
							return
						end
					end
				end
			end
		end
	end
	if not j.wasStored then return end
	j.search={ids=ids,idIndex=1,slot=0,queue={},visited={},head=1,reads=0,roots=0}
	log("Equip: direct GUID missing; searching inventory root/child records for "..j.label)
end
function X.searchRecord(j,id,guid,rec)
	if not guid or not rec then return false end
	local h=buffer.readu32(rec,0x10)
	if h==j.hash then
		local canonical=X.recordGuid(rec)
		local checked=canonical and X.guidRead(id,canonical)
		if checked and buffer.readu32(checked,0x10)==j.hash then
			j.inv,j.guid=id,canonical
		else
			local direct=X.guidRead(id,guid)
			if direct and buffer.readu32(direct,0x10)==j.hash then j.inv,j.guid=id,guid end
		end
		if j.guid then
			log("Equip: verified locker GUID via inventory tree; id="..tostring(id).." reads="..j.search.reads)
			j.search=nil
			return true
		end
	end
	local q=j.search
	local key=tostring(id)..":"..buffer.readstring(guid,0,16)
	local count=math.min(buffer.readu32(rec,0x38),768)
	if count>0 and h~=0x350BCC77 and not q.visited[key] then
		q.visited[key]=true
		table.insert(q.queue,{id=id,guid=guid,count=count,index=0})
	end
	return false
end
function X.searchGuidTick(j)
	local q=j.search
	if not q then return true end
	for _=1,16 do
		if q.reads>=768 then log("Equip: inventory tree search limit; reads="..q.reads.." roots="..q.roots); j.search=nil; return true end
		local id=q.ids[q.idIndex]
		if id then
			local slot=q.slot
			q.slot+=1
			if q.slot>12 then q.idIndex+=1; q.slot=0 end
			local guid=buffer.create(32)
			local ok,yes=call("INVENTORY::_INVENTORY_FIND_GUID_AT_SLOT","i32,i32,buf->b",id,slot,guid)
			q.reads+=1
			if ok and yes==true then
				local rec=X.guidRead(id,guid)
				if not rec then guid=X.guidOrder(guid); rec=X.guidRead(id,guid) end
				if rec then q.roots+=1 end
				if X.searchRecord(j,id,guid,rec) then return true end
			end
		else
			local node=q.queue[q.head]
			if not node then log("Equip: inventory tree exhausted; reads="..q.reads.." roots="..q.roots); j.search=nil; return true end
			if node.index>=node.count then
				q.head+=1
			else
				local rec=buffer.create(128)
				local ok,yes=call("INVENTORY::_INVENTORY_GET_INVENTORY_ITEM_CHILD","i32,buf,i32,buf->b",node.id,node.guid,node.index,rec)
				q.reads+=1; node.index+=1
				if ok and yes==true and X.searchRecord(j,node.id,X.recordGuid(rec),rec) then return true end
			end
		end
	end
	return false
end
function X.validWeaponGuid(j)
	if not j.guid or (j.inv~=X.inventoryId() and j.inv~=X.characterInventoryId()) then return false end
	local rec=X.guidRead(j.inv,j.guid)
	return rec~=nil and buffer.readu32(rec,0x10)==j.hash and X.quantity(j.inv,j.hash)>0
end
function X.currentGuidMatches(j)
	if not j.guid then return false end
	local out=buffer.create(32)
	local ok,yes=call("WEAPON::_GET_CURRENT_PED_WEAPON_GUID","h,buf->b",player,out)
	if not ok or yes~=true then return false end
	local a=buffer.readstring(j.guid,0,16)
	return a==buffer.readstring(out,0,16) or a==buffer.readstring(X.guidOrder(out),0,16)
end
function X.drawConfirmed(j,current)
	if X.rawWielded==j.hash then return true end
	if not j.wasStored then return current==j.hash end
	local sameHash=current==j.hash
	local sameGuid=not sameHash and X.currentGuidMatches(j)
	if not sameHash and not sameGuid then return false end
	local ok,holding=call("WEAPON::_IS_PED_HOLDING_WEAPON_AT_ATTACH_POINT","h,i32->b",player,0)
	if ok and holding==true then
		if sameGuid then log("Equip: current GUID matches requested instance despite different weapon type hash") end
		return true
	end
	return sameHash and not ok and X.rawWielded==nil
end
function X.storageRequest(j,rec)
	if j.slot~=0x7A78C04D or j.inv~=X.inventoryId() or not vise.events or not vise.events.emit then return false end
	local canonical=X.recordGuid(rec)
	if not canonical or not X.validWeaponGuid(j) then return false end
	local parent=X.guidBuffer(buffer.readstring(rec,0x14,16))
	local root=X.guidRead(j.inv,parent)
	if not root or buffer.readu32(root,0x10)~=0x7A2BBA25 then return false end
	local function hex(bytes)
		return (bytes:gsub(".",function(c) return string.format("%02X",string.byte(c)) end))
	end
	X.storageSeq=(X.storageSeq or 0)+1
	local o,t=call("MISC::GET_GAME_TIMER","->i32")
	local nonce=((o and type(t)=="number" and t or 0)+X.storageSeq)%4294967296
	j.storageToken=string.format("%08X",nonce)..hex(j.ped)..hex(buffer.readstring(canonical,0,16))..
		string.format("%08X%08X",j.inv%4294967296,j.hash)
	j.storageStarted=j.elapsed
	j.sent=true
	j.phase="storageWait"; j.wait=0.1
	local ok=pcall(vise.events.emit,"fieldkit.locker.take",{data=j.storageToken})
	if not ok then j.storageToken=nil; return false end
	log("Equip: native trunk take requested for verified existing weapon "..j.label)
	return true
end
function X.storageCancel(j)
	if j and j.storageToken and vise.events and vise.events.emit then
		pcall(vise.events.emit,"fieldkit.locker.cancel",{data=j.storageToken})
	end
end
function X.weaponObject(j)
	if not j.guid then return false end
	local ok,has=call("WEAPON::_HAS_WEAPON_OBJECT_FOR_GUID","h,buf->b",player,j.guid)
	return ok and has==true
end
function X.storageCarried(j,carried)
	if carried then return true end
	if not j.weaponType or j.weaponType==j.hash or not X.weaponObject(j) then return false end
	local ok,yes=call("WEAPON::IS_PED_CARRYING_WEAPON","h,u32->b",player,j.weaponType)
	return ok and yes==true
end
function X.storageHashDraw(j,hash,mode)
	if not X.validWeaponGuid(j) then return false end
	local valid,yes=call("WEAPON::IS_WEAPON_VALID","u32->b",hash)
	if not valid or yes~=true then return false end
	local ok=call("WEAPON::SET_CURRENT_PED_WEAPON","h,u32,b,i32,b,b,i32->",player,hash,true,0,false,false,mode)
	j.sent=j.sent or ok
	log("Equip: post-trunk hash="..string.format("%08X",hash).." mode="..mode.." submitted="..tostring(ok))
	return ok
end
function X.guidDraw(j,mode,stage)
	if not X.validWeaponGuid(j) then return false end
	local ok=call("WEAPON::SET_CURRENT_PED_WEAPON_BY_GUID","h,buf,b,i32,b,b,i32->",player,j.guid,true,0,false,false,mode)
	log("Equip: "..stage.." GUID draw mode="..mode.." submitted="..tostring(ok).." "..j.label)
	if ok then j.sent=true end
	return ok
end
function X.guidToggle(j,stage)
	if not X.validWeaponGuid(j) then return false end
	local ok=call("WEAPON::_TOGGLE_PED_WEAPON_BY_GUID","h,buf->",player,j.guid)
	log("Equip: "..stage.." GUID toggle submitted="..tostring(ok).." "..j.label)
	if ok then j.sent=true end
	return ok
end
function X.equipFailed(j,reason)
	X.storageCancel(j)
	X.equipJob=nil
	log("Equip: "..reason.." | "..j.label.." current="..tostring(X.rawCurrent).." wielded="..tostring(X.rawWielded).." selected="..tostring(X.rawSelected))
	if j.wasStored then
		nativePass=30
		notify("Equip not confirmed: "..j.label..". Close FieldKit for stock locker (30s).")
	else notify("Equip not confirmed: "..j.label..". Try stock wheel if needed.") end
end
function X.cancelEquip(reason)
	if X.equipJob then
		X.storageCancel(X.equipJob)
		X.equipJob=nil
		if reason then notify("Equip cancelled: "..reason) end
	end
end
function X.equipTick(dt)
	local j=X.equipJob
	if not j then return end
	if j.ped~=player or j.character~=currentCharacter or j.gen~=packGen or
	   not cfg.enabled or not cfg.weapons or not cfg.showInventory or not safe or not X.inventoryMotionSafe() or
	   X.pauseOpen or labOpen or phoneIsOpen or power.flight then
		X.cancelEquip("game state changed"); return
	end
	local hpOK,hp=call("ENTITY::GET_ENTITY_HEALTH","h->i32",player)
	if not cfg.combatInventory and hpOK and j.hp and type(hp)=="number" and hp<j.hp then X.cancelEquip("player hurt"); return end
	local owned,carried=X.owned(j.hash)
	j.elapsed+=dt; j.wait-=dt
	local timeout=j.wasStored and 12 or 4
	if not owned then
		j.missing=(j.missing or 0)+dt
		if not j.sent or j.missing>0.7 or j.elapsed>=timeout then X.cancelEquip("weapon no longer owned") end
		return
	end
	j.missing=0
	local b=buffer.create(4)
	local got,yes=call("WEAPON::GET_CURRENT_PED_WEAPON","h,buf,i32,b->b",player,b,0,false)
	local current=got and yes==true and buffer.readu32(b,0) or nil
	if j.sent and X.drawConfirmed(j,current) then
		j.confirmed+=1
		if j.confirmed>=2 then
			state.active=j.hash
			if state.weapons[j.hash] then state.weapons[j.hash].stored=false end
			Model.assign(state,j.hash,j.preferred); dirty=true; scanClock=1; X.trunkCache=nil
			X.storageCancel(j); X.equipJob=nil; notify("Equipped "..j.label)
			if open and cfg.autoAmmo then X.refreshWorkshopIdentity();X.queueAutoAmmo(X.ammoTypeForWeapon(state.weapons[j.hash] or weaponMap[j.hash],true)) end
			return
		end
		if j.elapsed<timeout then return end
	end
	j.confirmed=0
	if j.elapsed>=timeout then
		X.equipFailed(j,"timed out in "..j.phase)
		return
	end
	if j.wait>0 then return end
	if j.phase=="start" then
		if carried then
			call("WEAPON::SET_CURRENT_PED_WEAPON","h,u32,b,i32,b,b,i32->",player,j.hash,true,0,false,false,0)
			j.sent=true; j.triedZero=true; j.phase="guid"; j.wait=0.6
			log("Equip: carried hash request "..j.label)
		else
			j.phase="guid"; j.wait=0
		end
	elseif j.phase=="guid" then
		X.startGuidSearch(j)
		j.phase=j.guid and "inventory" or "search"
	elseif j.phase=="search" then
		if X.searchGuidTick(j) then
			if j.guid then j.phase="inventory"
			elseif j.wasStored and not carried then X.equipFailed(j,"no matching native GUID after tree search")
			else j.phase="hash" end
		end
	elseif j.phase=="inventory" then
		if not X.validWeaponGuid(j) then
			if j.wasStored and not carried then X.equipFailed(j,"locker GUID no longer valid")
			else j.phase="hash" end
			return
		end
		if not carried then
			local os,space=call("WEAPON::_GET_PED_HAS_SPACE_FOR_WEAPON_GUID","h,buf->b",player,j.guid)
			local oe,can=call("WEAPON::_CAN_PED_EQUIP_WEAPON_GUID","h,buf->b",player,j.guid)
			local oo,obj=call("WEAPON::_HAS_WEAPON_OBJECT_FOR_GUID","h,buf->b",player,j.guid)
			local ot,typ=call("WEAPON::_GET_WEAPONTYPE_OF_PED_WEAPON_GUID","h,buf->i32",player,j.guid)
			local rec=X.guidRead(j.inv,j.guid)
			j.slot=rec and buffer.readu32(rec,0x24) or 0
			j.weaponType=ot and type(typ)=="number" and typ%4294967296 or nil
			if j.weaponType==0 or j.weaponType==unarmed then j.weaponType=nil end
			local slotText=string.format("%08X",j.slot)
			log("Equip: native slot space="..tostring(os and space).." canEquip="..tostring(oe and can)..
				" weaponObject="..tostring(oo and obj).." type="..tostring(ot and typ).." sourceSlot="..slotText..
				" recordEquipped="..tostring(rec and buffer.readu8(rec,0x28) or nil))
			if os and space==false then X.equipFailed(j,"native carry slots full or GUID not available to ped"); return end
			if rec and X.storageRequest(j,rec) then return end
			if not oe or can~=false then
				X.guidDraw(j,4,"locker direct")
				j.phase="lockerToggle"; j.wait=0.7
			else j.phase="lockerInventory"; j.wait=0 end
		else
			j.phase="draw"; j.wait=0
		end
	elseif j.phase=="storageWait" then
		if j.storageResult==false then X.equipFailed(j,"native trunk refused: "..tostring(j.storageReason)); return end
		local has=X.storageCarried(j,carried) or (j.storageResult==true and X.weaponObject(j))
		if has then
			log("Equip: native trunk weapon ready; drawing existing item "..j.label)
			X.storageHashDraw(j,j.hash,0)
			j.phase="storageDrawType"; j.wait=0.7
		elseif j.elapsed-j.storageStarted>=4 then
			X.equipFailed(j,j.storageResult==nil and "native trunk bridge did not respond (check fieldkit-locker.asi)" or "trunk accepted but weapon object not ready")
		end
	elseif j.phase=="storageDrawType" then
		if j.weaponType and j.weaponType~=j.hash and X.weaponObject(j) then
			X.storageHashDraw(j,j.weaponType,4)
		else X.guidDraw(j,4,"post-trunk") end
		j.phase="storageDrawGuid"; j.wait=0.7
	elseif j.phase=="storageDrawGuid" then
		X.guidDraw(j,0,"post-trunk")
		j.phase="storageVerify"; j.wait=1.8
	elseif j.phase=="storageVerify" then
		X.equipFailed(j,"trunk retrieval did not confirm actual draw")
	elseif j.phase=="lockerToggle" then
		if not X.validWeaponGuid(j) then X.equipFailed(j,"locker GUID no longer valid"); return end
		X.guidToggle(j,"locker direct")
		j.toggledStored=not carried
		j.phase="lockerDraw0"; j.wait=0.7
	elseif j.phase=="lockerDraw0" then
		if not X.validWeaponGuid(j) then X.equipFailed(j,"locker GUID no longer valid"); return end
		X.guidDraw(j,0,"locker direct")
		j.phase="lockerInventory"; j.wait=0.7
	elseif j.phase=="lockerInventory" or j.phase=="lockerSlot" then
		if not X.validWeaponGuid(j) then X.equipFailed(j,"locker GUID no longer valid"); return end
		if carried then j.phase="hash"; j.wait=0; return end
		local os,space=call("WEAPON::_GET_PED_HAS_SPACE_FOR_WEAPON_GUID","h,buf->b",player,j.guid)
		if os and space==false then X.equipFailed(j,"native carry slots full"); return end
		local slot=0
		if j.phase=="lockerSlot" then
			local rec=X.guidRead(j.inv,j.guid)
			slot=rec and buffer.readu32(rec,0x24) or 0
			if slot==0 or slot==0xA1212100 or slot~=j.slot then
				X.equipFailed(j,"recorded source slot unavailable or changed"); return
			end
		end
		local ok,res=call("INVENTORY::_INVENTORY_EQUIP_ITEM_WITH_GUID","i32,buf,b,u32->i32",j.inv,j.guid,true,slot)
		log("Equip: inventory fallback slot="..string.format("%08X",slot).." result="..tostring(ok and res).." "..j.label)
		if not ok or type(res)~="number" or res%256==0 then
			if slot==0 and j.slot~=0 and j.slot~=0xA1212100 then
				j.phase="lockerSlot"; j.wait=0.7
			else
				j.phase="lockerVerify"; j.wait=1
			end
			return
		end
		j.sent=true; j.phase="stream"; j.wait=0.3; j.streamElapsed=j.elapsed
	elseif j.phase=="lockerVerify" then
		if carried then j.phase="hash"; j.wait=0
		else X.equipFailed(j,"direct GUID draw and inventory fallback did not equip") end
	elseif j.phase=="stream" then
		if carried or j.elapsed-j.streamElapsed>=1.5 then
			j.phase=(carried and j.toggledStored) and "draw" or "guidDraw"; j.wait=0
		end
	elseif j.phase=="draw" then
		if X.validWeaponGuid(j) then
			if X.rawWielded~=j.hash and X.rawCurrent~=j.hash then X.guidToggle(j,"post-inventory") end
			j.phase="guidDraw"; j.wait=0.6
		else j.phase="hash" end
	elseif j.phase=="guidDraw" then
		if X.validWeaponGuid(j) then X.guidDraw(j,0,"post-inventory") end
		j.phase="hash"; j.wait=0.6
	elseif j.phase=="hash" then
		local mode=j.triedZero and 4 or 0
		local target=j.hash
		if j.wasStored and mode==4 and j.weaponType and X.weaponObject(j) then target=j.weaponType end
		call("WEAPON::SET_CURRENT_PED_WEAPON","h,u32,b,i32,b,b,i32->",player,target,true,0,false,false,mode)
		j.sent=true; j.triedZero=true
		j.phase=mode==0 and "hash" or "verify"; j.wait=0.55
		log("Equip: hash mode "..mode.." request "..j.label.." hash="..string.format("%08X",target))
	end
end
local function chooseWeapon(item,preferred)
	if not safe or not weaponsReady or X.equipJob then notify("Weapon controls unavailable"); return end
	local has,carried=X.owned(item.hash)
	if not has then notify("Weapon no longer owned"); return end
	local ok,hp=call("ENTITY::GET_ENTITY_HEALTH","h->i32",player)
	X.equipJob={hash=item.hash,label=item.label,preferred=preferred,ped=player,character=currentCharacter,
		gen=packGen,hp=ok and hp or nil,wasStored=not carried,phase="start",elapsed=0,wait=0.08,confirmed=0}
	notify("Equipping "..item.label.."...")
end
local function holster()
	local ok=call("WEAPON::SET_CURRENT_PED_WEAPON","h,u32,b,i32,b,b,i32->",player,unarmed,true,0,false,false,0)
	if ok then notify("Holster requested") else notify("Holster not supported") end
	return ok
end
local function selected()
	if focus=="gear" then
		local slot=Model.slots[gearCursor]
		return slot and Model.slotItem(state,slot.id),slot
	end
	return visible[cursor],nil
end
local preferredWeaponSlot=nil
function X.openStockStorage()
	nativePass=30; close()
	scanClock=1
	notify("Stock locker/trunk enabled for 30s; interact normally. B returns.")
end
function X.trunkRows()
	if X.trunkCache and (X.trunkWait or 0)>0 then return table.clone(X.trunkCache) end
	X.trunkWait=1
	local rows={{type="locker",kind="pack",id="stock_locker",label="Open stock locker / trunk"}}
	for _,w in pairs(state.weapons) do if w.stored then table.insert(rows,w) end end
	X.trunkCache=rows
	X.trunkStatus="Go to a weapon locker or your last vehicle"
	local ok,veh=call("PLAYER::GET_PLAYERS_LAST_VEHICLE","->h")
	if not ok or not validHandle(veh) or not updateLocation() then return rows end
	local oe,exists=call("ENTITY::DOES_ENTITY_EXIST","h->b",veh)
	if not oe or exists~=true then return rows end
	local oc,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",veh,true)
	if not oc or not Backpack.validPosition(x,y,z) or (px-x)^2+(py-y)^2+(pz-z)^2>64 then return rows end
	local oi,id=call("INVENTORY::_INVENTORY_GET_INVENTORY_ID_FROM_VEHICLE","h->i32",veh)
	if not oi or type(id)~="number" or id==0 or id==-1 then X.trunkStatus="Vehicle inventory unavailable"; return rows end
	X.trunkStatus="Nearby vehicle storage | select to use stock swap"
	for h,item in pairs(weaponMap) do
		local oq,n=call("INVENTORY::_INVENTORY_GET_ITEM_QUANTITY_WITH_ITEMID","i32,u32,b->u64",id,h,false)
		if not oq then X.trunkStatus="Vehicle inventory query unavailable"; return rows end
		if type(n)=="string" then n=tonumber(n) end
		if type(n)~="number" or n<0 or n>1000 or n~=math.floor(n) then X.trunkStatus="Vehicle inventory read not confirmed"; return rows end
		if n>=1 and n<=100 then
			table.insert(rows,{type="locker",kind=item.kind,id="trunk_"..h,hash=h,label=item.label or (Model.weaponLabels[item.category] or Model.labels[item.kind] or "Weapon").." "..string.format("%04X",h%65536),count=n})
		end
	end
	if #rows==1 then X.trunkStatus="No catalog-matched stored weapons reported; stock UI available" end
	return rows
end
function X.itemEnabled(it)
	if not it then return false end
	local t=it.type
	if t=="weapon" then return cfg.weapons end
	if t=="weaponloot" then return cfg.weapons and cfg.backpack end
	if t=="equipment" then return cfg.clothing and cfg.shop end
	if t=="clothing" then return cfg.clothing end
	if t=="locker" then return cfg.locker end
	if t=="cash" or t=="cashdrop" then return cfg.backpack end
	if t=="worldpickup" then return cfg.pickup end
	if t=="gunshop" then return cfg.shop and cfg.weapons end
	if t=="ammoshop" then return cfg.shop and cfg.weapons and cfg.backpack end
	if t=="shop" or t=="packupgrade" then return cfg.shop and cfg.backpack end
	if t=="native" then return cfg.medical end
	if t=="ammo" or t=="supply" or t=="ground" then return cfg.backpack end
	return true
end
local function act(remove)
	local item,slot=selected()
    if slot and slot.id=="nvg" then
        if remove then X.gear:off()
        elseif not cfg.clothing then notify("Clothing is disabled")
        elseif not X.gear.owned.nvg and cfg.shop then
            if X.activateMenu("shop",false) then X.store.query="NVG";X.store.index=1;X.store:refresh() end
        else X.gear:toggle() end
        return
    end
    if slot and not item and cfg.clothing and gearCursor>6 then
        filterIndex=table.find(filters,(slot.kind=="armor" or slot.kind=="helmet") and "Armor" or "Clothing") or 1
        focus="bag";cursor=1;dirty=true;return
    end
    if item and not X.itemEnabled(item) then notify("Feature disabled in FieldKit settings"); return end
	if not item then
		if cfg.weapons and slot and (slot.kind=="long" or slot.kind=="side" or slot.kind=="melee" or slot.kind=="throw") then
			preferredWeaponSlot=slot.id
			focus="bag"; filterIndex=table.find(filters,"Weapons") or 1; cursor=1; page=1; dirty=true
			notify("Pick a compatible weapon for "..slot.label)
		else notify("Choose an item in the backpack") end
		return
	end
	if item.type=="cash" then if remove then X.cashDrop(math.min(100,item.count)) else notify("Context menu: choose cash amount to drop") end
	elseif item.type=="cashdrop" then if not remove then X.cashPickup(item) end
	elseif item.type=="weaponloot" then if not remove and readyForPackAction() and updateLocation() then X.weaponLoot:pickup(item.hash,px,py,pz) end
	elseif item.type=="gunshop" then if not remove then X.buyWeapon(item) end
	elseif item.type=="ammoshop" then if not remove then X.buyAmmo(item) end
	elseif item.type=="packupgrade" then if not remove then X.upgradePack() end
	elseif item.type=="worldpickup" then if not remove then X.pickWorld(item) end
	elseif item.type=="locker" then
		if not remove then X.openStockStorage() end
	elseif item.type=="ammo" then
		if remove then X.dropAmmo(item,false) else beginAmmo(item.hash,false) end
	elseif item.type=="supply" then
		if filters[filterIndex]=="Trade" and not remove then X.sell(item) else useSupply(item.id,remove) end
	elseif item.type=="native" then
		if remove then notify("Stock game item: drop unavailable; item unchanged") else nativeUse(item) end
	elseif item.type=="ground" then
		if not remove then pickup(item) end
	elseif item.type=="shop" then
		if not remove then buySupply(item.id) end
	elseif item.type=="weapon" then
		if remove then
			local id=slot and slot.id or Model.isAssigned(state,item.hash)
			if not id then notify("Weapon is already unassigned"); return end
			if state.active==item.hash and not holster() then return end
			Model.clearSlot(state,id); dirty=true; notify("Slot cleared; weapon stays in game inventory")
		else
			if preferredWeaponSlot then
				local want=Model.findSlot(preferredWeaponSlot)
				if not want or want.kind~=item.kind then notify("Weapon does not fit selected slot"); return end
			end
			local wanted=preferredWeaponSlot or (slot and slot.id)
			preferredWeaponSlot=nil
			chooseWeapon(item,wanted)
		end
	else
		local worn=Model.isWorn(state,item)
		if remove or worn then startOutfit(item,true)
		else startOutfit(item,false) end
	end
end
local function rebuild()
	dirty=false
	for _,c in pairs(removedClothes) do
		if not state.clothes[c.hash] then state.clothes[c.hash]=c end
	end
	X.gear:merge(state,resolveClothing)
    local f=filters[filterIndex] or "All"
    focus=f=="Loadout" and "gear" or "bag"
    if focus=="gear" then preferredWeaponSlot=nil;visible={};return end
	if f~="Weapons" then preferredWeaponSlot=nil end
    if X.filterName~=f then X.filterFault=nil;X.filterName=f end
	local favOnly=f=="Favorites"
	if favOnly then f="All" end
	visible=f=="Locker" and X.trunkRows() or (f=="Pack" or f=="Medical" or f=="Nearby" or f=="Trade") and {} or Model.items(state,f)
	if f=="All" or f=="Pack" or f=="Medical" or f=="Nearby" or f=="Trade" then
		local ok,rows=pcall(supplyRows,f)
		if ok and type(rows)=="table" then
			for _,item in ipairs(rows) do
				if type(item)=="table" and type(item.type)=="string" then
					if type(item.label)~="string" or item.label=="" then item.label="Item "..tostring(item.id or item.hash or "?") end
					table.insert(visible,item)
				end
			end
			X.filterFault=nil
		else
			local message=f..": "..tostring(rows)
			if X.filterFault~=message then log("Inventory filter temporarily unavailable: "..message);notify("Inventory filter unavailable; other tabs remain active") end
			X.filterFault=message
		end
	end
	local enabledItems={}
	for _,it in ipairs(visible) do if X.itemEnabled(it) and (not preferredWeaponSlot or Model.findSlot(preferredWeaponSlot).kind==it.kind) then table.insert(enabledItems,it) end end
	visible=enabledItems
	if favOnly or X.searchText~="" then
		local filtered={}
		local q=string.lower(X.searchText)
		for _,it in ipairs(visible) do
			if (not favOnly or X.isFavorite(it)) and (q=="" or string.find(string.lower(it.label),q,1,true) or (it.type=="weapon" and string.find(string.lower(X.gear.names[tostring(it.hash)] or ""),q,1,true))) then
				table.insert(filtered,it)
			end
		end
		visible=filtered
	end
	if X.sortMode~=1 then
		table.sort(visible,function(a,b)
			if X.sortMode==3 and a.kind~=b.kind then return tostring(a.kind)<tostring(b.kind) end
			if a.label~=b.label then return a.label:lower()<b.label:lower() end
			return (X.itemKey(a) or "")<(X.itemKey(b) or "")
		end)
	end
	local max=math.max(1,#visible)
	cursor=math.clamp(cursor,1,max)
	page=math.floor((cursor-1)/BAG_SIZE)+1
	gearCursor=math.clamp(gearCursor,1,#Model.slots)
	gearPage=math.floor((gearCursor-1)/GEAR_SIZE)+1
end
local function key(k)
	X.edgeKeys=X.edgeKeys or {}
	if X.edgeKeys[k]==nil then X.edgeKeys[k]=vise.input.just_pressed(k)==true end
	return X.edgeKeys[k]
end
local function pad(k)
	if not vise.input.pad_just_pressed then return false end
	X.edgePads=X.edgePads or {}; if X.edgePads[k]==nil then X.edgePads[k]=vise.input.pad_just_pressed(k)==true end; return X.edgePads[k]
end
local function down(k)
	return vise.input.pad_is_down and vise.input.pad_is_down(k) or false
end
local function on(k,p) return key(k) or pad(p) end
function X.sampleHotkeys()
	X.hotHeld=X.hotHeld or {};X.hotEvents={}
	local function heldKey(k)
		return k and k~="NONE" and ((vise.input.is_down and vise.input.is_down(k)==true) or key(k))
	end
	local function heldPad(p)
		return down(p)==true or pad(p)
	end
	for _,id in ipairs({"settings","inventory","partyMenu"}) do
		local k,p=cfg.bindKeys[id],cfg.bindPads[id]
		local pressed=heldKey(k) or (id=="settings" and heldKey("F6"))
		if id=="inventory" and (p=="LB+Y" or p=="RB+Y") then
			pressed=pressed or (heldPad("Y") and (heldPad("LB") or heldPad("RB")))
		elseif p and p~="NONE" then
			local a,b=p:match("^(%w+)%+([%w_]+)$")
			if a then pressed=pressed or (heldPad(a) and heldPad(b))
			else pressed=pressed or (heldPad(p) and (p=="LB" or p=="RB" or not (heldPad("LB") or heldPad("RB")))) end
		end
		X.hotEvents[id]=pressed==true and not X.hotHeld[id]
		X.hotHeld[id]=pressed==true
	end
end
function X.bind(id)
	if X.hotEvents and (id=="inventory" or id=="settings" or id=="partyMenu") then return X.hotEvents[id] end
	local k=cfg.bindKeys[id]
	local p=cfg.bindPads[id]
	return (k and k~="NONE" and key(k)) or Settings.padMatch(p,pad,down)
end
function X.bindHeld(id)
	local k=cfg.bindKeys[id]
	local p=cfg.bindPads[id]
	return (k and k~="NONE" and vise.input.is_down and vise.input.is_down(k)) or Settings.padMatch(p,down,down)
end
function X.bindName(id)
	local p=id=="inventory" and (cfg.bindPads[id]=="LB+Y" or cfg.bindPads[id]=="RB+Y") and "L1 or R1 + Triangle" or cfg.bindPads[id]
	if id=="partyMenu" and p=="RB+DPAD_DOWN" then p="R1 + D-pad Down" end
	return tostring(cfg.bindKeys[id] or "NONE").." / "..tostring(p or "NONE")
end
function X.keyboardHeld(id)
	local k=cfg.bindKeys[id]
	return k and k~="NONE" and vise.input.is_down and vise.input.is_down(k)
end
function X.padFlight(id)
	local p=cfg.bindPads[id]
	if (p=="RT" or p=="LT") and vise.input.pad_axis then return math.clamp(vise.input.pad_axis(p) or 0,0,1) end
	return Settings.padMatch(p,down,down) and 1 or 0
end
local function openContext()
	local item=selected()
	if not item or not X.itemEnabled(item) then return end
	local options
	if item.type=="weapon" then
        options={"Rename","Upgrade","Cancel"}
        if focus=="gear" then table.insert(options,1,"Swap") end
    elseif item.type=="clothing" and focus=="gear" then
        options={"Swap","Remove garment","Cancel"}
    elseif item.type=="weaponloot" and not item.pending and not item.stashed then
		options={"Collect for trade","Cancel"}
	elseif item.type=="cash" then
		options={"Custom amount","Drop $10","Drop $100","Drop $1000","Drop half","Drop all","Cancel"}
	elseif item.type=="supply" and Backpack.byId[item.id] and (Backpack.byId[item.id].sell or 0)>0 then
		options={"Sell to selected NPC","Drop one","Drop stack","Cancel"}
	elseif item.type=="supply" then
		options={"Consume","Drop one","Drop stack","Cancel"}
	elseif item.type=="ammo" then
		options={"Withdraw 15 rounds","Withdraw available rounds","Store 15 live rounds","Drop 15 rounds","Drop all stored rounds","Cancel"}
	elseif item.type=="native" then
		options={"Consume via stock wheel","Drop (unsupported)","Cancel"}
	elseif item.type=="ground" then
		options={"Pick up","Cancel"}
	else return end
	context={item=table.clone(item),options=options,index=1,amount=math.min(item.type=="cash" and item.count or 1,100)}
end
local function confirmContext()
	if not context or not X.itemEnabled(context.item or selected()) then context=nil; return end
	local c=context
	if not c then return end
	context=nil
	local action=c.options[c.index]
	if action=="Swap" then
        local slot=Model.slots[gearCursor]
        if c.item.type=="weapon" then preferredWeaponSlot=slot.id end
        filterIndex=table.find(filters,c.item.type=="weapon" and "Weapons" or (slot.kind=="helmet" or slot.kind=="armor") and "Armor" or "Clothing") or 1
        X.searchText="";focus="bag";cursor=1;dirty=true
    elseif action=="Remove garment" then startOutfit(c.item,true)
    elseif action=="Rename" then
        X.gear.edit={id=tostring(c.item.hash),text="",i=1,letter="A"}
    elseif action=="Upgrade" then
        if not X.isGun(c.item) or c.item.stored then notify("Equip a firearm first");return end
        if X.activateMenu("weaponupgrades",false) then
            X.upgradeWeapon=c.item;X.withUpgradeLab(false);X.refreshWorkshopPicker(X.upgradePicker,c.item)
        end
    elseif action=="Collect for trade" then if readyForPackAction() and updateLocation() then X.weaponLoot:stash(c.item.hash,px,py,pz) end
	elseif action=="Custom amount" then X.cashDrop(c.amount or 1)
	elseif action=="Drop $10" then X.cashDrop(10)
	elseif action=="Drop $100" then X.cashDrop(100)
	elseif action=="Drop $1000" then X.cashDrop(1000)
	elseif action=="Drop half" then X.cashDrop(math.floor(c.item.count/2))
	elseif action=="Drop all" then X.cashDrop(c.item.count)
	elseif action=="Sell to selected NPC" then X.sell(c.item)
	elseif action=="Consume" then useSupply(c.item.id,false)
	elseif action=="Drop one" then useSupply(c.item.id,true)
	elseif action=="Drop stack" then dropStack(c.item)
	elseif action=="Withdraw 15 rounds" then beginAmmo(c.item.hash,false)
	elseif action=="Withdraw available rounds" then beginAmmo(c.item.hash,false,Backpack.maxTransfer)
	elseif action=="Store 15 live rounds" then beginAmmo(c.item.hash,true)
	elseif action=="Drop 15 rounds" then X.dropAmmo(c.item,false)
	elseif action=="Drop all stored rounds" then X.dropAmmo(c.item,true)
	elseif action=="Pick up" then pickup(c.item)
	elseif action=="Consume via stock wheel" then nativeUse(c.item)
	elseif action=="Drop (unsupported)" then notify("Stock game item: drop unavailable; item unchanged") end
end
local function move(dx,dy)
    if focus=="gear" then gearCursor=X.mid.move(gearCursor,dx,dy)
    else cursor=math.clamp(cursor+dx+dy*X.BAG_COLS,1,math.max(1,#visible)) end
    rebuild()
end
local blockNames={"INPUT_GAME_MENU_UP","INPUT_GAME_MENU_DOWN","INPUT_GAME_MENU_LEFT","INPUT_GAME_MENU_RIGHT",
 "INPUT_GAME_MENU_ACCEPT","INPUT_GAME_MENU_CANCEL","INPUT_GAME_MENU_OPTION","INPUT_FRONTEND_UP","INPUT_FRONTEND_DOWN",
 "INPUT_FRONTEND_LEFT","INPUT_FRONTEND_RIGHT","INPUT_FRONTEND_ACCEPT","INPUT_FRONTEND_CANCEL","INPUT_FRONTEND_X","INPUT_FRONTEND_Y",
 "INPUT_ATTACK","INPUT_AIM","INPUT_RELOAD","INPUT_MELEE_ATTACK_LIGHT","INPUT_MELEE_ATTACK_HEAVY","INPUT_OPEN_WHEEL_MENU",
 "INPUT_MOVE_LR","INPUT_MOVE_UD","INPUT_SPRINT","INPUT_JUMP","INPUT_ENTER","INPUT_DUCK","INPUT_COVER","INPUT_CONTEXT","INPUT_PHONE"}
local wheelHash=vise.joaat("INPUT_OPEN_WHEEL_MENU")
local blockHashes={}
for _,s in ipairs(blockNames) do table.insert(blockHashes,vise.joaat(s)) end
local function block(hash)
	local ok0=call("PAD::DISABLE_CONTROL_ACTION","i32,u32,b->",0,hash,true)
	local ok2=call("PAD::DISABLE_CONTROL_ACTION","i32,u32,b->",2,hash,true)
	return ok0 and ok2
end
function X.missionState()
	if hasMissionProbe then
		local ok,m=pcall(vise.story.is_mission_active)
		if ok and type(m)=="boolean" then return m end
	end
	if vise.gameui and vise.gameui.mission_flag then
		local ok,m=pcall(vise.gameui.mission_flag)
		if ok and type(m)=="boolean" then return m end
	end
	return nil
end
local function checkSafe()
	X.pursuitOnly=false
	if not player or not UI.available() then status="Player or overlay unavailable"; return false end
	local ok,dead=call("ENTITY::IS_ENTITY_DEAD","h->b",player)
	if not ok or dead then status="Player not available"; return false end
	local okV,inVeh=call("PED::IS_PED_IN_ANY_VEHICLE","h,b,b,b->b",player,false,false,false)
	if not okV or inVeh then status="Get out of the vehicle to use inventory"; return false end
	local okF,faded=call("CAMERA::IS_SCREEN_FADED_IN","->b")
	if not okF or not faded then status="Waiting for game screen"; return false end
	if cfg.freeRoam then
		local m=X.missionState()
		if m~=false then
			local okWanted,wanted=call("PLAYER::GET_PLAYER_WANTED_LEVEL","i32->i32",0)
			if cfg.combatInventory and okWanted and type(wanted)=="number" and wanted>0 then
				X.pursuitOnly=true
			else status=m==true and "Inventory paused in a mission" or "Mission state unknown - check Free roam only";return false end
		end
	end
	return true
end
local function labRebuild()
	if labPage==3 then
		labRows={}
		for _,row in ipairs(X.settingDefs) do
			table.insert(labRows,{label=row[2],detail=row[3],value=cfg[row[1]] and "ON" or "OFF",stat=""})
		end
		return
	end
	if labPage==2 then
		local w=packReady and pack and pack.weaponPrefs or Backpack.new().weaponPrefs
		local paid=packReady and pack and pack.paid or Backpack.new().paid
		labRows={
			{label="Explosive ammo",detail="Impact explosions",value=w.explosive and "ON" or "OFF",stat=X.priceText(Backpack.price("explosive",paid.explosive,true))},
			{label="Weapon damage",detail="Global damage x"..Combat.damage[w.damage+1],value="LV "..w.damage,stat=w.damage==3 and "MAX" or X.priceText(Backpack.price("damage",paid.damage,w.damage+1))},
			{label="Rocket blast +",detail="Amplifies explosive impacts",value="LV "..w.rocket,stat=w.rocket==3 and "MAX" or X.priceText(Backpack.price("rocket",paid.rocket,w.rocket+1))},
			{label="Invisibility",detail="Hide player + NPC ignore",value=combat.wantGhost and "ON" or "OFF",stat=X.priceText(Backpack.price("ghost",paid.ghost,true))},
			{label="Storm lightning",detail="Strike + impact shock",value=w.lightning and "ON" or "OFF",stat=X.priceText(Backpack.price("lightning",paid.lightning,true))},
			{label="Incendiary ammo",detail="Ignite impact + entity",value=w.fire and "ON" or "OFF",stat=X.priceText(Backpack.price("fire",paid.fire,true))},
			{label="Force push",detail="Launch hit physics objects",value=(pack and pack.force) and "ON" or "OFF",stat=(pack and pack.forcePaid) and "OWNED" or "$9000"},
		}
		return
	elseif labPage==4 then
		labRows={}; local w=X.workshopTarget(); local h=w and w.hash; local r=pack and h and Backpack.rank(pack,h) or {0,0,0,0}
		for i,name in ipairs({"Damage","Fire rate","Accuracy","Range"}) do
			local enabled=i==1 or i==3 or i==4 and pack and (pack.weaponPrefs.explosive or pack.weaponPrefs.fire or pack.weaponPrefs.lightning or pack.angelic[h] or pack.force)
			local detail=i==1 and "Native damage modifier" or i==3 and "Native inaccuracy modifier" or i==4 and "Power ray reach only" or "No verified native setter"
			local price=r[i]>=20 and "MAX" or r[i]<(r[i+4] or 0) and "OWNED" or ("$"..(250+250*(r[i]+1)))
			table.insert(labRows,{label=name,detail=w and detail or "Select an owned firearm",value=w and ("+"..r[i]) or "--",stat=enabled and w and price or "LOCKED",enabled=enabled and w~=nil,weaponHash=h})
		end
		for _,name in ipairs({"Clip","Scope","Suppressor","Grip","Flashlight"}) do table.insert(labRows,{label=name,detail="Stock gun shop required",value="LOCKED",stat=""}) end
		local l=Backpack.weaponLevel(pack,h);local tier=h and pack and Backpack.rarity(pack,h) or "STOCK"
		local path=X.ascensionPath()
		local angel=path=="Angelic"
		local cost=Backpack.market.cost
		local bal=pack and (angel and pack.grace or pack.blessings) or 0
		local done=pack and (pack.angelic[h] or pack.demonic[h])
		table.insert(labRows,{kind="ascend",path=path,weaponHash=h,label=(done and tier or path or "Profile").." ascension",
			detail=done and "Permanent" or path and (tier.." > "..path.." / "..bal.." "..(angel and "Grace" or "Blessings").." / "..cost.." required") or "Requires Professional or Irredeemable",
			value=done and "ASCENDED" or (not path or bal<cost) and "LOCKED" or X.ascendConfirm==h and "RIGHT AGAIN TO CONFIRM" or "RIGHT TO REVIEW",
			stat=done and tier or not path and "PROFILE" or bal>=cost and ("After: "..(bal-cost)) or ("Need "..(cost-bal))})
		table.insert(labRows,{kind="weaponlevel",label="Weapon level",detail=w and X.Equipment.next("weapon",l.level) or "Select an owned firearm",value=w and ("LV "..l.level.." / 10000") or "--",stat=w and (tier.." | "..(l.level>=10000 and "MAX" or X.priceText(Backpack.price("armor",l.paid,l.level+1)))) or "LOCKED",weaponHash=h})
		return
	elseif labPage==5 or labPage==6 then
		labRows={}
		for _,d in ipairs(Backpack.supplies) do
			if (labPage==5 and d.kind=="drug") or (labPage==6 and d.kind=="valuable") then
				table.insert(labRows,{label=d.label,detail="FieldKit trade goods",value="$"..X.talentPrice(d),stat="OWN "..(pack and pack.supplies[d.id] or 0),id=d.id})
			end
		end
		return
	end
	labRows={}
	for _,slot in ipairs(Powers.slots) do
		local item=nil
		item=X.labClothingTargets and X.labClothingTargets[slot.kind] or nil
		if not item and outfitReady then
			for _,w in ipairs(state.worn) do
				if w.kind==slot.kind and w.type=="clothing" then item=w;break end
			end
		end
		local u=packReady and Powers.upgrade(pack,item) or nil
		table.insert(labRows,{kind=slot.kind,label=slot.label,item=item,worn=X.garmentWorn(item),level=u and u.level or 0,flight=u and u.flight or false})
	end
end
local function labApply(delta,toggle)
	if labPage==3 then
		local row=X.settingDefs[labIndex]
		if row and (toggle or delta~=0) then setSetting(row[1],not cfg[row[1]]) end
		return
	end
	if not cfg.enabled or not safe then notify("Enable inventory and enter safe free roam first"); return end
	if labPage==4 then
		if not cfg.workshop or not readyForPackAction() then return end
		local target=X.workshopTarget(); local row=labRows[labIndex]
		if not target or not row or (labIndex<=4 and target.hash~=row.weaponHash) then notify("Choose an owned firearm; no cash charged"); return end
		if row.kind=="ascend" then
			if target.hash~=row.weaponHash or delta~=1 then X.ascendConfirm=nil;return end
			local path=X.ascensionPath()
			if not path or path~=row.path or (X.ascendConfirm and X.confirmPath~=path) then X.ascendConfirm=nil;notify("Check criminal profile and review again");return end
			X.confirmPath=path
			local n=Backpack.ascend(pack,target.hash,path)
			if not n then notify("Already ascended or insufficient currency");return end
			if X.ascendConfirm~=target.hash then X.ascendConfirm=target.hash;notify("Right again to spend "..Backpack.market.cost..(path=="Angelic" and " Grace" or " Blessings"));return end
			X.ascendConfirm=nil;notify(commitPack(n) and (path.." ascension complete") or "Save refused. No currency spent");return
		end
		if row.kind=="weaponlevel" then
			if delta~=0 and target.hash==row.weaponHash then local n,price=Backpack.setWeaponLevel(pack,target.hash,delta);if n then X.purchaseUpgrade(n,price,"Weapon level - "..target.label) end end;return
		end
		if not row.enabled or labIndex>4 then notify("Native stat/attachment not available; no cash charged"); return end
		if delta~=0 then local next,price=Backpack.workshop(pack,target.hash,labIndex,delta); if next then X.purchaseUpgrade(next,price,row.label.." - "..target.label) end end
		return
	elseif labPage==5 or labPage==6 then
		if not cfg.dealers then notify("Dealers disabled"); return end
		if toggle and labRows[labIndex] then buySupply(labRows[labIndex].id) end
		return
	elseif labPage==2 then
		if not cfg.combat or not readyForPackAction() then return end
		if labIndex==4 then
			if not toggle then return end
			if not pack.paid.ghost and not X.purchaseUpgrade(Backpack.unlockPerk(pack,"ghost"),Backpack.price("ghost",false,true),"Invisibility") then return end
			combat:toggleGhost(); return
		elseif labIndex==7 then
			if toggle or delta~=0 then local next=Backpack.copy(pack); next.force=not next.force; local charge=next.force and not next.forcePaid and 9000 or 0; next.forcePaid=next.forcePaid or next.force; X.purchaseUpgrade(next,charge,"Force push"); combat.suspended=false end
			return
		end
		local w=table.clone(pack.weaponPrefs)
		local k=({"explosive","damage","rocket","ghost","lightning","fire"})[labIndex]
		if not k then return end
		local old=w[k]
		if type(old)=="boolean" then if toggle or delta~=0 then w[k]=not old end
		elseif delta~=0 then w[k]=math.clamp(old+delta,0,3) end
		if w[k]==old then return end
		local updated=Backpack.setWeaponPrefs(pack,w.explosive,w.damage,w.rocket,w.lightning,w.fire)
		if X.purchaseUpgrade(updated,Backpack.price(k,pack.paid[k],w[k]),labRows[labIndex].label) then combat.suspended=false end
		return
	end
	if not cfg.powers then notify("Clothing upgrades disabled in control center"); return end
	if not readyForPackAction() then return end
	local before=labRows[labIndex]
	if not before or not before.item then notify("Choose an owned garment first");return end
	local kit=before.item.kit
	refreshWorn();labRebuild()
	local row=labRows[labIndex]
	if not row or not row.item or row.item.kit~=kit or not X.garmentOwned(row.item) then notify("Garment ownership or selection changed; no cash charged");return end
	local level=math.clamp(row.level+delta,0,Backpack.upgradeCap(row.kind))
	local flight=row.flight
	if toggle then
		if row.kind~="feet" then return end
		flight=not flight
	end
	if level==row.level and flight==row.flight then return end
	local next=Backpack.setUpgrade(pack,row.item.kit,row.kind,level,flight)
	local paid=pack.paidKits[row.item.kit] or {level=0,flight=false}
	local price=Backpack.price(row.kind,paid.level,level)+Backpack.price("flight",paid.flight,flight)
	if X.purchaseUpgrade(next,price,row.label) then labRebuild() end
end
function X.withUpgradeLab(apply,delta,toggle)
	local oldPage,oldIndex,oldRows,oldWeapon=labPage,labIndex,labRows,X.labWeapon
	local oldClothing=X.labClothingTargets
	labPage=X.upgradeMode or 1;labIndex=X.upgradeIndex or 1;X.labWeapon=X.upgradeWeapon;X.labClothingTargets=X.upgradeClothingTargets
	local ok,err=pcall(function()
		labRebuild()
		if apply then labApply(delta,toggle);labRebuild() end
		X.upgradeRows=labRows;X.upgradeWeapon=X.labWeapon
	end)
	labPage,labIndex,labRows,X.labWeapon=oldPage,oldIndex,oldRows,oldWeapon
	X.labClothingTargets=oldClothing
	if not ok then X.upgradeRows={};log("Main Lab error: "..tostring(err));notify("Upgrade page unavailable; check VISE log") end
end
function X.openUpgradePage(tab)
	X.ascendConfirm=nil;X.codex=nil;X.upgradeIndex=1;X.upgradeMode=tab=="weaponupgrades" and 4 or 1
	X.upgradeWeapon=nil;X.upgradePicker=nil;X.upgradeClothingTargets={};X.upgradeClothingPicker=nil
	if tab=="weaponupgrades" then
		X.refreshWorkshopIdentity()
		local w=X.workshopLiveItem or X.liveWeapon
		if not w and X.isGun(X.selectedWeapon) then w=X.selectedWeapon end
		if X.isGun(w) then local owned,carried=X.owned(w.hash);if owned and (carried or (X.workshopLiveItem and X.workshopLiveItem.hash==w.hash)) then X.upgradeWeapon=w end end
		X.upgradePicker=X.workshopPicker(X.upgradeWeapon)
		X.refreshWorkshopPicker(X.upgradePicker,X.upgradeWeapon)
	else refreshWorn() end
	X.withUpgradeLab(false)
	if X.upgradeMode==1 then X.upgradeClothingPicker=X.refreshClothingPicker(nil,X.upgradeRows[1]) end
end
function X.upgradeInput()
	if not X.bind("right") and (X.bind("up") or X.bind("down") or X.bind("context") or X.bind("confirm")) then X.ascendConfirm=nil end
	if X.codex then
		local n=#X.Equipment[X.codex.kind]
		if X.bind("remove") or X.bind("context") then X.codex=nil
		elseif X.bind("right") then X.codex.first=n-249 elseif X.bind("left") then X.codex.first=1
		else local delta=X.bind("up") and -1 or X.bind("down") and 1 or X.bind("pageup") and -10 or X.bind("pagedown") and 10 or 0;X.codex.first=math.clamp(X.codex.first+delta,1,math.max(1,n-9)) end
		return
	end
	if X.bind("remove") and (X.upgradeMode==1 or X.upgradeMode==4) then
		local row=X.upgradeRows and X.upgradeRows[X.upgradeIndex]
		local item=X.upgradeMode==4 and X.upgradeWeapon or (row and row.kind=="armor" and row.item)
		local level=X.upgradeMode==4 and item and Backpack.weaponLevel(pack,item.hash).level or item and pack and Powers.upgrade(pack,item)
		if type(level)=="table" then level=level.level end
		X.codex={kind=X.upgradeMode==4 and "weapon" or "armor",level=level or 0,label=item and (item.label..(X.upgradeMode==4 and pack and (" / "..Backpack.rarity(pack,item.hash)) or "")) or "Select equipment to earn stacks",first=1};return
	end
	if X.upgradeMode~=1 and (X.localTabBind("prev") or X.localTabBind("next")) then
		X.ascendConfirm=nil;X.upgradeMode=X.upgradeMode==4 and 2 or 4;X.upgradeIndex=1
		if X.upgradePicker then X.upgradePicker.selecting=X.upgradeMode==4 and X.upgradeWeapon==nil end
		X.withUpgradeLab(false);return
	end
	X.withUpgradeLab(false)
	if X.upgradeMode==4 then
		X.upgradePicker=X.upgradePicker or X.workshopPicker(X.upgradeWeapon)
		local handled,chosen=X.workshopPickerInput(X.upgradePicker,X.upgradeWeapon)
		if handled then
			if chosen then X.upgradeWeapon=chosen;X.upgradeIndex=1;X.withUpgradeLab(false);X.refreshWorkshopPicker(X.upgradePicker,X.upgradeWeapon) end
			return
		end
	end
	local n=#(X.upgradeRows or {})+(X.upgradeMode==1 and 1 or 0)
	if n==0 then return end
	X.upgradeIndex=math.clamp(X.upgradeIndex or 1,1,n)
	if X.upgradeMode==1 then
		local row=X.upgradeRows[X.upgradeIndex]
		X.upgradeClothingPicker=X.refreshClothingPicker(X.upgradeClothingPicker,row)
		local handled,chosen=X.clothingPickerInput(X.upgradeClothingPicker,row)
		if handled then
			if chosen then
				X.upgradeClothingTargets[row.kind]=chosen
				X.withUpgradeLab(false);X.upgradeClothingPicker=X.refreshClothingPicker(X.upgradeClothingPicker,X.upgradeRows[X.upgradeIndex])
			end
			return
		end
	end
	if X.bind("up") then X.upgradeIndex=(X.upgradeIndex-2)%n+1
	elseif X.bind("down") then X.upgradeIndex=X.upgradeIndex%n+1
	else
		local delta=X.bind("right") and 1 or X.bind("left") and -1 or 0
		local toggle=X.bind("confirm")
		if X.upgradeRows[X.upgradeIndex] and (X.upgradeRows[X.upgradeIndex].kind=="armor" or X.upgradeRows[X.upgradeIndex].kind=="weaponlevel") then
			if X.bind("pageup") then delta=50 elseif X.bind("pagedown") then delta=-50 end
		end
		if delta~=0 or toggle then
			if X.upgradeMode==1 and X.upgradeIndex==n then
				if delta>0 or toggle then X.upgradePack() end
			else X.withUpgradeLab(true,delta,toggle) end
		end
	end
	if X.upgradeMode==1 then X.upgradeClothingPicker=X.refreshClothingPicker(X.upgradeClothingPicker,X.upgradeRows[X.upgradeIndex]) end
end
function X.notePhone(msg)
	if X.phoneReason~=msg then X.phoneReason=msg; log("Phone: "..msg) end
	labStatus=msg
end
function X.phoneMaintain(dt)
	local gui=vise.gameui
	local ph=gui and gui.phone
	phoneIsOpen=false; X.phoneSample=nil
	if not ph then X.notePhone("Phone API unavailable; F8 opens Lab"); return end
	if type(ph.is_open)=="function" then
		local ok,v=pcall(ph.is_open); phoneIsOpen=ok and v==true
	end
	if type(ph.screen_state)=="function" then
		local ok,v=pcall(ph.screen_state)
		if ok and type(v)=="table" then X.phoneSample=v; phoneIsOpen=phoneIsOpen or v.home_active==true end
	end
	if not cfg.showLab or not cfg.phoneTile then if labTile then unregisterLab() end; return end
	if not (ph.app_add and ph.app_poll and ph.overlay_set) then X.notePhone("Missing phone bridge; F8 opens Lab"); return end
	labRetry-=dt
	if not labTile and labRetry<=0 then
		labRetry=2
		local available=true
		if gui.available then local ok,v=pcall(gui.available); available=ok and v==true end
		if not available then X.notePhone("GameUI not ready; retrying"); return end
		if not labIcon and gui.picture_load then
			local ok,k,reason=pcall(gui.picture_load,"fieldkit_assets/fieldkit_lab.png","fieldkit_lab_06")
			if ok and type(k)=="string" then labIcon=k
			else X.notePhone("Custom icon unavailable ("..tostring(reason or k).."); trying stock icon") end
		end
		local ok,id,why=pcall(ph.app_add,"fieldkit_lab","FieldKit Lab",labIcon)
		if (not ok or type(id)~="number" or id<=0) and labIcon then
			ok,id,why=pcall(ph.app_add,"fieldkit_lab","FieldKit Lab",nil)
		end
		if ok and type(id)=="number" and id>0 then
			labTile=id; X.notePhone("Tile registered #"..id.."; reopen phone")
		else X.notePhone("Registration pending: "..tostring(why or id)) end
	end
end
function X.openLab(native)
	local w
	if safe then
		if phoneIsOpen then
			w=X.lastGun
			if not X.isGun(w) and X.isGun(X.selectedWeapon) then
				local owned,carried=X.owned(X.selectedWeapon.hash)
				if owned and carried then w=X.selectedWeapon end
			end
		else
			X.refreshWorkshopIdentity()
			if X.isGun(X.workshopLiveItem or X.liveWeapon) then w=X.workshopLiveItem or X.liveWeapon
			elseif not X.liveWeapon and X.isGun(X.selectedWeapon) then
				local owned,carried=X.owned(X.selectedWeapon.hash)
				if owned and carried then w=X.selectedWeapon end
			end
		end
		if not X.isGun(w) or not X.owned(w.hash) then w=nil end
	end
	close()
	X.ascendConfirm=nil;X.labWeapon=w;X.labPicker=X.workshopPicker(w);X.labClothingTargets={};X.labClothingPicker=nil
	if w then log("Workshop target: "..w.label.." ["..string.format("%08X",w.hash).."]") end
	labOpen=true; labNative=native; labIndex=1; labPage=cfg.enabled and safe and 1 or 3
	if safe and cfg.enabled then refreshWorn() end
	labRebuild()
end
function X.phoneService(dt)
	local openedNow=false
	local gui=vise.gameui
	local ph=gui and gui.phone
	local sample=X.phoneSample
	if labNative and labOpen then
		local lost=not phoneIsOpen
		if sample then
			lost=lost or sample.home_active~=true or
				(type(sample.overlay_token)=="number" and sample.overlay_token~=labTile) or
				(X.labGrid and (sample.home_fill_generation~=X.labGrid[1] or sample.home_clear_generation~=X.labGrid[2]))
		end
		if lost then labClose(); X.notePhone("Closed; phone returned to home") end
	end
	if labTile and ph and ph.app_poll then
		local ok,id,why=pcall(ph.app_poll,labTile)
		if ok and why=="not_found" then
			labClose(); labTile=nil; labRetry=0; X.notePhone("Registration lost; retrying")
		elseif ok and id==labTile then
			local busy=sample and (sample.home_active~=true or sample.home_fill_active==true or
				(sample.overlay_token and sample.overlay_token~=0 and sample.overlay_token~=labTile) or
				(sample.native_overlay_busy==true and sample.overlay_token~=labTile))
			if UI.available() and phoneIsOpen and not busy and not X.pauseOpen and not power.flight and not labOpen then
				local claimed,yes,reason=pcall(ph.overlay_set,labTile,true,"FieldKit Lab")
				if claimed and yes==true then
					X.labGrid=sample and {sample.home_fill_generation,sample.home_clear_generation} or nil
					X.openLab(true); X.notePhone("Lab open"); openedNow=true
				else
					pcall(ph.overlay_set,labTile,false); X.notePhone("Claim refused: "..tostring(reason or yes))
				end
			elseif not labNative then
				pcall(ph.overlay_set,labTile,false)
				X.notePhone(busy and "Another phone app is active" or "Launch refused; see F8 / overlay settings")
			end
		end
	end
	if labOpen and labNative and ph and ph.screen_rect then
		local ok,x,y,w,h=pcall(ph.screen_rect)
		if ok and type(x)=="number" and type(y)=="number" and type(w)=="number" and type(h)=="number"
			and x>=0 and y>=0 and w>0.03 and h>0.1 and x+w<=1.01 and y+h<=1.01 then labRect={x,y,w,h}
		else labRect=nil end
	end
	if X.bind("lab") and cfg.showLab and not X.pauseOpen then
		if labOpen then labClose()
		elseif UI.available() and not phoneIsOpen and not power.flight then X.openLab(false)
		else notify("Close phone or land before opening FieldKit Lab") end
		return
	end
	if not labOpen or openedNow then return end
	if not cfg.showLab then labClose(); return end
	if X.bind("back") or key("BACKSPACE") then
		if labPage==4 and X.labPicker and X.labPicker.selecting then X.labPicker.selecting=false;return end
		if labPage==1 and X.labClothingPicker and X.labClothingPicker.selecting then X.labClothingPicker.selecting=false;return end
		labClose(); return
	end
	if X.bind("prev") or pad("LB") then
		X.ascendConfirm=nil;labPage=(labPage-2)%6+1; labIndex=1;X.labClothingPicker=nil
		if X.labPicker then X.labPicker.selecting=labPage==4 and X.labWeapon==nil end
	elseif X.bind("next") or pad("RB") then
		X.ascendConfirm=nil;labPage=labPage%6+1; labIndex=1;X.labClothingPicker=nil
		if X.labPicker then X.labPicker.selecting=labPage==4 and X.labWeapon==nil end
	else
		if labPage==4 then
			X.labPicker=X.labPicker or X.workshopPicker(X.labWeapon)
			labRebuild()
			local handled,chosen=X.workshopPickerInput(X.labPicker,X.labWeapon)
			if handled then
				if chosen then X.labWeapon=chosen;labIndex=1;labRebuild();X.refreshWorkshopPicker(X.labPicker,X.labWeapon) end
				return
			end
		elseif labPage==1 then
			labRebuild()
			local row=labRows[labIndex]
			X.labClothingPicker=X.refreshClothingPicker(X.labClothingPicker,row)
			local handled,chosen=X.clothingPickerInput(X.labClothingPicker,row)
			if handled then
				if chosen then X.labClothingTargets[row.kind]=chosen;labRebuild();X.labClothingPicker=X.refreshClothingPicker(X.labClothingPicker,labRows[labIndex]) end
				return
			end
		end
		if X.bind("up") then labIndex=(labIndex-2)%math.max(1,#labRows)+1
	elseif X.bind("down") then labIndex=labIndex%math.max(1,#labRows)+1
	elseif labRows[labIndex] and (labRows[labIndex].kind=="armor" or labRows[labIndex].kind=="weaponlevel") and X.bind("pageup") then labApply(50,false)
	elseif labRows[labIndex] and (labRows[labIndex].kind=="armor" or labRows[labIndex].kind=="weaponlevel") and X.bind("pagedown") then labApply(-50,false)
	elseif X.bind("left") then labApply(-1,false)
	elseif X.bind("right") then labApply(1,false)
		elseif X.bind("confirm") then labApply(0,true) end
	end
	labRebuild()
	if labPage==4 then X.labPicker=X.labPicker or X.workshopPicker(X.labWeapon);X.refreshWorkshopPicker(X.labPicker,X.labWeapon) end
end
function X.event(name,payload)
	if vise.events and vise.events.emit then pcall(vise.events.emit,name,payload) end
end
function X.nativeSnapshot()
    local values={}
    for _,group in ipairs(Settings.groups) do
        for _,r in ipairs(group) do
            if Settings.nativeExcluded[r[1]] then continue end
            local v=cfg[r[1]]
            if type(v)=="boolean" then v=v and 1 or 0 elseif r[1]=="xpRate" or r[1]=="outbreakXP" then v=math.round(v*100) end
            table.insert(values,v)
        end
    end
    for _,a in ipairs(Settings.actions) do if a[1]~="partyMenu" then table.insert(values,table.find(Settings.keyOptions,cfg.bindKeys[a[1]]) or 1) end end
    for _,a in ipairs(Settings.actions) do if a[1]~="partyMenu" then table.insert(values,table.find(Settings.padOptions,cfg.bindPads[a[1]]) or 1) end end
    X.event("fieldkit.pause.snapshot",values)
end
function X.nativeEdit(payload)
    if type(payload)~="table" or type(payload[1])~="number" or type(payload[2])~="number" then return end
    local idx,val=payload[1],payload[2]
    if idx~=math.floor(idx) or val~=math.floor(val) then return end
    for _,g in ipairs(Settings.groups) do
        for _,r in ipairs(g) do
            if Settings.nativeExcluded[r[1]] then continue end
            idx-=1
            if idx==0 then
                if r[4] then
                    if r[1]=="xpRate" or r[1]=="outbreakXP" then val/=100 end
                    if val>=r[4] and val<=r[5] then cfg[r[1]]=math.clamp(math.round(val/r[6])*r[6],r[4],r[5]); X.Progress.configure(cfg.levelCap,cfg.xpRate); saveSettings() end
                elseif val==0 or val==1 then setSetting(r[1],val==1) end
                return
            end
        end
    end
    local nativeActionCount=#Settings.actions-1 -- appended Party shortcut is Luau only
    local device=idx<=nativeActionCount and "keyboard" or "controller"
    if device=="controller" then idx-=nativeActionCount end
    local a=idx>=1 and idx<=nativeActionCount and Settings.actions[idx] or nil
    local opts=device=="keyboard" and Settings.keyOptions or Settings.padOptions
    if a and opts[val] then
        local ok,why=Settings.setBind(cfg,a[1],device,opts[val])
        if ok then saveSettings() else notify(why) end
    end
end
if vise.events and vise.events.on then
    vise.events.on("fieldkit.pause.open",function() X.pausePending=true; X.pauseInstalled=true end)
    vise.events.on("fieldkit.pause.closed",function() X.pausePending=false; if X.screen.native then X.screen.native=false;close() end end)
    vise.events.on("fieldkit.pause.registered",function() X.pauseInstalled=true end)
    vise.events.on("fieldkit.pause.edit",X.nativeEdit)
end
function X.closePause()
    if X.pausePending and not X.screen.native then X.event("fieldkit.pause.close") end
    X.pausePending=false
    if X.pauseOpen then close() end
    X.capture=nil;X.settingsDirty=true
end
function X.openPause(native)
	if X.screen.native and native then return end
	if not native and open and packReady and pack and pack.pending then notify("Wait for ammunition transfer");return end
	labClose();power:reset();combat:reset(false)
	X.activateMenu("settings",native)
end
function X.localTabBind(id)
	local k=cfg.bindKeys[id];local p=cfg.bindPads[id]
	return (k and k~="NONE" and key(k))
		or (p~="LB" and p~="RB" and Settings.padMatch(p,pad,down))
		or ((p=="LB" or p=="RB") and pad(id=="prev" and "LT" or "RT"))
end
function X.menuDirect(id)
	local k,p=cfg.bindKeys[id],cfg.bindPads[id]
	if X.hotEvents and (id=="inventory" or id=="settings" or id=="partyMenu") then
		if k=="TAB" and key("TAB") then return false end
		if (p=="LB" or p=="RB") and pad(p) then return false end
		return X.hotEvents[id]
	end
	return (k and k~="NONE" and k~="TAB" and key(k))
		or (p~="LB" and p~="RB" and Settings.padMatch(p,pad,down))
end
function X.menuRequest()
	local modal=X.searching or context~=nil or X.talentUI.searching or X.capture~=nil
	local tab=key("TAB") or key(0x09)
	local reverse=tab and vise.input.is_down and (vise.input.is_down("SHIFT") or vise.input.is_down(0x10))
	local input={inventory=X.menuDirect("inventory"),character=X.menuDirect("character"),partyMenu=X.menuDirect("partyMenu"),
		previous=reverse or pad("LB"),next=(tab and not reverse) or pad("RB")}
	return X.screen:request(cfg,input,modal)
end
function X.blockMenu()
	for _,h in ipairs(blockHashes) do
		if not block(h) then close();notify("Input protection unavailable");return false end
	end
	return true
end
function X.pauseRows()
	if X.pausePage==9 then return X.FrUI.rows(cfg,X.fracture,pack) end
	if X.pausePage==8 then return Settings.groups[6] end
	if X.pausePage==7 then return Settings.groups[5] end
	if X.pausePage<=4 then return Settings.groups[X.pausePage] end
	return Settings.actions
end
function X.pauseService(dt)
	dt=math.max(dt,1/60)
	X.readyBeat+=dt
	if X.readyBeat>=0.5 and UI.available() and not nativeErrors.render then
		X.readyBeat=0; X.nativeSnapshot(); X.event("fieldkit.pause.ready")
	end
	if X.pausePending then
		X.pausePending=false
		if UI.available() and not nativeErrors.render then X.openPause(true)
		else X.event("fieldkit.pause.close") end
	elseif not X.capture and not X.searching and not X.talentUI.searching and X.bind("settings") then
		if X.pauseOpen then X.closePause();return true else X.openPause(false);if X.pauseOpen then return true end end
	end
	if not X.pauseOpen then return false end
	X.pauseBeat+=dt
	if X.pauseNative and X.pauseRendered and X.pauseBeat>=0.25 then X.pauseBeat=0; X.pauseRendered=false; X.event("fieldkit.pause.alive") end
	if not UI.available() or nativeErrors.render then X.closePause(); return true end
	X.pauseDebounce=math.max(0,X.pauseDebounce-dt)
	if X.pauseDebounce>0 then return true end
	if X.capture then
		if key("ESCAPE") then X.capture=nil; return true end
		local v=Settings.capture(X.capture.device,key,pad,down)
		if v then
			if X.capture.id=="partyMenu" and X.capture.device=="controller" and (v=="LB" or v=="RB") then return true end
			local ok,why=Settings.setBind(cfg,X.capture.id,X.capture.device,v)
			if ok then saveSettings(); X.capture=nil; X.pauseDebounce=0.18 else notify(why) end
		end
		return true
	end
	if X.hotHeld and X.hotHeld.partyMenu and not X.hotEvents.partyMenu then return true end
	if key("ESCAPE") or key("BACKSPACE") or pad("B") or X.bind("back") then X.closePause();return true end
	local target=X.menuRequest()
	if target and target~="settings" then
		X.pendingMenuTab=target;return false
	end
	local prevPage,nextPage
	if X.pauseNative then
		prevPage=on("Q","LB") or pad("LT");nextPage=on("E","RB") or pad("RT")
	else
		prevPage=key("Q") or X.localTabBind("prev");nextPage=key("E") or X.localTabBind("next")
	end
	if prevPage or nextPage then
		local step=prevPage and -1 or 1
		X.fracture.confirm=nil;X.pausePage=(X.pausePage-1+step)%#Settings.pages+1; X.pauseIndex=1; X.pauseFirst=1; return true
	end
	local rows=X.pauseRows()
	if on("UP","DPAD_UP") then X.fracture.confirm=nil; X.pauseIndex=(X.pauseIndex-2)%#rows+1
	elseif on("DOWN","DPAD_DOWN") then X.fracture.confirm=nil; X.pauseIndex=X.pauseIndex%#rows+1
	else
		local delta=on("LEFT","DPAD_LEFT") and -1 or on("RIGHT","DPAD_RIGHT") and 1 or 0
		local accept=on("ENTER","A")
		local row=rows[X.pauseIndex];if not row then X.pauseIndex=1;X.pauseFirst=1;return true end
		if X.pausePage<=4 or X.pausePage>=7 then
			if row[7] then return true
            elseif Settings.Fracture.actions[row[1]] then
                if accept then X.FrUI.action(row[1],cfg,X.fracture,pack,player,X.pauseNative,X.missionState()==false,notify,saveSettings);if row[1]=="frDefaults" and not X.fracture.confirm then X.pauseIndex=1;X.pauseFirst=1 end end
            elseif row[1]=="musicReset" or row[1]=="musicCal" or row[1]=="musicZone" or row[1]=="musicScore" then
				if accept then
					if row[1]=="musicReset" then Settings.musicDefaults(cfg);notify("Soundtrack defaults restored")
					elseif row[1]=="musicScore" then notify("No verified score-only mute in VISE 0.9.9")
					elseif X.pauseNative then notify("Use F6 during gameplay")
					elseif row[1]=="musicCal" then notify(X.music:calibrate(cfg,player))
					else notify(X.music:zone(cfg,player)) end
					saveSettings()
				end
			elseif row[4] then
				if delta~=0 then
					cfg[row[1]]=math.clamp(math.round((cfg[row[1]]+delta*row[6])/row[6])*row[6],row[4],row[5])
                    if row[1]=="frCategory" then X.pauseFirst=1;X.pauseIndex=1 end
					X.Progress.configure(cfg.levelCap,cfg.xpRate); saveSettings()
				end
			elseif delta~=0 or accept then setSetting(row[1],not cfg[row[1]]) end
		else
			local device=X.pausePage==5 and "keyboard" or "controller"
			if key("R") or pad("X") then
				cfg.bindKeys=Settings.defaults().bindKeys; cfg.bindPads=Settings.defaults().bindPads; saveSettings(); notify("Default keybinds restored")
			elseif accept then X.capture={id=row[1],device=device}; X.pauseDebounce=0.18
			elseif delta~=0 and Settings.cycleBind(cfg,row[1],device,delta) then saveSettings() end
		end
	end
	X.pauseFirst=math.clamp(X.pauseFirst,math.max(1,X.pauseIndex-7),X.pauseIndex)
	return true
end
local function powerInput()
	local function held(k) return vise.input.is_down and vise.input.is_down(k) or false end
	local function axis(k)
		if not vise.input.pad_axis then return 0 end
		local n=vise.input.pad_axis(k)
		return type(n)=="number" and math.clamp(n,-1,1) or 0
	end
	return {
		allowMove=not open and not labOpen and not phoneIsOpen,
		toggleFlight=cfg.flight and X.bind("flight"),
		jump=X.bind("ascend"),
		forward=math.clamp((X.bindHeld("forward") and 1 or 0)-(X.bindHeld("backward") and 1 or 0)+axis("LY"),-1,1),
		right=math.clamp((X.bindHeld("strafeRight") and 1 or 0)-(X.bindHeld("strafeLeft") and 1 or 0)+axis("LX"),-1,1),
		up=math.clamp((X.keyboardHeld("ascend") and 1 or 0)-(X.keyboardHeld("descend") and 1 or 0)+X.padFlight("ascend")-X.padFlight("descend"),-1,1),
		boost=X.bindHeld("boost"),
	}
end
local flightBlocks={}
for _,n in ipairs({"INPUT_MOVE_LR","INPUT_MOVE_UD","INPUT_ATTACK","INPUT_AIM","INPUT_JUMP","INPUT_SPRINT","INPUT_DUCK","INPUT_ENTER","INPUT_PHONE","INPUT_OPEN_WHEEL_MENU"}) do
	table.insert(flightBlocks,vise.joaat(n))
end
function X.inventoryMotionSafe()
	if not player then return false end
	for _,n in ipairs({"PED::IS_PED_SWIMMING","PED::IS_PED_FALLING","PED::IS_PED_CLIMBING"}) do
		local ok,v=call(n,"h->b",player)
		if not ok or v~=false then return false end
	end
	return true
end
function X.talentPurchase(id)
	local p=X.progress.ready and X.progress.data
	if not p or not p.talents then return end
	local s,why=X.Talent:purchase(p.talents,id,X.Progress.level(p.xp),X.talentModules())
	if not s then notify(why);return end
	if X.progress:saveTalent(s,false) then X.refreshTalents();dirty=true;notify(X.Talent.byId[id].name.." • Rank "..X.Talent:rank(s,id))
	else notify("Talent save refused; no points spent") end
end
function X.talentRespec()
	local p=X.progress.ready and X.progress.data
	if not p or not p.talents or (pack and pack.pending) then notify("Wait for pending inventory transaction");return end
	local t,why=X.Talent:respec(p.talents)
	if not t then notify(why);return end
	if not X.progress:backup() then notify("Backup refused; respec cancelled");return end
	local cost=X.Talent:respecPrice(p.talents);local receipt
	if cost>0 then receipt=X.debit(cost);if not receipt then return end end
	if not X.progress:saveTalent(t,false) then
		if receipt then notify(X.refund(receipt) and "Respec failed; funds refunded" or "Respec failed; refund unconfirmed") else notify("Respec save refused") end
		return
	end
	X.progress.effects:reset();power:reset();combat:reset(false);X.talentStandUntil=nil;X.refreshTalents();dirty=true
	notify("Talents reset; purchased points refunded. Owned items retained.")
end
function X.talentPrestige()
	local p=X.progress.ready and X.progress.data
	if not p or not p.talents or (pack and pack.pending) then return end
	local t,why=X.Talent:prestige(p.talents,X.Progress.level(p.xp))
	if not t then notify(why);return end
	if not X.progress:backup() then notify("Backup refused; prestige cancelled");return end
	if not X.progress:saveTalent(t,true) then notify("Prestige save refused");return end
	X.refreshTalents();notify("Prestige "..t.prestige.." • talents and inventory retained")
end
function X.partyInput()
	local roster=X.party.store:roster()
	local candidates={}
	for i,r in ipairs(X.RecruitCatalog) do candidates[#candidates+1]={tier=i,label=r.label} end
	for _,r in ipairs(X.party.candidates) do candidates[#candidates+1]=r end
	local focusRoster=X.partyFocus=="roster"
	local items=focusRoster and roster or candidates
	local field=focusRoster and "partyRosterIndex" or "partyNearbyIndex"
	X[field]=math.clamp(X[field] or 1,1,math.max(1,#items))
	if X.bind("left") or X.bind("right") then
		X.partyFocus=focusRoster and "nearby" or "roster";X.partyDismiss=nil
	elseif X.bind("up") then X[field]=math.max(1,X[field]-1);X.partyDismiss=nil
	elseif X.bind("down") then X[field]=math.min(math.max(1,#items),X[field]+1);X.partyDismiss=nil
	elseif X.bind("pageup") then X[field]=math.max(1,X[field]-8);X.partyDismiss=nil
	elseif X.bind("pagedown") then X[field]=math.min(math.max(1,#items),X[field]+8);X.partyDismiss=nil
	elseif X.bind("confirm") or key(0xBB) or key(0x6B) then
		X.partyDismiss=nil
		if focusRoster then local m=items[X[field]];if m then X.party:upgrade(m.id) end
		else
			local c=items[X[field]]
			if c and c.tier and c.tier==X.partyRenderedTier then X.party:purchase(c.tier)
			elseif c and c.h and c.h==X.partyRenderedCandidate then X.party:hire(c.h)
			else notify("Nearby civilians changed; select again") end
		end
	elseif focusRoster and X.bind("remove") then
		local m=items[X[field]]
		if m then
			if X.partyDismiss==m.id then X.party:dismiss(m.id);X.partyDismiss=nil
			else X.partyDismiss=m.id;notify("Press "..X.bindName("remove").." again to dismiss survivor #"..m.id) end
		end
	end
end
function X.characterService(dt)
	if X.screen.tab=="weaponupgrades" or X.screen.tab=="clothingupgrades" then X.upgradeInput();return
	elseif X.screen.tab=="pets" then
		if X.bind("context") then setSetting("petInvincible",not cfg.petInvincible);X.petConfirm=nil;notify("Pet invincibility "..(cfg.petInvincible and "ON" or "OFF"));return end
		X.CompanionUI.petInput(X,X.bind,X.localTabBind,notify);return
	elseif X.screen.tab=="garage" then
		X.CompanionUI.garageInput(X,X.bind,notify);return
	elseif X.screen.tab=="party" then
		if X.bind("context") then setSetting("party",not cfg.party);X.partyDismiss=nil;notify("Survivor party "..(cfg.party and "ON" or "OFF"));return end
		if cfg.party then X.partyInput() end
		return
	elseif X.screen.tab=="talents" then
		local p=X.progress.ready and X.progress.data
		if p and p.talents then
			local function talentBind(id)
				if id=="prev" then return key("Z") or pad("LT") end
				if id=="next" then return key("V") or pad("RT") end
				return X.bind(id)
			end
			X.talentUI:input(p.talents,X.Progress.level(p.xp),X.talentModules(),key,talentBind,pad,{purchase=X.talentPurchase,respec=X.talentRespec,prestige=X.talentPrestige})
		end
		return
	elseif key(X.Talent.config.menuKey or "T") or key(0x54) or pad("Y") or pad("TRIANGLE") then
		X.activateMenu("talents",false)
		return
	end
	X.profileClock=(X.profileClock or 0)+dt
	if X.profileClock>=0.5 then X.profileClock=0; X.progress:readProfile(readWallet()) end
	if X.bind("up") then X.characterIndex=(X.characterIndex-2)%#X.Progress.attributes+1
	elseif X.bind("down") then X.characterIndex=X.characterIndex%#X.Progress.attributes+1
	elseif X.bind("right") or key(0xBB) or key(0x6B) then
		if cfg.xp and X.progress:change(X.characterIndex,1) and X.progress.effects.active then X.progress.effects:tick(player,currentCharacter,X.progress.data,0,true,false); X.progress:readProfile(readWallet()) end
	elseif X.bind("left") or key(0xBD) or key(0x6D) then
		if cfg.xp and X.progress:change(X.characterIndex,-1) and X.progress.effects.active then X.progress.effects:tick(player,currentCharacter,X.progress.data,0,true,false); X.progress:readProfile(readWallet()) end
	elseif key("Q") and cfg.xp and X.progress.ready then
		if X.progress.missionPending then X.progress:confirmMission()
		else X.progress.missionPending=true; notify("Q again to confirm a completed untracked quest; X cancels") end
	elseif key("X") and X.progress.missionPending then X.progress.missionPending=false end
end
X.Fin=require("@/fieldkit_finance")
X.fin=X.Fin.new({
    bind=X.bind,section=X.localTabBind,click=function()return key("LMB") end,
    day=function()return X.Fin.date(call) end,
    ready=function()return not X.purchasePending and readyForPackAction() end,
    balance=function()return readWallet(),readCurrency(BANK) end,
    move=function(n)local ok,v=call("VISE::_ADD_CASH","u32,i64->i64",BANK,n);if ok then return v end end,
    read=function()
        if not packReady or not packKey then return end
        local k=packKey:gsub("%.pack%.",".fin.")
        if packMode=="story" then
            local ok,g,data,why=pcall(vise.gameui.save_get,k)
            if ok and g==packGen and why~="not_read" then return k.."/"..g,data end
        elseif packMode=="local" then return k,vise.storage.get(k) end
    end,
    save=function(id,data)
        local k=packKey:gsub("%.pack%.",".fin.")
        if packMode=="story" and id==k.."/"..packGen then return vise.gameui.save_set(k,packGen,data)==true end
        return packMode=="local" and k==id and vise.storage.set(k,data)==true
    end})
X.store=require("@/fieldkit_store").new(Backpack,X.AmmoShop,{
	X=X,call=call,player=function()return player end,key=function()return tostring(packKey).."/"..tostring(packGen) end,
	pack=function()return packReady and pack or nil end,weapons=function()return state.weapons end,
	lookup=function(h)return weaponMap[h] end,goods=function()
        local rows=supplyRows("Shop")
        if cfg.clothing then X.gear:goods(rows,state,resolveClothing) end
        return rows
    end,
	sales=function()return cfg.dealers and supplyRows("Trade") or {} end,
	balance=function()return readCurrency((X.paymentAccount())) end,wallet=readWallet,notify=notify,
	ready=function()return cfg.shop and X.screen.tab=="shop" and not X.purchasePending and readyForPackAction() end,
	count=ammoCount,write=function(h,n)return call("WEAPON::SET_PED_AMMO_BY_TYPE","h,u32,i32,u32->",player,h,n,ACQUIRE_REASON) end,
	keypress=key,pad=pad,commit=commitPack,
	protected=function(h)return X.lootOwnership(h) or Model.isAssigned(state,h) or X.isFavorite({type="weaponloot",hash=h}) or X.isFavorite({type="weapon",hash=h}) end,
	sellGun=function(old,n,price)
		local bal=readWallet()
		if not bal or bal+price>2147483647 or not commitPack(n) then notify("Sale refused");return end
		local ok,v=call("VISE::_ADD_CASH","u32,i64->i64",WALLET,price)
		if ok and v==bal+price then notify("Sold / $"..price)
		elseif readWallet()==bal and commitPack(old) then notify("Sale reverted")
		else notify("Wallet credit uncertain. Check save") end
	end,
	buy=function(v)
		if not X.itemEnabled(v) then return end
		if v.type=="equipment" then
            if outfitJob then notify("Gear check pending");return end
            if v.kind=="nvg" then X.gear:buy(v,X);return end
            refreshWorn()
            local it=table.clone(resolveClothing(v.hash));it.offer=v;it.account=X.paymentLabel()
            startOutfit(it,false)
        elseif v.type=="ammoshop" then X.buyAmmo(v)
		elseif v.type=="packupgrade" then X.upgradePack()
		elseif v.type=="gunshop" then X.buyWeapon(v)
		elseif v.type=="supply" then X.sell(v)
		else buySupply(v.id) end
	end
})
function X.activateMenu(tab,native)
	if not X.screen:allowed(tab,cfg) then notify("Tab disabled in FieldKit settings");return false end
	if tab~="settings" then
		if X.pursuitOnly and tab~="inventory" then notify("Only Inventory is available during flagged pursuit");return false end
		if not safe or power.flight or phoneIsOpen or labOpen or not X.inventoryMotionSafe() or nativeErrors.render then
			notify("Use this tab during safe on-foot gameplay");return false
		end
		if X.screen.native then notify("Resume gameplay to use this tab");return false end
	end
	if open and tab~="inventory" and not native and packReady and pack and pack.pending then notify("Wait for ammunition transfer");return false end
	local old=X.screen.tab
	if old==tab and X.screen.native==(native==true) then return true end
	if not X.screen:open(tab,native,cfg) then return false end
	X.syncMenuFlags()
	context=nil;X.searching=false;X.capture=nil;X.partyDismiss=nil;X.petConfirm=nil;X.talentUI:close()
	if old==nil then
		X.menuHP=nil;X.characterIndex=1;X.profileClock=1
	end
	if old=="settings" and tab~="settings" then X.settingsDirty=true end
	combat:reset(false);power:reset()
	if tab=="settings" then
		if not X.settingsEntered or native then X.pauseIndex=1;X.pausePage=1;X.pauseFirst=1 end
		X.settingsEntered=true;X.pauseDebounce=.18;X.pauseBeat=1;X.pauseRendered=false
		X.menuHP=nil
	else
		local ok,hp=call("ENTITY::GET_ENTITY_HEALTH","h->i32",player)
		if not X.menuHP and ok and type(hp)=="number" then X.menuHP=hp end
		if tab=="finance" then X.fin.preview=nil;X.fin:refresh()
        elseif tab=="shop" then X.tradeTarget=cfg.dealers and X.findCustomer() or nil;X.store:reset();X.store:refresh()
		elseif tab=="inventory" then
			if nativePass>0 then nativePass=0;X.trunkCache=nil;scanWeapons();getActive() end
			if not X.inventoryEntered then
				X.autoAmmoDone={};X.autoAmmoOK={};X.autoAmmoPriority=nil;X.autoAmmoClock=0
				X.searchText="";preferredWeaponSlot=nil;focus="bag";cursor=1;page=1;gearCursor=1;filterIndex=table.find(filters,"All") or 1
			end
			X.inventoryEntered=true
			refreshWorn();refreshMedical();rebuild()
		elseif tab=="codex" then
			X.bookPath=X.ascensionPath()
			local gun=X.workshopLiveWeapon or X.liveWeapon
			X.bookGunLevel=gun and pack and Backpack.weaponLevel(pack,X.workshopRankHash(gun.hash)).level or 0
			X.bookArmorLevel=Powers.armorStats(pack,state.worn).level
		elseif tab=="talents" then X.talentUI:start()
		elseif tab=="party" then
			if not X.partyEntered then X.partyFocus="nearby";X.partyRosterIndex=1;X.partyNearbyIndex=1 end
			X.partyEntered=true;X.party:collect()
		elseif tab=="pets" then
			if not X.petEntered then X.petFocus="shop";X.petShopIndex=1;X.petRosterIndex=1;X.petAction=1 end
			X.petEntered=true
		elseif tab=="garage" then
			if not X.garageEntered then X.garageFocus="list";X.garageIndex=1;X.garageAction=1 end
			X.garageEntered=true
		elseif tab=="weaponupgrades" or tab=="clothingupgrades" then X.openUpgradePage(tab)
		elseif tab=="character" then X.profileClock=1;X.progress:readProfile(readWallet()) end
		if not X.blockMenu() then return false end
	end
	return true
end
local function openInventory()
	if not cfg.showInventory then return false end
	if power.flight then notify("Land before opening inventory");return false end
	if not weaponsReady then notify("Inventory is syncing — try again");return false end
	return X.activateMenu("inventory",false)
end
function X.menuService(dt)
	if X.pendingMenuTab then
		local target=X.pendingMenuTab;X.pendingMenuTab=nil
		X.activateMenu(target,false)
		if X.pauseOpen and not X.pauseNative then X.blockMenu() end
		return true
	end
	if labOpen or phoneIsOpen then
		if X.screen.tab then close() end
		return false
	end
	if not X.screen.tab then
		if cfg.showCharacter and X.bind("partyMenu") then X.activateMenu("party",false);return true end
		if cfg.showCharacter and X.bind("character") then X.activateMenu("character",false);return true end
		return false
	end
	if X.pauseOpen then return true end
	if not X.screen:allowed(X.screen.tab,cfg) or (X.pursuitOnly and not open) or power.flight or not X.inventoryMotionSafe() then
		X.cancelEquip("unsafe movement or disabled tab");close();notify("FieldKit closed: unsafe movement or disabled tab");return true
	end
	local ok,hp=call("ENTITY::GET_ENTITY_HEALTH","h->i32",player)
	if ok and type(hp)=="number" then
		if X.menuHP and hp<X.menuHP and not (open and cfg.combatInventory) then X.cancelEquip("player hurt");close();notify("FieldKit closed: player hurt");return true end
		X.menuHP=hp
	end
	if not X.blockMenu() then X.cancelEquip("input protection unavailable");return true end
	if X.equipJob then
		if X.bind("back") or key("BACKSPACE") then
			X.cancelEquip("by player")
		elseif open and X.menuDirect("inventory") then
			close()
			X.equipTick(dt)
		else
			X.equipTick(dt)
		end
		if dirty and open then rebuild() end
		return true
	end
	if open and X.gear.edit then X.gear:renameInput(key,pad);dirty=true;return true end
	if X.store.job then return true end
	if X.screen.tab=="shop" and (X.store.search or X.store.help or X.store.preview) then X.store:input(dt);return true end
	local modal=X.searching or context~=nil or X.talentUI.searching
	if not modal and X.hotHeld and X.hotHeld.partyMenu and not X.hotEvents.partyMenu then return true end
	if not modal and (X.bind("back") or key("BACKSPACE")) then
		if open and packReady and pack and pack.pending then notify("Wait for ammunition transfer") else close() end
		return true
	end
	local target,direct=X.menuRequest()
	if target then
		if target==X.screen.tab and direct then
			if open and packReady and pack and pack.pending then notify("Wait for ammunition transfer") else close() end
		elseif target~=X.screen.tab then X.activateMenu(target,false) end
		return true
	end
	if X.screen.tab=="finance" then X.fin:input(dt)
    elseif X.screen.tab=="codex" then X.Book.input(X)
	elseif X.screen.tab=="shop" then if pack and pack.pending then return true end;X.store:input(dt);if X.store.section==1 and not X.store.search and not X.store.help and not X.store.preview and not X.store.job then X.autoAmmoTick(dt) end
	elseif open then
		if weaponsReady then X.inventoryService();X.autoAmmoTick(dt) end
	else X.characterService(dt) end
	return true
end
function X.inventoryService()
	if X.searching then
		if key("ESCAPE") or key("ENTER") or pad("B") or pad("A") then X.searching=false
		elseif key("BACKSPACE") then X.searchText=X.searchText:sub(1,-2); cursor=1; dirty=true
		else
			for n=65,90 do if key(n) and #X.searchText<32 then X.searchText..=string.char(n); cursor=1; dirty=true end end
			for n=48,57 do if key(n) and #X.searchText<32 then X.searchText..=string.char(n); cursor=1; dirty=true end end
			if key("SPACE") and #X.searchText<32 then X.searchText..=" "; cursor=1; dirty=true end
		end
		if dirty then rebuild() end
		return
	end
	if context and (X.bind("back") or key("BACKSPACE") or key("RMB")) then context=nil; return end
	if packReady and pack and pack.pending then if dirty then rebuild() end; return end
	if context then
		if X.bind("up") then context.index=(context.index-2)%#context.options+1
		elseif X.bind("down") then context.index=context.index%#context.options+1
		elseif context.item.type=="cash" and context.options[context.index]=="Custom amount" and (X.bind("left") or X.bind("right")) then
			context.amount=math.clamp(context.amount+(X.bind("right") and 1 or -1)*(X.bindHeld("boost") and 100 or 1),1,math.max(1,context.item.count))
		elseif X.bind("confirm") then confirmContext() end
		if dirty and open then rebuild() end
		return
	end
	if X.bind("search") then if focus=="gear" then filterIndex=table.find(filters,"All");dirty=true end;X.searching=true; focus="bag"
	elseif cfg.locker and X.bind("locker") then filterIndex=table.find(filters,"Locker") or 1; focus="bag"; cursor=1; X.trunkCache=nil; dirty=true
	elseif X.bind("sort") then X.sortMode=X.sortMode%#X.sortLabels+1; cursor=1; dirty=true
	elseif cfg.favorites and X.bind("favorite") then
		local it=selected(); local k=X.itemKey(it)
		if k then
			if X.favorites[k] then X.favorites[k]=nil
			else local n=0; for _ in pairs(X.favorites) do n+=1 end; if n<256 then X.favorites[k]=true end end
			pcall(vise.storage.set,"favorites_06",X.favorites); dirty=true
		end
	elseif X.bind("context") then openContext()
	elseif X.bind("left") then move(-1,0)
	elseif X.bind("right") then move(1,0)
	elseif X.bind("up") then move(0,-1)
	elseif X.bind("down") then move(0,1)
	elseif X.localTabBind("prev") then filterIndex=(filterIndex-2)%#filters+1; focus="bag"; cursor=1; dirty=true
	elseif X.localTabBind("next") then filterIndex=filterIndex%#filters+1; focus="bag"; cursor=1; dirty=true
	elseif X.bind("pageup") then if focus=="gear" then gearCursor=math.max(1,gearCursor-GEAR_SIZE) else cursor=math.max(1,cursor-BAG_SIZE) end; dirty=true
	elseif X.bind("pagedown") then if focus=="gear" then gearCursor=math.min(#Model.slots,gearCursor+GEAR_SIZE) else cursor=math.min(math.max(1,#visible),cursor+BAG_SIZE) end; dirty=true
	elseif X.bind("confirm") then act(false)
	elseif X.bind("remove") then act(true)
	elseif X.bind("holster") and cfg.weapons then holster() end
	if dirty then rebuild() end
end
local function tick(dt)
	X.edgeKeys={}; X.edgePads={}
	dt=math.clamp(tonumber(dt) or 0.016,0,0.25)
	X.scanClock+=dt
	noteTime=math.max(0,noteTime-dt)
	X.xpHud=false
	X.musicActive=false
	nativePass=math.max(0,nativePass-dt)
	X.trunkWait=math.max(0,(X.trunkWait or 0)-dt)
	for k,v in pairs(pendingSettings) do setSetting(k,v,true); pendingSettings[k]=nil end
	local artOk,artErr=pcall(X.loading.tick,X.loading,cfg.enabled and cfg.loadingArt)
	if not artOk then X.loading.active=false; if not X.loading.warned then X.loading.warned=true;log("Loading artwork unavailable: "..tostring(artErr)) end end
	X.sampleHotkeys()
	X.invDelay=math.max(0,(X.invDelay or 0)-dt)
	settingsRetry+=dt
	if settingsRetry>=2 then
		settingsRetry=0
		if X.settingsDirty and not X.pauseOpen and not labOpen then X.removeSettings(); X.settingsDirty=false end
		registerSettings()
	end
	X.phoneMaintain(dt)
	if X.pauseService(dt) then
		X.weaponLoot:glow(call,nil)
		X.cancelEquip("settings opened");X.pets:cancelPending("Settings opened");X.invDelay=0
		safe=false
		if X.pauseOpen and not X.pauseNative and vise.native.available() then X.blockMenu() end
		return
	end
	live=vise.native.available() and UI.available()
	if not cfg.enabled or not live or nativeErrors.render then X.weaponLoot:glow(call,nil);X.profileLock:reset();X.fracture.map:tick(X.scanClock,false,nil) end
	if nativeErrors.render then X.party:suspend(); X.pets:suspend(); X.garage:reset(); X.aviation:reset(); X.outbreak:reset("HUD unavailable"); X.cancelEquip(); close(); labClose(); power:reset(); combat:reset(true); X.progress.effects:reset(); safe=false; return end
	if not live or not cfg.enabled or nativeErrors.render then X.gear:off();abortOutfit("Equipment cancelled") end
	if not live then
		X.party:suspend(); X.pets:suspend(); X.garage:reset(); X.aviation:reset(); X.outbreak:reset("natives unavailable")
		X.cancelEquip()
		status="VISE natives / overlay unavailable. Stock UI untouched."
		close(); power:reset(); combat:reset(true); X.progress.effects:reset(); safe=false
		X.phoneService(dt); return
	end
	if not cfg.enabled then
		X.party:suspend(); X.pets:suspend(); X.garage:reset(); X.aviation:reset(); X.outbreak:reset("FieldKit disabled")
		X.cancelEquip()
		if X.carryId then call("INVENTORY::_RESET_LONGARM_CARRY_LIMIT","i32->b",X.carryId); X.carryId=nil end
		X.talentUI:close(); X.talentMods={};X.talentCache=nil;X.talentSig=nil;Backpack.setTalentModifiers({})
		status="Disabled. Stock weapon wheel active."; close(); power:reset(); combat:reset(true); X.progress.effects:reset(); safe=false
		X.phoneService(dt); return
	end
	local ok,p=call("PLAYER::PLAYER_PED_ID","->h")
	if not ok or not validHandle(p) then
		X.profileLock:reset();X.weaponLoot:glow(call,nil)
		if player then resetPlayer(nil,nil); removedClothes={}; X.nearby={}; X.pickProbe=nil; X.tradeTarget=nil end
		safe=false; status="Waiting for valid player"; close(); power:reset(); combat:reset(true); X.phoneService(dt); return
	end
	local ck,char=call("PLAYER::_GET_PLAYER_CHARACTER_HASH","i32->u32",0)
	if not ck or type(char)~="number" then char=nil end
	if p~=player or char~=currentCharacter then
		resetPlayer(p,char); removedClothes={}; X.nearby={}; X.pickProbe=nil; X.tradeTarget=nil
	end
	packClock+=dt
	if packClock>=0.5 or not packMode then packClock=0; readBackend() end
	local trainerOpen=trainerSeen; trainerSeen=false
	X.progress:bind(player,currentCharacter,packMode,packGen,packReady)
	X.weaponLoot:bind(tostring(packKey)..":"..tostring(packGen))
	X.weaponLoot:tick(dt)
	if X.store.job then X.store:tick(dt) end
	X.progress.lootActive=cfg.backpack and packReady and ((cfg.weaponDrops and cfg.weapons) or cfg.outbreak)
	X.refreshTalents()
	local aliveOK,dead=call("ENTITY::IS_ENTITY_DEAD","h->b",player)
	local fadeOK,faded=call("CAMERA::IS_SCREEN_FADED_IN","->b")
	X.musicActive=fadeOK and faded==true and aliveOK and dead==false
	local progressMission=X.missionState()
	X.runFeature("Profile lock",X.profileLock,X.profileLock.tick,dt,cfg.outbreak and cfg.outbreakMorality and progressMission~=true,
		packReady and X.Progress.characters[currentCharacter]~=nil and not trainerOpen and fadeOK and faded==true and aliveOK and dead==false and progressMission==false,
		packReady and (tostring(packMode)..":"..tostring(packGen)) or nil)
	X.runFeature("Pets",X.pets,X.pets.tick,dt,player,X.Progress.characters[currentCharacter] and currentCharacter or nil,packMode,packGen,packReady,
		cfg.pets and not trainerOpen and fadeOK and faded==true and aliveOK and dead==false and progressMission==false,
		not phoneIsOpen and not labOpen and not X.screen.tab and not power.flight,
		X.aviation.job~=nil or X.party.job~=nil or X.outbreak.response.job~=nil or (X.outbreak.hordeSpawn and X.outbreak.hordeSpawn.job~=nil),
		(X.screen.tab=="pets" or (X.screen.tab and (X.pets.pending or X.pets.job))) and not phoneIsOpen and not labOpen and not power.flight)
	X.runFeature("Garage",X.garage,X.garage.tick,dt,player,currentCharacter,cfg.garage and not trainerOpen and fadeOK and faded==true and aliveOK and dead==false and progressMission==false,X.screen.tab=="garage")
	X.runFeature("Party",X.party,X.party.tick,dt,player,X.Progress.characters[currentCharacter] and currentCharacter or nil,packMode,packGen,packReady,
		cfg.party and not trainerOpen and fadeOK and faded==true and aliveOK and dead==false and progressMission==false,
		not phoneIsOpen and not labOpen and not X.screen.tab and not power.flight,
		X.aviation.job~=nil or X.pets.job~=nil or X.outbreak.response.job~=nil or (X.outbreak.hordeSpawn and X.outbreak.hordeSpawn.job~=nil),
		X.screen.tab=="party" or (X.screen.tab~=nil and (X.party.buy~=nil or X.party.job~=nil) and not phoneIsOpen and not labOpen and not power.flight))
	if X.recruitClick then
		local q=X.recruitClick
		if not cfg.party or q.character~=currentCharacter or X.scanClock>q.deadline then X.recruitClick=nil
		elseif not trainerOpen and X.party.active and (not X.screen.tab or X.screen.tab=="party") and not phoneIsOpen and not labOpen and not power.flight then X.recruitClick=nil;X.party:purchase(q.tier) end
	end
    X.runFeature("Build",X.builder,X.builder.tick,dt,player,cfg.enabled and not trainerOpen and fadeOK and faded==true and aliveOK and dead==false and progressMission==false and not phoneIsOpen and not labOpen and not X.screen.tab and not power.flight,key)
    X.runFeature("Fractured",X.fracture,X.fracture.tick,dt,player,cfg,tostring(packKey)..":"..tostring(packGen),
        not trainerOpen and fadeOK and faded==true and aliveOK and dead==false and progressMission==false,
        not phoneIsOpen and not labOpen and not X.screen.tab and not power.flight,aliveOK and dead==true,X.outbreak)
    if X.outbreak.hordeSpawn then X.outbreak.hordeSpawn.huntRequest=X.fracture.request end
    X.weaponLoot.huntReserve=X.fracture.mission and X.fracture.mission.reserve or 0
	X.outbreak.hasShelters=#X.builder.zones>0
    X.runFeature("Outbreak",X.outbreak,X.outbreak.tick,dt,player,not trainerOpen and fadeOK and faded==true and aliveOK and dead==false and progressMission==false,cfg,combat.ghostActive,not phoneIsOpen and not labOpen and not X.screen.tab,X.progress.data and X.Progress.level(X.progress.data.xp) or 1)
	local worldAllowed=not trainerOpen and fadeOK and faded==true and aliveOK and dead==false and progressMission==false
	local worldGameplay=not phoneIsOpen and not labOpen and not X.screen.tab and not power.flight
	local busy=X.party.job~=nil or X.party.buy~=nil or X.pets.job~=nil or X.pets.pending~=nil or (X.outbreak.hordeSpawn and X.outbreak.hordeSpawn.job~=nil)
	if cfg.worldSecurity and not X.outbreak.active and worldAllowed then
		if worldGameplay then
			local a,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",player,true)
			local b,id=call("INTERIOR::GET_INTERIOR_FROM_ENTITY","h->i32",player)
			local c,inside=call("INTERIOR::IS_VALID_INTERIOR","i32->b",id or 0)
			if a and type(x)=="number" and b and c and inside==false then
				local sc={worldSecurity=true,outbreakAmbulances=false,outbreakFireResponse=false,outbreakPoliceResponse=true,outbreakCheckpoints=true,outbreakPolice=false,outbreakMilitary=false,outbreakReinforcements=true}
				X.runFeature("Security",X.outbreak.response,X.outbreak.response.tick,X.outbreak.clock,player,{x=x,y=y,z=z},sc,{},0,true,busy or X.aviation.job~=nil)
			end
		end
	elseif not X.outbreak.active and (next(X.outbreak.response.units) or X.outbreak.response.job) then X.outbreak.response:reset() end
	X.runFeature("Aviation",X.aviation,X.aviation.tick,dt,player,worldAllowed,worldGameplay,cfg,busy or X.outbreak.response.job~=nil)
	X.xpHud=not trainerOpen and fadeOK and faded==true and aliveOK and dead==false and not phoneIsOpen
	X.sampleWeapons()
	X.workshopLiveItem=nil;X.workshopLiveWeapon=nil
	if packReady and pack and X.xpHud and ((cfg.workshop and (next(pack.weaponRanks) or next(pack.weaponLevels) or next(pack.demonic) or next(pack.angelic)) and progressMission==false) or (open and cfg.backpack and cfg.weapons)) then X.refreshWorkshopIdentity() end
	X.Progress.configure(cfg.levelCap,X.outbreak.active and cfg.outbreakXP or cfg.xpRate)
	X.armorPoll=(X.armorPoll or 0)+dt
	if packReady and pack and X.armorPoll>=0.5 and (cfg.powers and cfg.armor and next(pack.upgrades)) then X.armorPoll=0;refreshWorn() end
	local body=(cfg.powers and cfg.armor and packReady and pack and outfitReady and not outfitJob) and Powers.armorStats(pack,state.worn) or Powers.armorBonus(0)
	local gun=X.workshopLiveWeapon or X.liveWeapon
	local weaponLevel=cfg.workshop and cfg.combat and cfg.weapons and packReady and pack and X.isGun(gun) and Backpack.weaponLevel(pack,X.workshopRankHash(gun.hash)).level or 0
	local ctx=X.equipContext or {}
	X.eqClock=(X.eqClock or 0)+dt
	if X.eqClock>=0.5 and (body.level>0 or weaponLevel>0) then
		X.eqClock=0
		local amt=gun and X.ammoTypeForWeapon(gun,true);ctx=X.Equipment.context(ctx,call,player,amt and ammoCount(amt))

	end
	ctx.outbreak=X.outbreak.active;X.equipContext=ctx
	local eq=X.Equipment.combine(X.Equipment.modifiers("armor",body.level,ctx),X.Equipment.modifiers("weapon",weaponLevel,ctx))
	local talentXP=table.clone(X.talentMods);if not X.outbreak.active or not X.outbreak.horde then talentXP.hordeXP=0 end
	talentXP.xpAll=(talentXP.xpAll or 0)+(cfg.pets and (X.pets.xp or 0) or 0)
	talentXP.armorXP=body.xp;talentXP.equipmentXP=eq.xp or 0
	X.progress.talentMods=talentXP
	X.progress:tick(dt,not trainerOpen and fadeOK and faded==true and not phoneIsOpen,progressMission,aliveOK and dead==false,cfg.xp)
	X.xpHud=not trainerOpen and fadeOK and faded==true and aliveOK and dead==false and not phoneIsOpen
	X.lootMarkerTick(dt)
	local effectsSafe=cfg.xp and cfg.rpgEffects and X.progress.ready and X.xpHud and progressMission==false
	X.talentHealthTick(dt,effectsSafe and not X.screen.tab and not labOpen)
	local accuracy=0
	local heldForRanks=X.workshopLiveWeapon or X.liveWeapon
	if cfg.workshop and cfg.combat and packReady and pack and progressMission==false and X.xpHud and not labOpen and X.isGun(heldForRanks) then
		accuracy=Backpack.rank(pack,X.workshopRankHash(heldForRanks.hash))[3]
	end
	local garageBonus=cfg.garage and X.garage:driveBonus(player) or 0
	local liveMods=effectsSafe and X.talentNativeMods() or {}
	liveMods.torque=(liveMods.torque or 0)+garageBonus
	local bodyHealth=worldAllowed and (body.maxHealth+(eq.maxHealth or 0)) or 0
	liveMods.maxHealth=(liveMods.maxHealth or 0)+bodyHealth
	if worldAllowed then
		for _,k in ipairs({"maxStamina","staminaUse","noise","focus"}) do liveMods[k]=(liveMods[k] or 0)+(eq[k] or 0) end
		liveMods.accuracy=1-(1-(liveMods.accuracy or 0))*(1-(eq.accuracy or 0))
	end
	local ascKey=worldAllowed and cfg.combat and cfg.workshop and cfg.weapons and packReady and pack and X.xpHud and not X.screen.tab and not labOpen and not power.flight and X.isGun(heldForRanks) and X.workshopRankHash(heldForRanks.hash)
	local path=ascKey and (pack.angelic[ascKey] and "Angelic" or pack.demonic[ascKey] and "Demonic") or nil
	if path=="Angelic" then liveMods.angel=true;liveMods.staminaUse=1 end
	Combat.aura(X.aura,call,player,path,dt,X.progress.seen,X.outbreak.records,function(h)
		return type(h)=="string" and vise.native.handle_valid(h) and X.enemyLootClass(h)
	end)
	X.progress.effects:tick(player,currentCharacter,effectsSafe and X.progress.data or X.Progress.new(),dt,liveMods.angel or effectsSafe or accuracy>0 or garageBonus>0 or bodyHealth>0 or (worldAllowed and (body.level>0 or weaponLevel>0)),not X.screen.tab and not labOpen and not power.flight,accuracy,liveMods)
	safe=not trainerOpen and checkSafe()
    if not X.musicActive then X.gear:off() end
    if safe then X.runFeature("Equipment",X.gear,X.gear.tick,dt,player,cfg,state,outfitReady and not outfitJob) end
	if not safe then
		if X.pauseOpen and X.pendingMenuTab then
			X.pendingMenuTab=nil;notify("Resume safe on-foot gameplay before switching tabs");X.blockMenu();return
		end
		X.cancelEquip("unsafe gameplay");X.invDelay=0
		close(); power:reset(); combat:reset(true); abortOutfit("Outfit change cancelled"); X.phoneService(dt); return
	end
	X.rememberGun(dt)
	X.tradeAge=(X.tradeAge or 9)+dt
	X.tradeClock=(X.tradeClock or 0)+dt
	if cfg.dealers and X.tradeClock>=0.6 and not X.screen.tab and not labOpen and not phoneIsOpen then
		X.tradeClock=0
		if not cfg.xp then X.scanHost.events.emit("fieldkit.progress.scan") end
		X.tradeCandidate=X.findCustomer()
	end
	X.carryTick(dt)
	scanClock+=dt
	if scanClock>=(open and 0.035 or 0.10) then scanClock=0; scanWeapons(); getActive() end
	wardrobeClock+=dt
	if wardrobeClock>=(open and 0.06 or 0.2) then wardrobeClock=0; scanWardrobe() end
	outfitClock+=dt
	if outfitClock>=0.5 then
		outfitClock=0
		if open or labOpen or (cfg.clothing and cfg.unbreakable) or (packReady and pack and next(pack.upgrades)~=nil) then refreshWorn() end
	end
	medicalClock+=dt
	if medicalClock>=0.5 then medicalClock=0; refreshMedical() end
	pollOutfit(dt)
	pollAmmo(dt)
	X.purchaseTick(dt)
	X.nearbyTick(dt)
	status=weaponsReady and "Ready" or "Reading game inventory"
	X.phoneService(dt)
	if X.menuService(dt) then power:reset(); combat:reset(false); return end
	local powerSafe=X.missionState()==false
	if key("F11") or X.bind("stop") then
		combat:emergency()
		setSetting("combat",false)
		setSetting("outbreak",false)
	end
	if outfitReady then X.wornGrace=1.5 else X.wornGrace=math.max(0,(X.wornGrace or 0)-dt) end
	local rpgStrength=effectsSafe and (X.Progress.bonus(X.progress.data.attrs[1])+(cfg.punch and (X.talentMods.melee or 0) or 0)) or 0
	local tm=effectsSafe and X.talentMods or {}
	local talentArmor=(tm.resist or 0)+(X.talentRatio and X.talentRatio<.5 and (tm.injuryResist or 0) or 0)+(X.talentStandUntil and X.talentStandUntil>(X.talentSession or 0) and (tm.lastStand or 0) or 0)
	local clothingActive=cfg.powers and powerSafe and packReady and pack and (outfitReady or (power.flight and X.wornGrace>0 and power.ped==player and X.lastPowerStats)) and not outfitJob
	X.petMelee=cfg.pets and cfg.punch and powerSafe and (X.pets.damage or 0) or 0
	if clothingActive or rpgStrength>0 or X.petMelee>0 or talentArmor>0 or (tm.jump or 0)>0 or (powerSafe and (eq.resist or 0)>0) then
		local stat
		if clothingActive then
			stat=outfitReady and Powers.stats(pack,state.worn) or X.lastPowerStats
			if outfitReady then X.lastPowerStats=stat end
			stat=table.clone(stat)
		else stat={jump=0,armor=0,punch=1,flight=false,any=false} end
		if not cfg.flight then stat.flight=false end
		if not cfg.jump then stat.jump=0 end
		if not cfg.armor then stat.armor=0 end
		if not cfg.punch then stat.punch=1 end
		stat.punch=stat.punch*(1+rpgStrength)*(1+X.petMelee);stat.armor=math.min(.6,stat.armor+(cfg.armor and talentArmor or 0));if cfg.armor then stat.armor=math.min(.85,1-(1-stat.armor)*(1-(stat.bodyArmor or 0))*(1-(eq.resist or 0))) end
		if cfg.jump and (tm.jump or 0)>0 then stat.jump=math.max(stat.jump,5+tm.jump) end
		stat.any=stat.any or rpgStrength>0 or X.petMelee>0 or talentArmor>0 or (tm.jump or 0)>0 or (eq.resist or 0)>0
		local isUnarmed=false
		if stat.punch>1 then
			local held=buffer.create(4)
			local okW,yes=call("WEAPON::GET_CURRENT_PED_WEAPON","h,buf,i32,b->b",player,held,0,false)
			isUnarmed=okW and yes==true and buffer.readu32(held,0)==unarmed
		end
		power:update(player,stat,dt,powerInput(),isUnarmed)
	else power:reset() end
	if cfg.combat and packReady and pack and powerSafe then
		local gameplay=not open and not labOpen and not phoneIsOpen and not power.flight and nativePass<=0
		if gameplay then
			if cfg.ghost and X.bind("ghost") then if pack.paid.ghost then combat:toggleGhost() else notify("Unlock invisibility in FieldKit Lab") end end
		end
		local entry=gameplay and (X.workshopLiveWeapon or X.liveWeapon) or nil
		local weapon=entry and entry.hash or nil
		local prefs=table.clone(pack.weaponPrefs)
		local r=weapon and Backpack.rank(pack,X.workshopRankHash(weapon)) or {0,0,0,0}
		prefs.talentDamage=effectsSafe and X.talentDamage(entry) or 0
		prefs.ascension=cfg.workshop and weapon and Backpack.factor(pack,X.workshopRankHash(weapon)) or 1
		prefs.equipmentDamage=gameplay and (eq.damage or 0) or 0
		prefs.petDamage=cfg.pets and (X.pets.damage or 0) or 0
		prefs.damageRank=cfg.workshop and r[1] or 0; prefs.rangeRank=cfg.workshop and r[4] or 0; prefs.force=cfg.force and pack.force
		if not cfg.explosive then prefs.explosive=false end
		if not cfg.weaponDamage then prefs.damage=0 end
		if not cfg.rocket then prefs.rocket=0 end
		if path=="Angelic" then prefs.lightning=true elseif not cfg.lightning then prefs.lightning=false end
		if not cfg.fire then prefs.fire=false end
		if not cfg.ghost and combat.wantGhost then combat:toggleGhost() end
		combat:update(player,prefs,weapon,dt,gameplay,X.isGun(entry))
	else combat:reset(true) end
	if labOpen then
		X.cancelEquip("Lab opened")
		for _,h in ipairs(blockHashes) do if not block(h) then labClose(); notify("Input protection unavailable"); break end end
		return
	end
	if phoneIsOpen then X.cancelEquip("phone opened"); close(); return end
	if power.flight then
		X.cancelEquip("flight active")
		for _,h in ipairs(flightBlocks) do if not block(h) then power:stopFlight(); break end end
		return
	end
	if X.equipJob then
		if X.bind("back") then X.cancelEquip("by player"); return
		elseif X.bind("inventory") then
			if not openInventory() then X.cancelEquip("inventory protection unavailable")
			else X.equipTick(dt) end
			return
		else X.equipTick(dt); return end
	end
	local okWheel,held=call("PAD::IS_CONTROL_PRESSED","i32,u32->b",0,wheelHash)
	local wheelEdge=okWheel and held==true and not wheelWas
	wheelWas=okWheel and held==true
	local quick=cfg.showInventory and X.bind("inventory")
	if cfg.dealers and X.bind("trade") and not open then
		X.tradeTarget=X.findCustomer(); if X.customer(X.tradeTarget) then if openInventory() then filterIndex=table.find(filters,"Trade") or 1; dirty=true;rebuild() end else notify("Face a nearby civilian NPC first") end; return
	end
	if quick and nativePass>0 then nativePass=0; X.trunkCache=nil; scanWeapons(); getActive() end
	local motionSafe=X.inventoryMotionSafe()
	if quick and cfg.combatInventory and not motionSafe then X.invDelay=1.0;notify("Inventory will open when stable");quick=false
	elseif cfg.combatInventory and X.invDelay>0 and motionSafe then quick=true;X.invDelay=0 end
	local replacing=cfg.showInventory and cfg.weapons and nativePass<=0 and cfg.replace and weaponsReady and okWheel and motionSafe and not nativeErrors.render
	if replacing and not block(wheelHash) then replacing=false end
	if not open then
		if quick or (replacing and cfg.physicalWheel and (wheelEdge or key("TAB") or pad("LB"))) then
			openInventory()
		end
		return
	end
end
local palette={
	background={0.030,0.045,0.046,0.96},panel={0.070,0.090,0.089,0.98},card={0.103,0.128,0.122,1},
	selected={0.174,0.230,0.190,1},accent={0.68,0.84,0.49,1},muted={0.56,0.66,0.60,1},
	text={0.91,0.94,0.89,1},border={0.22,0.29,0.25,1},warning={0.95,0.73,0.44,1},
	dark={0.058,0.070,0.068,1},black={0.01,0.015,0.015,0.85}
}
local scale=1
local originX=0
local originY=0
local function rect(x,y,w,h,c,r)
	UI.draw_rect(originX+x*scale,originY+y*scale,w*scale,h*scale,c[1],c[2],c[3],c[4],(r or 0)*scale)
end
local function line(x,y,w,c)
	rect(x,y,w,1,c)
end
local function txt(x,y,content,size,c,bold,align)
	content=tostring(content or "")
	local a=align or 0
	if UI.draw_text_px then
		local ok=UI.draw_text_px(originX+x*scale,originY+y*scale,content,size*scale,c[1],c[2],c[3],c[4],bold and 2 or 0,a)
		if ok then return end
	end
	local xx=originX+x*scale
	if a~=0 and UI.measure_text then
		local w=UI.measure_text(content)
		xx-=w*(a==1 and 0.5 or 1)
	end
	UI.draw_text(xx,originY+y*scale,content,c[1],c[2],c[3],c[4])
end
local function trim(s,n) s=tostring(s or "Unnamed item"); if #s>n then return string.sub(s,1,n-3).."..." end return s end
local function icon(kind,x,y,c)
	local function l(x1,y1,x2,y2)
		UI.draw_line(originX+(x+x1)*scale,originY+(y+y1)*scale,
			originX+(x+x2)*scale,originY+(y+y2)*scale,c[1],c[2],c[3],c[4],2*scale)
	end
	if kind=="long" then
		l(2,13,35,13); l(8,13,8,20); l(8,20,15,20); l(15,20,19,13); l(19,13,19,23); l(19,23,25,23); l(25,23,25,13)
	elseif kind=="side" then
		l(7,10,30,10); l(30,10,30,16); l(30,16,19,16); l(19,16,14,28); l(14,28,7,28); l(7,28,9,16); l(9,16,7,10)
	elseif kind=="melee" then
		l(5,25,30,5); l(5,25,10,29); l(10,29,30,5); l(16,12,23,19); l(2,28,8,34)
	elseif kind=="ammo" then
		for a=0,2 do local z=a*11; l(4+z,30,4+z,11); l(4+z,11,8+z,3); l(8+z,3,12+z,11); l(12+z,11,12+z,30); l(12+z,30,4+z,30); l(4+z,23,12+z,23) end
	elseif kind=="food" then
		l(5,5,35,5); l(35,5,35,29); l(35,29,5,29); l(5,29,5,5); l(10,13,30,13); l(10,20,26,20)
	elseif kind=="drink" then
		l(15,3,25,3); l(25,3,25,10); l(25,10,31,16); l(31,16,31,32); l(31,32,9,32); l(9,32,9,16); l(9,16,15,10); l(15,10,15,3); l(10,22,30,22)
	elseif kind=="medical" then
		l(3,6,37,6); l(37,6,37,30); l(37,30,3,30); l(3,30,3,6); l(20,11,20,25); l(13,18,27,18)
	elseif kind=="throw" or kind=="utility" or kind=="misc" then
		l(12,5,25,5); l(25,5,29,12); l(29,12,29,25); l(29,25,22,31); l(22,31,10,31); l(10,31,4,25); l(4,25,4,12); l(4,12,12,5)
	elseif kind=="armor" then
		l(4,7,13,2); l(13,2,20,8); l(20,8,27,2); l(27,2,36,7); l(36,7,32,32); l(32,32,8,32); l(8,32,4,7); l(11,17,29,17); l(11,23,29,23)
	elseif kind=="legs" then
		l(10,3,30,3); l(10,3,6,32); l(6,32,15,32); l(15,32,20,15); l(20,15,25,32); l(25,32,34,32); l(34,32,30,3)
	elseif kind=="feet" or kind=="socks" then
		l(8,5,20,5); l(20,5,20,20); l(20,20,34,24); l(34,24,34,30); l(34,30,8,30); l(8,30,8,5)
	elseif kind=="head" or kind=="helmet" then
		l(4,22,8,9); l(8,9,16,4); l(16,4,26,4); l(26,4,34,11); l(34,11,34,22); l(4,22,39,22); l(7,25,35,25)
	elseif kind=="pack" then
		l(11,2,29,2); l(11,2,6,12); l(6,12,6,32); l(6,32,34,32); l(34,32,34,12); l(34,12,29,2); l(12,20,28,20)
	else
		l(12,3,20,8); l(20,8,28,3); l(28,3,39,12); l(39,12,31,18); l(31,18,29,13); l(29,13,29,33); l(29,33,11,33); l(11,33,11,13); l(11,13,9,18); l(9,18,1,12); l(1,12,12,3)
	end
end
local function itemUpgrade(item)
	return packReady and Powers.upgrade(pack,item) or nil
end
local function activeState(item)
	if not item then return "" end
	if item.type=="cash" then return "WALLET CASH" end
	if item.type=="cashdrop" then return "RECOVER CACHE" end
	if item.type=="weaponloot" then return item.stashed and "TRADE STOCK" or item.pending and "PICKUP PENDING" or (pack and Backpack.rarity(pack,item.hash).." | LOOT" or "WEAPON LOOT") end
	if item.type=="gunshop" then return "$"..item.price..(item.kind=="throw" and " / ITEM" or " / WEAPON") end
	if item.type=="ammoshop" then return item.buyQty and ("$"..item.price.." / "..item.buyQty) or "PACK FULL" end
	if item.type=="worldpickup" then return "NATIVE PICKUP" end
	if item.type=="locker" then return item.count and "TRUNK | STOCK SWAP" or "STOCK INTERACT" end
	if item.type=="packupgrade" then return item.level>=Backpack.packMax and "MAX CAPACITY" or ("LV "..item.level.." / $"..item.price) end
	if item.type=="ammo" then return tostring(item.count).." STORED" end
	if item.type=="supply" then return "PACK  "..item.count.."/10" end
	if item.type=="native" then return "GAME  "..item.count.."/10" end
	if item.type=="ground" then return "GROUND  "..item.count..(item.ammoType and " ROUNDS" or "/10") end
	if item.type=="shop" then return "$"..tostring(item.price).." / UNIT" end
	if item.type=="weapon" then
		if state.active==item.hash then return "IN HAND" end
		if item.stored then return "STORED | LOCKER" end
		return Model.isAssigned(state,item.hash) and "SLOTTED" or "CARRIED"
	end
	return Model.isWorn(state,item) and "WORN" or "OWNED"
end
X.itemArt={long="long",side="side",melee="melee",pack="pack",armor="armor",top="top",outer="outer",legs="legs",feet="feet",hands="hands",helmet="helmet",food="food",drink="drink",medical="medical",ammo="ammo",throw="throw",utility="utility",head="head",eyes="eyes",wrist="wrist",ears="ears",face="face",neck="neck",socks="socks",outfit="outfit",other="other",misc="misc",drug="drug",valuable="valuable"}
function X.thumbnail(item,x,y,size,c)
	local art=item.art
	if item.type=="cash" or item.type=="cashdrop" then art="cash"
	elseif item.id and Backpack.byId[item.id] then art="s_"..item.id
	elseif item.type=="clothing" then
		local hash=Catalog.clothing[item.hash] and item.hash or (item.kit and Catalog.clothing[item.kit] and item.kit)
		if hash then art=string.format("c%08X",hash) end
	elseif item.type=="weapon" or item.type=="gunshop" or item.type=="locker" or item.type=="worldpickup" then
		art=X.weaponArt[item.hash] or art
		if not art then for _,d in ipairs(nativeSupplies) do if d.hash==item.hash then art=d.art;break end end end
	end
	local fallback=X.itemArt[item.kind] or "misc"
	if UI.draw_image then
		local function drawArt(a)
			local path="fieldkit_assets/items/"..a..".png"
			X.badArt=X.badArt or {}
			if X.badArt[path] then return false end
			local ok,result=pcall(UI.draw_image,path,originX+x*scale,originY+y*scale,size*scale,size*scale,1,1,1,1)
			if not ok or not result then X.badArt[path]=true;return false end
			return true
		end
		if art and drawArt(art) then return end
		if fallback~=art and drawArt(fallback) then return end
	end
	icon(item.kind,x+(size-40)/2,y+(size-36)/2,c)
end
function X.workshopWeaponLine(w)
	local status=w.stashed and "TRADE" or w.stored and "LOCKER" or "CARRIED"
	if (X.workshopLiveItem and X.workshopLiveItem.hash==w.hash) or (X.liveWeapon and X.liveWeapon.hash==w.hash) then status="EQUIPPED" end
	local rarity,color="STOCK",palette.muted
	if packReady and pack then rarity,color=Backpack.rarity(pack,w.hash) end
	return status.." LV "..Backpack.weaponLevel(pack,w.hash).level,rarity,color
end
function X.drawWorkshopList(picker,target,x,y,w,rowH,maxRows,compact)
	local rows,first,index=X.workshopWindow(picker,maxRows,target)
	if #rows==0 then
		local msg=picker.kind and (wardrobeSupported and "No owned garments in category" or "Wardrobe scan unavailable") or (weaponsReady and "No owned firearms" or "Scanning owned firearms...")
		txt(x+w/2,y+28,msg,compact and 13 or 16,palette.muted,true,1)
		return 0,1
	end
	for i=first,math.min(#rows,first+maxRows-1) do
		local gun=rows[i];local yy=y+(i-first)*rowH
		local active=target and (target.kit or target.hash)==(gun.kit or gun.hash)
		local focus=picker.selecting and index==i
		local status,rarity,color
		if picker.kind then
			local u=packReady and Powers.upgrade(pack,gun)
			status=X.garmentWorn(gun) and "WORN" or "OWNED"
			rarity=u and ("LV "..u.level..(u.flight and " +FLIGHT" or "")) or "STOCK"
			color=u and palette.accent or palette.muted
			if gun.kind=="armor" then rarity,color=Backpack.armorRarity(u and u.level or 0);status=status.." LV "..(u and u.level or 0) end
		else status,rarity,color=X.workshopWeaponLine(gun) end
		local art=compact and 40 or 45
		rect(x,yy,w,rowH-4,focus and palette.selected or active and palette.dark or palette.card,4)
		if focus or active then rect(x,yy,3,rowH-4,focus and palette.accent or color,2) end
		X.thumbnail(gun,x+9,yy+4,art,palette.accent)
		txt(x+art+18,yy+6,trim(gun.label,compact and 28 or 29),compact and 13 or 15,palette.text,true)
		txt(x+art+18,yy+29,status..(active and "  /  TARGET" or ""),compact and 10 or 12,palette.muted,true)
		txt(x+w-10,yy+29,rarity,compact and 10 or 11,color,true,2)
	end
	return #rows,index
end
local function renderLab()
	local vw,vh=UI.viewport_size()
	if vw<=0 or vh<=0 then return end
	local x,y,w,h
	if labNative then
		local r=labRect or {0.775,0.445,0.175,0.485}
		x,y,w,h=r[1]*vw,r[2]*vh,r[3]*vw,r[4]*vh
	else
		h=math.min(vh*0.87,760); w=h*0.51; x=(vw-w)/2; y=(vh-h)/2
		UI.draw_rect(0,0,vw,vh,0.015,0.022,0.02,0.65)
	end
	scale=math.min(w/360,h/690); originX=x+(w-360*scale)/2; originY=y+(h-690*scale)/2
	UI.draw_rect(x,y,w,h,0.027,0.045,0.042,1,0)
	rect(0,0,360,690,palette.background,9)
	rect(0,0,360,78,palette.accent,6)
	txt(17,11,"FIELDKIT LAB",26,palette.dark,true)
	txt(342,62,"PAY: "..X.paymentLabel(),10,palette.dark,true,2)
	txt(18,44,({"MODIFY OWNED CLOTHING","WEAPON UPGRADES & PERKS","FIELDKIT SETTINGS","WEAPON WORKSHOP","WHOLESALE DEALER","BLACK MARKET"})[labPage],12,palette.dark,true)
	local garmentPicker=labPage==1 and X.labClothingPicker and X.labClothingPicker.selecting
	if garmentPicker or (labPage==4 and X.labPicker and X.labPicker.selecting) then
		local picker=garmentPicker and X.labClothingPicker or X.labPicker
		local target=garmentPicker and labRows[labIndex] and labRows[labIndex].item or (not garmentPicker and X.labWeapon or nil)
		local count,index=X.drawWorkshopList(picker,target,10,89,340,57,8,true)
		rect(10,548,340,46,palette.dark,4)
		txt(22,555,(garmentPicker and ("SELECT "..picker.label:upper()) or "SELECT WEAPON").."  "..(count>0 and index or 0).." / "..count,14,palette.accent,true)
		txt(22,575,garmentPicker and "Owned wardrobe kits | effects while worn" or "Owned / locker firearms only",11,palette.muted,false)
		txt(14,606,garmentPicker and "UP / DOWN  BROWSE GARMENTS" or "UP / DOWN  BROWSE FIREARMS",12,palette.text,true)
		txt(14,626,"ENTER / A  SELECT TARGET",12,palette.text,true)
		txt(14,646,"RMB / Y OR BACK  RETURN TO STATS",12,palette.text,true)
		if noteTime>0 then txt(14,668,trim(note,43),11,palette.warning,false) end
		return
	end
	local rowH=labPage==1 and 91 or labPage==3 and 75 or 64
	local maxRows=math.floor(459/rowH)
	local start=math.max(1,labIndex-maxRows+1)
	for i=start,math.min(#labRows,start+maxRows-1) do
		local row=labRows[i]
		local yy=89+(i-start)*rowH
		local chosen=i==labIndex
		rect(10,yy,340,rowH-7,chosen and palette.selected or palette.card,5)
		if chosen then rect(10,yy,3,rowH-7,palette.accent,1) end
		txt(22,yy+7,labPage==3 and trim(row.label,27) or row.label,labPage==3 and 14 or 20,palette.text,true)
		if labPage~=1 then
			txt(336,yy+10,row.value,15,palette.accent,true,2)
			txt(22,yy+34,trim(row.detail,labPage==2 and 29 or 43),labPage==3 and 12 or 13,palette.muted,false)
			if labPage>=2 and labPage~=3 then txt(334,yy+38,row.stat or "",12,palette.accent,true,2) end
		else
			local rarity,color=Backpack.armorRarity(row.level)
			txt(336,yy+10,row.item and "LV "..row.level or "EMPTY",15,row.kind=="armor" and color or row.item and palette.accent or palette.muted,true,2)
			if row.kind=="armor" and row.item then txt(336,yy+34,rarity,10,color,true,2) end
			txt(22,yy+34,row.item and (trim(row.item.label,25)..(row.worn and " / WORN" or " / OWNED")) or "RMB / Y choose owned garment",12,palette.muted,false)
			txt(22,yy+52,row.item and Powers.describe(row.kind,row.level,row.flight) or "No upgrade available",13,row.item and palette.accent or palette.muted,true)
			if row.item and packReady then
				local paid=pack.paidKits[row.item.kit] or {level=0,flight=false}
				local price=row.level>=Backpack.upgradeCap(row.kind) and "MAX" or X.priceText(Backpack.price(row.kind,paid.level,row.level+1))
				txt(22,yy+69,"Next: "..price..(row.kind=="feet" and (" | Flight: "..X.priceText(Backpack.price("flight",paid.flight,true))) or ""),11,palette.muted,true)
			end
		end
	end
	local st=packReady and outfitReady and Powers.stats(pack,state.worn) or nil
	rect(10,548,340,46,palette.dark,4)
	if labPage==3 then
		txt(22,555,tostring(cfg.bindKeys.inventory).." / "..(cfg.bindPads.inventory=="LB+Y" and "L1+TRIANGLE" or tostring(cfg.bindPads.inventory)).."  INVENTORY",14,palette.accent,true)
		txt(22,575,"Changes saved automatically",12,palette.muted,false)
	elseif labPage==4 then
		local w=X.labWeapon; local rar=pack and w and Backpack.rarity(pack,w.hash) or "STOCK"
		txt(22,555,w and trim(w.label or ("Weapon "..string.format("%04X",w.hash%65536)),30) or "SELECT AN OWNED FIREARM",14,palette.accent,true)
		txt(22,575,w and (rar.." | selected upgrade target") or "Open selector to choose a weapon",11,palette.muted,false)
	elseif labPage>=5 then
		txt(22,555,"ENTER / A PURCHASE ONE",14,palette.accent,true)
		txt(22,575,"FieldKit goods | Sell via Trade",12,palette.muted,false)
	elseif labPage==2 then
		txt(22,555,cfg.combat and "COMBAT ENABLED | FREE ROAM" or "COMBAT OFF | CHANGE TO ENABLE",14,palette.accent,true)
		txt(22,575,"Paid tiers permanently unlocked | F11 stop",12,palette.muted,false)
	else
		txt(22,555,st and string.format("ARMOR  %d%%     PUNCH  x%d",math.round(st.armor*100),st.punch) or "Awaiting clothing / save",14,palette.accent,true)
		txt(22,575,cfg.powers and "Effects active only while worn" or "Effects disabled in settings",12,palette.muted,false)
	end
	txt(14,606,"UP / DOWN SELECT  |  LEFT / RIGHT LEVEL",12,palette.text,true)
	txt(14,626,labPage==3 and "ENTER / A  TOGGLE SETTING" or labPage==2 and "ENTER / A  TOGGLE PERK OR AMMO" or labPage==1 and "RMB / Y GARMENT  |  ENTER / A FLIGHT" or labPage==4 and "ENTER / A OR RMB / Y  CHANGE GUN" or "ENTER / A  SELECT / BUY",12,palette.text,true)
	txt(14,646,"Q E / LB RB  SWITCH PAGE    BACK CLOSE",12,palette.text,true)
	if noteTime>0 then txt(14,668,trim(note,43),11,palette.warning,false) end
end
function X.renderPause()
	local vw,vh=UI.viewport_size(); if vw<=0 or vh<=0 then return end
	X.pageViewport(vw,vh)
	UI.draw_rect(0,0,vw,vh,0.012,0.018,0.020,0.96)
	rect(74,56,1452,788,palette.background,6)
	rect(74,56,1452,5,palette.accent)
	txt(110,80,"FIELDKIT",33,palette.accent,true)
	txt(110,119,"CONTROL CENTER  /  SETTINGS",23,palette.text,true)
	txt(1490,83,X.pauseNative and "Native pause entry" or "FieldKit settings",15,palette.muted,true,2)
	txt(1490,117,"FIELDKIT 1.0.8  |  VISE 1.0",13,palette.muted,true,2)
	local rows=X.pauseRows()
	for i,label in ipairs(Settings.pages) do
		local w=1380/#Settings.pages
		local x=110+(i-1)*w
		rect(x,169,w-8,46,i==X.pausePage and palette.selected or palette.panel,4)
		if i==X.pausePage then rect(x,211,w-8,4,palette.accent) end
		txt(x+(w-8)/2,182,label,16,i==X.pausePage and palette.accent or palette.muted,true,1)
	end
	rect(110,232,1380,489,palette.panel,5)
	local first=X.pauseFirst
	for lineNo=0,7 do
		local i=first+lineNo; local row=rows[i]; if not row then break end
		local y=246+lineNo*57; local selected=i==X.pauseIndex
		rect(126,y,1348,51,selected and palette.selected or palette.card,4)
		if selected then rect(126,y,4,51,palette.accent) end
		txt(144,y+7,row[2],18,palette.text,true)
		if X.pausePage<=4 or X.pausePage>=7 then
			txt(144,y+29,row[3],12,palette.muted,false)
			local v=cfg[row[1]]
            if row[7] then txt(1450,y+15,trim(row[8],72),16,palette.accent,true,2)
            elseif Settings.Fracture.actions[row[1]] then txt(1450,y+15,X.fracture.confirm==row[1] and "CONFIRM / A" or "ENTER / A",16,palette.accent,true,2)
            elseif Settings.Fracture.value(cfg,row[1]) then txt(1450,y+15,Settings.Fracture.value(cfg,row[1]),16,palette.accent,true,2)
            elseif row[4] then
				local frac=math.clamp((v-row[4])/(row[5]-row[4]),0,1)
				rect(945,y+21,330,7,palette.dark,3)
				if frac>0 then rect(945,y+21,330*frac,7,palette.accent,3) end
				rect(940+330*frac,y+15,10,18,palette.accent,3)
				txt(1450,y+15,row[1]=="musicSlot" and string.format("%02d.mp3",v) or (row[1]=="musicIn" or row[1]=="musicOut" or row[1]=="musicDelay") and string.format("%.1f s",v/10) or (row[1]=="xpRate" or row[1]=="outbreakXP") and string.format("x%.2f",v) or row[1]=="outbreakSpeed" and ({"SLOW","FAST","MIXED"})[v+1] or row[1]=="outbreakWeather" and ({"GAME","FOG","STORM","OVERCAST"})[v+1] or tostring(v),19,palette.accent,true,2)
			else
				rect(1327,y+8,125,34,v and palette.selected or palette.dark,4)
				txt(1389,y+15,row[1]=="musicScore" and "N/A" or (row[1]=="musicCal" or row[1]=="musicZone" or row[1]=="musicReset") and "ENTER / A" or v and "ON" or "OFF",16,v and palette.accent or palette.muted,true,1)
			end
		else
			local name=X.pausePage==5 and cfg.bindKeys[row[1]] or cfg.bindPads[row[1]]
			txt(144,y+29,row[5]=="game" and "Gameplay shortcut" or row[5]=="flight" and "Flight control" or "Inventory / menu navigation",12,palette.muted,false)
			rect(1130,y+8,322,34,palette.dark,4)
			txt(1291,y+15,selected and X.capture and "PRESS NEW BIND..." or name,16,palette.accent,true,1)
		end
	end
	txt(110,734,string.format("%d / %d",X.pauseIndex,#rows)..(X.pausePage==8 and ("    /    "..X.music.status.."    /    "..#cfg.musicZones.." zones") or ""),13,palette.muted,true)
	txt(1490,734,X.pauseNative and "Return to pause menu  /  ESC or B" or "Close FieldKit  /  ESC or B",13,palette.muted,true,2)
	if X.capture then
		txt(800,762,"Press a new "..(X.capture.device=="keyboard" and "keyboard key" or "controller button / shoulder chord").."   |   ESC cancel",16,palette.accent,true,1)
	elseif X.pausePage==5 or X.pausePage==6 then
		txt(800,762,"ENTER / A CAPTURE   |   LEFT / RIGHT CYCLE   |   R / X RESET ALL BINDS",15,palette.text,true,1)
	else
		txt(800,762,"UP / DOWN SELECT  |  LEFT / RIGHT ADJUST  |  ENTER / A TOGGLE",15,palette.text,true,1)
	end
	txt(110,806,X.pauseNative and "Q / E or LB / RB  CATEGORY  |  RESUME GAME FOR OTHER TABS" or "Q / E or LT / RT  SETTINGS CATEGORY",13,palette.muted,true)
	txt(1490,806,noteTime>0 and trim(note,70) or "CHANGES SAVED AUTOMATICALLY  |  F6 RECOVERY",13,palette.accent,true,2)
end
function X.renderXP()
	local p=X.progress.data
	if not cfg.xp or not (cfg.xpHud or cfg.xpNotices) or not X.xpHud or not X.progress.ready or not p or open or labOpen or X.characterOpen or X.pauseOpen or phoneIsOpen then return end
	local w,h=UI.viewport_size(); if w<=0 or h<=0 then return end
	scale=math.min(w/1600,h/900); originX=0; originY=0
	local vw,vh=w/scale,h/scale
	local hud=X.progress.hud
	local lv,frac=X.Progress.hudFrame(hud,p.xp)
	local green={0.38,0.88,0.41,1}
	local track={0.045,0.095,0.060,0.82}
	local barWidth=vw-103
	if cfg.xpHud then
		rect(12,6,barWidth,5,track,2)
		if frac>0 then rect(12,6,barWidth*frac,5,green,2) end
		txt(vw-12,1,lv>=X.Progress.cap and "LV "..lv.." MAX" or "LV "..lv,13,green,true,2)
	end
	if cfg.xpNotices and hud.noticeTime>0 then
		local alpha=math.min(1,hud.noticeTime/0.35)
		local glow={green[1],green[2],green[3],alpha}
		local ink={palette.text[1],palette.text[2],palette.text[3],alpha}
		local bg={0.015,0.025,0.018,0.76*alpha}
		local cy=vh-78
		local xpText="+"..hud.noticeXP.." XP"
		if hud.noticeLevels>0 then
			rect(vw/2-201,cy-26,402,58,bg,5)
			txt(vw/2,cy-21,"LEVEL UP  /  LEVEL "..hud.noticeLevel,20,glow,true,1)
			txt(vw/2,cy+5,xpText.."   |   +"..(hud.noticeLevels*2).." ATTRIBUTE POINTS",13,ink,true,1)
		else
			rect(vw/2-83,cy,166,29,bg,4)
			txt(vw/2,cy+5,xpText,16,glow,true,1)
		end
	end
end
function X.pageViewport(w,h)
	local sc=math.min(w/1600,h/900)
	scale=sc*.94
	originX=(w-1600*sc)/2+48*sc
	originY=(h-900*sc)/2+42*sc
end
function X.drawMainTabs()
	local w,h=UI.viewport_size();if w<=0 or h<=0 then return end
	scale=math.min(w/1600,h/900);originX=(w-1600*scale)/2;originY=(h-900*scale)/2
	rect(33,10,1534,46,palette.dark,5)
	txt(51,22,"FIELDKIT",22,palette.accent,true)
	local x=195;local gap=4;local total=1242-(#X.Screen.tabs-1)*gap
	local labelChars=0
	for _,t in ipairs(X.Screen.tabs) do labelChars+=#t.label end
	for _,t in ipairs(X.Screen.tabs) do
		local tw=68+(total-68*#X.Screen.tabs)*#t.label/labelChars
		local selected=X.screen.tab==t.id
		local enabled=X.screen:allowed(t.id,cfg)
		rect(x,16,tw,34,selected and palette.selected or palette.card,4)
		if selected then rect(x,47,tw,3,palette.accent,2) end
		txt(x+tw*.5,24,t.label,12,selected and palette.accent or enabled and palette.text or palette.muted,true,1)
		x+=tw+gap
	end
	txt(1550,24,X.screen.native and "PAUSE: SETTINGS" or "TAB / L1 R1",13,palette.muted,true,2)
end
function X.renderParty(w,h)
	local S=X.party.store
	local rows=S:roster()
	local nearby={}
	for i,r in ipairs(X.RecruitCatalog) do nearby[#nearby+1]={tier=i,label=r.label} end
	for _,r in ipairs(X.party.candidates) do nearby[#nearby+1]=r end
	local who=X.Progress.characters[currentCharacter]
	UI.draw_rect(0,0,w,h,0.012,0.017,0.019,0.92)
	rect(90,66,1420,766,palette.background,7);rect(90,66,1420,4,palette.accent)
	txt(122,90,"FIELDKIT / PARTY",30,palette.accent,true)
	txt(1478,94,who and who.name:upper() or "CHARACTER UNAVAILABLE",22,palette.text,true,2)
	txt(122,137,"SURVIVORS  "..S.count.."   /   DEPLOYED  "..#X.party.order.."   /   NO MOD PARTY LIMIT",15,palette.muted,true)
	txt(1478,137,"NEXT CIVILIAN  $"..S:price().."  |  "..X.paymentLabel(),16,palette.accent,true,2)
	line(122,166,1356,palette.border)
	rect(112,181,695,542,palette.panel,5);rect(819,181,669,542,palette.panel,5)
	local rf=X.partyFocus=="roster"
	txt(134,197,"YOUR PARTY",20,rf and palette.accent or palette.text,true)
	txt(841,197,"RECRUIT NPC",20,not rf and palette.accent or palette.text,true)
	txt(785,203,#rows.." MEMBERS",12,palette.muted,true,2)
	txt(1466,203,#X.party.candidates.." NEARBY",12,palette.muted,true,2)
	local ri=math.clamp(X.partyRosterIndex or 1,1,math.max(1,#rows))
	local ni=math.clamp(X.partyNearbyIndex or 1,1,math.max(1,#nearby))
	X.partyRosterIndex=ri;X.partyNearbyIndex=ni
	X.partyRenderedCandidate=nearby[ni] and nearby[ni].h or nil
	X.partyRenderedTier=nearby[ni] and nearby[ni].tier or nil
	local function first(idx)return math.floor((idx-1)/8)*8+1 end
	for i=first(ri),math.min(#rows,first(ri)+7) do
		local m=rows[i];local a=X.party.actors[m.id];local y=233+(i-first(ri))*59
		local sel=rf and i==ri
		rect(132,y,655,53,sel and palette.selected or palette.card,4)
		if sel then rect(132,y,4,53,palette.accent) end
		txt(150,y+5,X.RecruitCatalog[X.party:tier(m.model)].label:upper().." #"..m.id,16,palette.text,true)
		txt(768,y+5,"LEVEL "..m.level.." / 100",15,palette.accent,true,2)
		local state=m.state=="F" and "FALLEN" or a and "DEPLOYED" or "AWAITING DEPLOYMENT"
		txt(150,y+29,state..(a and a.health and ("   |   HP "..a.health.." / "..tostring(a.maxHealth or "?")) or ""),12,m.state=="F" and palette.warning or palette.muted,true)
		txt(768,y+29,m.state=="A" and (m.level<100 and ("UPGRADE $"..X.PartyStore.upgradePrice(m.level)) or "MAX LEVEL") or "DISMISS ONLY",12,palette.muted,true,2)
	end
	for i=first(ni),math.min(#nearby,first(ni)+7) do
		local c=nearby[i];local y=233+(i-first(ni))*59;local sel=not rf and i==ni
		rect(839,y,629,53,sel and palette.selected or palette.card,4)
		if sel then rect(839,y,4,53,palette.accent) end
		if c.tier then
			rect(852,y+9,35,35,sel and palette.accent or palette.dark,4)
			txt(869,y+12,"+",24,sel and palette.dark or palette.accent,true,1)
			txt(900,y+6,c.label:upper(),17,palette.text,true)
			txt(1451,y+5,"$"..X.party:price(c.tier),16,palette.accent,true,2)
			txt(900,y+29,"SPAWN RANDOM AVAILABLE MODEL",12,palette.muted,true)
			txt(1451,y+29,"ADD RECRUIT",12,palette.muted,true,2)
		else
			txt(855,y+5,"NEARBY CIVILIAN "..c.model:sub(-4),16,palette.text,true)
			txt(1451,y+5,"$"..S:price(),15,palette.accent,true,2)
			txt(855,y+29,string.format("%.1f M  |  HP %d/%d  |  %s",c.distance,c.health,c.maxHealth,c.armed and "ARMED" or "UNARMED"),12,palette.muted,true)
			txt(1451,y+29,"RECRUIT",12,palette.muted,true,2)
		end
	end
	if #rows==0 then txt(459,347,"No recruited survivors",21,palette.muted,true,1) end
	if #nearby==0 then txt(1153,347,"No eligible civilians nearby",18,palette.muted,true,1) end
	rect(112,735,1376,82,palette.dark,5)
	local m=rf and rows[ri] or nil
	if not cfg.party then txt(134,750,"Party disabled in FieldKit General settings",17,palette.warning,true)
	elseif not S.ready or not X.party.active then txt(134,750,S.ready and "Party unavailable during unsafe gameplay" or S.status,17,palette.warning,true)
	elseif m then
		local health,acc,rate=X.PartyStore.bonuses(m.level)
		txt(134,747,string.format("SURVIVOR #%d  |  +%.0f%% MAX HEALTH   +%d ACCURACY   +%.1f%% MOVEMENT",m.id,health*100,acc,rate*100),16,palette.accent,true)
		txt(134,777,X.partyDismiss==m.id and "CONFIRM DISMISSAL — press Remove again (no refund)" or "ENTER / A upgrade  |  DELETE / X dismiss twice",14,X.partyDismiss==m.id and palette.warning or palette.text,true)
	else
		txt(134,747,X.party.buy and "RECRUIT DEPLOYMENT IN PROGRESS — payment only after confirmation" or "Select + Civilian, Police or Military — or recruit a nearby civilian.",16,palette.accent,true)
		txt(134,777,"ENTER / A / + recruit  |  Prices increase after each successful hire.",14,palette.text,true)
	end
	txt(800,92,"PARTY "..(cfg.party and "ON" or "OFF").."  |  "..X.bindName("context").." TOGGLE",15,cfg.party and palette.accent or palette.muted,true,1)
	txt(800,115,X.bindName("partyMenu").."  OPEN / CLOSE",12,palette.muted,true,1)
	txt(800,854,"LEFT / RIGHT PANEL  |  UP / DOWN SCROLL  |  TAB / L1 R1 MAIN TAB  |  ESC / B CLOSE",16,palette.muted,true,1)
end
function X.renderUpgrades(w,h)
local clothing=X.screen.tab=="clothingupgrades"
local mode=X.upgradeMode or 1
local rows=X.upgradeRows or {}
local who=X.Progress.characters[currentCharacter]
UI.draw_rect(0,0,w,h,0.012,0.017,0.019,0.92)
rect(90,66,1420,766,palette.background,7);rect(90,66,1420,4,palette.accent)
txt(122,90,clothing and "FIELDKIT / CLOTHING UPGRADES" or "FIELDKIT / WEAPON UPGRADES",30,palette.accent,true)
txt(1478,94,who and who.name:upper() or "CHARACTER UNAVAILABLE",20,palette.text,true,2)
txt(122,137,"FIELDKIT LAB  /  SHARED PURCHASES",15,palette.muted,true)
txt(1478,137,"DEL / X CODEX  |  PAY "..X.paymentLabel(),16,palette.accent,true,2)
line(122,166,1356,palette.border)
if X.codex then X.Equipment.render({txt=txt,rect=rect,palette=palette},X.codex.kind,X.codex.level,X.codex.label,X.codex.first);return end
rect(112,181,395,542,palette.panel,5);rect(519,181,969,542,palette.panel,5)
local clothPicker=clothing and X.upgradeClothingPicker or nil
txt(134,198,clothing and (clothPicker and ("OWNED "..clothPicker.label:upper()) or "EQUIPMENT & STORAGE") or (mode==4 and "OWNED FIREARMS" or "AMMO & PERKS"),19,palette.accent,true)
if clothPicker and not clothPicker.selecting then
	X.UpgradeSheet.draw({txt=txt,rect=rect,palette=palette,thumbnail=X.thumbnail},X.UpgradeSheet.clothing(Backpack,Powers,X.Equipment,pack,rows[X.upgradeIndex]))
elseif clothPicker then
	local row=rows[X.upgradeIndex]
	local target=row and row.item
	local count,index=X.drawWorkshopList(clothPicker,target,130,236,359,55,7,false)
	txt(485,204,(count>0 and index or 0).." / "..count,13,palette.muted,true,2)
	txt(134,626,clothPicker.selecting and "ENTER / A  SELECT TARGET" or "RMB / Y  CHANGE GARMENT",13,palette.accent,true)
	if clothPicker.selecting then txt(134,647,"UP / DOWN BROWSE",13,palette.muted,true) end
	txt(134,670,target and ("TARGET: "..trim(target.label,29)) or "NO GARMENT TARGET",14,palette.text,true)
	local rank=packReady and pack and pack.packLevel or 0
	txt(134,692,"CAPACITY RANK "..rank.."  |  Effects only while worn",12,palette.muted,false)
elseif clothing then
	X.thumbnail({type="packupgrade",kind="pack"},226,241,166,palette.accent)
	local level=packReady and pack and pack.packLevel or 0
	txt(309,424,"BACKPACK",23,palette.text,true,1)
	txt(309,458,"CAPACITY RANK "..level.." / "..Backpack.packMax,17,palette.accent,true,1)
	if packReady and pack then
		txt(309,494,string.format("%.1f / %.1f KG",Backpack.weight(pack)/1000,Backpack.capacityNow(pack)/1000),23,palette.text,true,1)
		rect(145,533,329,8,palette.dark,3)
		rect(145,533,329*math.clamp(Backpack.weight(pack)/Backpack.capacityNow(pack),0,1),8,palette.accent,3)
	end
	txt(309,563,"+5 KG PER PURCHASE",15,palette.muted,true,1)
	txt(309,591,"65 KG BASE AT MAX RANK",15,palette.muted,true,1)
	txt(309,619,"Talent bonuses stack",14,palette.muted,false,1)
elseif mode==4 then
	local gun=X.upgradeWeapon
	local picker=X.upgradePicker
	if picker and not picker.selecting then
		X.UpgradeSheet.draw({txt=txt,rect=rect,palette=palette,thumbnail=X.thumbnail},X.UpgradeSheet.weapon(Backpack,X.Equipment,pack,gun and (state.weapons[gun.hash] or gun),rows[X.upgradeIndex] and (rows[X.upgradeIndex].kind or rows[X.upgradeIndex].label),rows[X.upgradeIndex] and rows[X.upgradeIndex].path))
	elseif picker then
		local count,index=X.drawWorkshopList(picker,gun,130,236,359,55,7,false)
		txt(485,204,(count>0 and index or 0).." / "..count,13,palette.muted,true,2)
		txt(134,626,picker.selecting and "ENTER / A  SELECT TARGET" or "ENTER / A OR RMB / Y  CHANGE GUN",13,palette.accent,true)
		if picker.selecting then txt(134,647,"UP / DOWN  BROWSE WEAPONS",13,palette.muted,true) end
	end
	if not picker or picker.selecting then txt(134,670,gun and ("TARGET: "..trim(gun.label,29)) or "NO WEAPON TARGET",14,palette.text,true);txt(134,692,"Locker weapons upgrade without equipping",12,palette.muted,false) end
else
	txt(309,308,"GLOBAL WEAPON POWERS",20,palette.accent,true,1)
	txt(309,355,"Shared across compatible weapons.",14,palette.muted,false,1)
	txt(309,390,"Individual ranks are in Workshop.",14,palette.muted,false,1)
	txt(309,560,"Charges use existing Lab unlocks",14,palette.muted,false,1)
end
txt(541,198,clothing and "UPGRADE OWNED CLOTHING / PACK" or (mode==4 and ("WORKSHOP  /  "..(X.upgradeWeapon and trim(X.upgradeWeapon.label,40) or "SELECT A FIREARM")) or "AMMO & PERKS  /  Q E OR LT RT"),19,palette.accent,true)
local n=#rows+(clothing and 1 or 0)
local rowH=math.min(72,math.floor(475/math.max(1,n)))
for i=1,n do
	local row=rows[i];local y=234+(i-1)*rowH
	local selected=X.upgradeIndex==i and not (mode==4 and X.upgradePicker and X.upgradePicker.selecting) and not (clothPicker and clothPicker.selecting)
	rect(536,y,935,rowH-4,selected and palette.selected or palette.card,4)
	if selected then rect(536,y,4,rowH-4,palette.accent,2) end
	if clothing and not row then
		local pr=X.packRow()
		X.thumbnail(pr,550,y+5,math.min(rowH-12,48),palette.accent)
		txt(614,y+7,"Backpack capacity",19,palette.text,true)
		txt(614,y+31,"CAPACITY RANK "..pr.level.." | +5 kg per rank",14,palette.muted,false)
		txt(1448,y+7,"LV "..pr.level.." / "..Backpack.packMax,17,palette.accent,true,2)
		txt(1448,y+31,pr.level>=Backpack.packMax and "MAX" or ("NEXT $"..pr.price),14,palette.accent,true,2)
	elseif clothing then
		if row.item then X.thumbnail(row.item,550,y+5,math.min(rowH-12,48),palette.accent) end
		txt(614,y+7,row.label..(row.item and "  /  "..trim(row.item.label,35) or ""),19,palette.text,true)
		txt(614,y+31,row.item and (Powers.describe(row.kind,row.level,row.flight)..(row.worn and "  /  WORN" or "  /  OWNED")) or "Choose an owned garment with RMB / Y",14,palette.muted,false)
		local rarity,color=Backpack.armorRarity(row.level)
		txt(1448,y+7,row.item and ("LV "..row.level..(row.kind=="armor" and " / 10000" or "")) or "EMPTY",17,row.kind=="armor" and color or palette.accent,true,2)
		if row.kind=="armor" and row.item then txt(1200,y+7,rarity.." | "..(2*math.floor(row.level/10)).." STACKS",12,color,true,2) end
		if row.item and packReady and pack then
			local paid=pack.paidKits[row.item.kit] or {level=0,flight=false}
			local price=row.level>=Backpack.upgradeCap(row.kind) and "MAX" or X.priceText(Backpack.price(row.kind,paid.level,row.level+1))
			txt(1448,y+31,"NEXT "..price..(row.kind=="feet" and ("  |  FLIGHT "..X.priceText(Backpack.price("flight",paid.flight,true))) or ""),13,palette.accent,true,2)
		end
	elseif row then
		txt(553,y+3,row.label,17,row.kind=="ascend" and (row.path=="Angelic" and Backpack.market.gold or Backpack.market.color) or palette.text,true)
		txt(553,y+23,row.detail or "",13,palette.muted,false)
		txt(1448,y+5,row.value or "",17,palette.accent,true,2)
		txt(1448,y+23,row.stat or "",13,palette.accent,true,2)
	end
end
if not packReady then txt(800,749,"Waiting for character backpack save",16,palette.warning,true,1)
elseif noteTime>0 then txt(800,749,trim(note,90),16,palette.accent,true,1) end
txt(800,787,clothing and (clothPicker and clothPicker.selecting and "UP/DOWN BROWSE | ENTER/A SELECT | RMB/Y RETURN" or (rows[X.upgradeIndex] and rows[X.upgradeIndex].kind=="armor" and "LEFT / RIGHT ±1  |  PGUP / PGDN ±50  |  RMB / Y GARMENT" or "UP/DOWN SLOT | LEFT/RIGHT RANK | RMB/Y GARMENT | ENTER/A FLIGHT/PACK")) or mode==4 and (X.upgradePicker and X.upgradePicker.selecting and "UP/DOWN BROWSE | ENTER/A SELECT | RMB/Y RETURN  |  Q / E OR LT / RT PERKS" or "UP / DOWN STAT  |  LEFT / RIGHT RANK  |  PGUP / PGDN ±50 LEVEL  |  DEL / X CODEX") or "UP / DOWN SELECT  |  LEFT / RIGHT RANK  |  ENTER / A TOGGLE  |  Q / E OR LT / RT WORKSHOP",15,palette.muted,true,1)
end
function X.renderCharacter()
	local w,h=UI.viewport_size(); if w<=0 or h<=0 then return end
	X.pageViewport(w,h)
	local p=X.progress.data
	if X.screen.tab=="weaponupgrades" or X.screen.tab=="clothingupgrades" then X.renderUpgrades(w,h);return end
	if X.screen.tab=="party" then X.renderParty(w,h);return end
	if X.screen.tab=="pets" or X.screen.tab=="garage" then
		UI.draw_rect(0,0,w,h,0.012,0.017,0.019,0.92)
		local ctx={rect=rect,txt=txt,line=line,palette=palette,image=function(id,x,y,size)
			if not UI.draw_image or not UI.draw_image("fieldkit_assets/"..id..".png",originX+x*scale,originY+y*scale,size*scale,size*scale,1,1,1,1) then icon("other",x,y,palette.muted) end
		end}
		if X.screen.tab=="pets" then X.CompanionUI.pets(ctx,X,X.paymentLabel(),noteTime>0 and note or "",X.bindName("context"))
		else X.CompanionUI.garage(ctx,X,noteTime>0 and note or "") end
		return
	end
	if X.talentUI.open then
		if not X.progress.ready or not p or not p.talents then
			UI.draw_rect(0,0,w,h,0.012,0.017,0.019,0.92)
			rect(90,66,1420,766,palette.background,7);rect(90,66,1420,4,palette.accent)
			txt(122,92,"FIELDKIT / CHARACTER",24,palette.accent,true)
			txt(800,360,"Talent progression not ready",30,palette.text,true,1)
			txt(800,415,X.progress.talentStatus or "Waiting for verified character and backpack save.",18,palette.muted,false,1)
			txt(800,465,"Your existing progression is not overwritten.",16,palette.muted,false,1)
			txt(800,782,"TAB / LB / RB   SWITCH TAB    |    ESC / B CLOSE",18,palette.accent,true,1)
			return
		end
		UI.draw_rect(0,0,w,h,0.012,0.017,0.019,0.92)
		local lv=X.Progress.level(p.xp)
		local who=X.Progress.characters[currentCharacter]
		local ctx={rect=rect,txt=txt,line=line,
			draw=function(x1,y1,x2,y2,c,size) UI.draw_line(originX+x1*scale,originY+y1*scale,originX+x2*scale,originY+y2*scale,c[1],c[2],c[3],c[4],size*scale) end,
			image=function(id,x,y,size) if not UI.draw_image then return false end; return UI.draw_image("fieldkit_assets/talents/"..id..".png",originX+x*scale,originY+y*scale,size*scale,size*scale,1,1,1,1) end}
		X.talentUI:render(ctx,p.talents,lv,p.xp,p.xp-X.Progress.threshold[lv],X.Progress.required(lv),who and who.name or "Character",X.talentModules())
		if noteTime>0 then txt(1528,825,trim(note,46),12,palette.warning,true,2) end
		return
	end
	local info=X.progress.profile
	local who=X.Progress.characters[currentCharacter]
	UI.draw_rect(0,0,w,h,0.012,0.017,0.019,0.86)
	rect(90,66,1420,766,palette.background,7); rect(90,66,1420,4,palette.accent)
	txt(122,88,"FIELDKIT",23,palette.accent,true); txt(122,119,"CHARACTER",37,palette.text,true)
	txt(1478,94,who and who.name:upper() or "CHARACTER UNAVAILABLE",25,palette.text,true,2)
	txt(1478,133,"PERSONAL PROGRESSION",13,palette.muted,true,2)
	line(122,166,1356,palette.border)
	rect(112,181,601,567,palette.panel,5)
	txt(135,197,"LIVE CHARACTER PROFILE",20,palette.accent,true)
	local unknown="Not exposed by game API"
	local function pair(a,b)
		if a==nil or b==nil then return unknown end
		return string.format("%.1f / %.1f",a,b)
	end
	local profileRows={
		{"Criminal profile",info.tier or unknown},
		{"Morality score",info.morality and string.format("%.1f / +10",info.morality) or unknown},
		{"Pocket cash",info.cash and "$"..info.cash or unknown},
		{"Height",info.height and info.height.." cm" or unknown},
		{"Weight",info.weightRank and ("Rank "..info.weightRank.." (kg unavailable)") or unknown},
		{"Sleep",unknown},{"Nutrition",unknown},{"Calories",unknown},{"Body shape",unknown},
		{"Muscle",info.muscle and ("Rank "..info.muscle.."/100") or unknown},
		{"Body fat",unknown},
		{"Health",pair(info.health,info.maxHealth)},
		{"Stamina",pair(info.stamina,info.maxStamina)},
		{"Focus meter",info.focusMeter and string.format("%.1f / 100",info.focusMeter) or "Locked / unavailable"},
		{"Health / stamina rank",(info.healthRank and tostring(info.healthRank) or "-").." / "..(info.staminaRank and tostring(info.staminaRank) or "-")},
	}
	for i,row in ipairs(profileRows) do
		local y=231+(i-1)*33
		txt(135,y,row[1]:upper(),13,palette.muted,true)
		txt(689,y,row[2],13,i<=2 and palette.accent or palette.text,true,2)
		line(135,y+24,554,palette.border)
	end
	txt(135,733,"Real native values only; unsupported fields are not estimated.",11,palette.muted,false)
	rect(727,181,761,567,palette.panel,5)
	if not X.progress.ready or not p then txt(750,212,"Character data unavailable / syncing",20,palette.warning,true)
	else
		local lv=X.Progress.level(p.xp); local req=X.Progress.required(lv)
		local into=p.xp-X.Progress.threshold[lv]
		txt(751,198,"LEVEL "..lv,32,palette.text,true)
		txt(1463,200,"AVAILABLE POINTS  "..X.Progress.points(p),22,palette.accent,true,2)
		rect(751,244,712,9,palette.dark,3)
		local frac=req==0 and 1 or into/req
		if frac>0 then rect(751,244,712*math.clamp(frac,0,1),9,palette.accent,3) end
		txt(751,263,req==0 and "MAX LEVEL" or (into.." / "..req.." XP TO NEXT LEVEL"),14,palette.muted,true)
		txt(1463,263,p.xp.." TOTAL XP",14,palette.muted,true,2)
		for i,name in ipairs(X.Progress.attributes) do
			local y=301+(i-1)*45
			local sel=i==X.characterIndex
			rect(748,y,719,40,sel and palette.selected or palette.card,3)
			if sel then rect(748,y,3,40,palette.accent) end
			txt(763,y+7,name:upper(),16,palette.text,true)
			local effect=X.Progress.effectText(i,p.attrs[i])
			txt(950,y+3,effect,12,palette.accent,true)
			local native=info["fitness"..i]
			local state=X.progress.effects.status[i]
			if i<=3 then
				local nativeText=native and ("GAME LV "..native.."/"..((i==1 and currentCharacter==0xD058819F) and 5 or 4)) or "GAME LV --"
				txt(950,y+20,nativeText..(state and "  |  "..state or ""),10,palette.muted,true)
			else
				local detail=state or (p.attrs[i]==1 and "NO POINTS SPENT" or (i==8 and "WHILE DRIVING" or "AWAITING NATIVE EFFECT"))
				txt(950,y+20,detail,10,palette.muted,true)
			end
			rect(1202,y+5,36,30,palette.dark,4); txt(1220,y+10,"−",18,p.attrs[i]>1 and palette.accent or palette.muted,true,1)
			txt(1320,y+9,p.attrs[i].." / "..X.Progress.cap,15,palette.text,true,1)
			rect(1408,y+5,37,30,palette.dark,4); txt(1427,y+10,"+",18,X.Progress.points(p)>0 and p.attrs[i]<X.Progress.cap and palette.accent or palette.muted,true,1)
		end
		txt(751,671,"KILLS "..p.kills.."    DAMAGE "..p.damage.."    QUESTS "..p.quests,14,palette.muted,true)
		txt(751,697,X.progress.bridgeAge<2 and "Combat XP tracker connected" or "Combat XP bridge waiting",13,X.progress.bridgeAge<2 and palette.accent or palette.warning,false)
		if X.progress.missionPending then txt(1462,697,"Q CONFIRM QUEST  /  X DISMISS",12,palette.warning,true,2)
		else txt(1462,697,"Q  UNTRACKED QUEST",12,palette.muted,true,2) end
		txt(751,720,"2 points per level | "..(p.talents and ("TAB / RB SWITCH TABS  •  "..X.Talent:points(p.talents).." POINTS | PRESTIGE "..p.talents.prestige) or "Talent ledger syncing"),12,palette.accent,true)
	end
	line(122,762,1356,palette.border)
	txt(122,780,"UP / DOWN SELECT  |  LEFT / − REFUND  |  RIGHT / + SPEND  |  C / ESC CLOSE",15,palette.text,true)
	if noteTime>0 then txt(1478,782,trim(note,45),13,palette.warning,true,2) end
end
function X.renderInventory()
	local w,h=UI.viewport_size()
	if w<=0 or h<=0 then return end
	X.pageViewport(w,h)
	UI.draw_rect(0,0,w,h,0.012,0.017,0.019,0.86)
	local item,slot=selected()
    local detail=""
	local act1="Select an item"; local act2=""
	local upgrade=""
	if item then
		if item.type=="ammo" then
			act1="ENTER / A  Withdraw up to 15 rounds"; act2="DEL / X  Drop 15 | RMB / Y  More"
			detail="Backpack: "..item.count.." | Game: "..tostring(item.gameAmmo or "N/A")
		elseif item.type=="supply" then
			act1="ENTER / A  Use one item"; act2="RMB / Y  Consume or drop"
			local d=Backpack.byId[item.id]
			detail=item.id=="antidote" and "Clears Outbreak infection" or item.id=="ammo_cache" and "Stores rounds for currently held firearm" or item.id=="rare_kit" and "Earn two weapon workshop ranks" or d.heal>0 and ("Restores up to "..math.floor(d.heal*100).."% of game health") or "Utility supply (storage only)"
		elseif item.type=="native" then
			act1="ENTER / A  Enable native item wheel"; act2="RMB / Y  Item options"
			detail="Stock wheel item; stock drop not verified"
		elseif item.type=="weaponloot" then
			act2=item.stashed and "Shop / Sell or Sacrifice" or "RMB / Y  Collect for trade";act1=item.pending and "Awaiting native ownership" or "ENTER / A  Pick up unique weapon";detail="Weapon roll | "..Backpack.rarity(pack,item.hash).." | "..Backpack.rank(pack,item.hash)[1].." DMG / "..Backpack.rank(pack,item.hash)[3].." ACC"
		elseif item.type=="ground" then
			act1="ENTER / A  Pick up nearby stack"; act2="RMB / Y  Item options"; detail="Persistent virtual ground cache (3 m)"
		elseif item.type=="cash" then
			act1="Right click / Y: choose cash amount"; act2="Persistent ground cache"
		elseif item.type=="cashdrop" then
			act1="Enter / A: recover cash"; act2="Virtual cash cache"
		elseif item.type=="packupgrade" then
			act1=item.level>=Backpack.packMax and "Maximum capacity reached" or ("ENTER / A  Upgrade +5 kg for $"..item.price)
			act2="Pays via "..X.paymentLabel();detail="Permanent rank "..item.level.." / "..Backpack.packMax.." | Character backpack"
		elseif item.type=="ammoshop" then
			act1=item.buyQty and ("ENTER / A  Buy "..item.buyQty.." for $"..item.price) or "Backpack capacity unavailable"
			act2="Pays via "..X.paymentLabel(); detail=cfg.autoAmmo and "Auto-loads compatible OH ammo | overflow stays in pack" or "Saved reserve | Pack tab: withdraw into live game ammo"
		elseif item.type=="gunshop" then
			act1="Enter / A: purchase for $"..item.price; act2="Pays via "..X.paymentLabel()
		elseif item.type=="worldpickup" then
			act1="Enter / A: pick up nearby item"; act2="Native pickup request"
		elseif item.type=="shop" then
			act1="ENTER / A  Buy one for $"..item.price; act2="Pays via "..X.paymentLabel(); detail="FieldKit virtual supply counter"
		elseif item.type=="locker" then
			act1="ENTER / A  Hand off to stock locker/trunk"; act2="B  Reopen and refresh carried weapons"; detail=X.trunkStatus or "Stock storage interaction"
		elseif item.type=="weapon" then
			act1="ENTER / A  Equip weapon"; act2="DEL / X  Clear assigned slot"
			detail=item.ammo~=nil and ("On-hand (game): "..item.ammo.." | Pack: "..tostring(packReady and pack and (pack.ammo[item.ammoType] or 0) or 0)) or "No ammo count for this item"
			local w=packReady and pack and Combat.weaponStat(pack.weaponPrefs,item) or nil
			local l=Backpack.weaponLevel(pack,item.hash);local tier=pack and Backpack.rarity(pack,item.hash) or "STOCK";upgrade="LV "..l.level.."/10000 | "..tier
			if w then
				upgrade=upgrade.." | DMG x"..Combat.damage[w.level+1]..(w.explosive and " | EXP" or "")..(w.rocket>0 and " | R+ "..w.rocket or "")..(w.lightning and " | ZAP" or "")..(w.fire and " | FIRE" or "")
			end
		elseif item.type=="clothing" then
			act1=Model.isWorn(state,item) and "ENTER / A  Remove garment" or "ENTER / A  Wear garment"
			act2="DEL / X  Remove worn garment"
			local u=itemUpgrade(item)
			if item.kind=="armor" then local tier=Backpack.armorRarity(u and u.level or 0);upgrade=tier.." | LEVEL "..(u and u.level or 0).." / "..Backpack.armorMax;detail=Powers.describe("armor",u and u.level or 0,false)
			elseif u then upgrade="CLOTHING UPGRADE | LEVEL "..u.level; detail=Powers.describe(item.kind,u.level,u.flight)
			else detail=outfitReady and "F8 / phone: FieldKit Lab upgrades" or "Outfit API unavailable" end
		end
	elseif slot then
		act1="ENTER / A  Choose compatible item"; act2="Choose an owned item from the grid"
	end
	X.mid.draw({rect=rect,txt=txt,gear=X.gear,art=X.thumbnail,model=Model,state=state,hp=hpNow,max=hpMax,
        weight=packReady and pack and string.format("%.1f / %.1f KG",Backpack.weight(pack)/1000,Backpack.capacityNow(pack)/1000) or "PACK UNAVAILABLE",
        cash=readWallet(),filters=filters,filter=filterIndex,load=focus=="gear",slot=gearCursor,items=visible,cursor=cursor,page=page,
        trim=trim,status=activeState,favorite=X.isFavorite,sort=X.sortLabels[X.sortMode],search=X.searchText..(X.searching and "_" or ""),
        detail=detail,upgrade=upgrade,one=act1,two=act2,extra=packStatus,
        rank=item and item.type=="weapon" and X.isGun(item) and pack and Backpack.rank(pack,item.hash),
        level=item and item.type=="weapon" and Backpack.weaponLevel(pack,item.hash).level,
        empty=X.searchText~="" and "No matching items" or filters[filterIndex]=="Medical" and not medicalReady and "Native medicine query unavailable" or "No items in this view",
        rarity=function(t)
            if pack and (t.type=="weapon" or t.type=="weaponloot") then return Backpack.rarity(pack,t.hash) end
            if t.kind=="armor" then local u=itemUpgrade(t);return Backpack.armorRarity(u and u.level or 0) end
        end})
    if X.gear.edit then
        local e=X.gear.edit
        rect(420,330,760,190,palette.black,8)
        txt(450,350,"RENAME   /   Leave blank to restore original",18,palette.accent,true)
        txt(450,395,e.text.."_      < "..e.letter.." >",26,palette.text,true)
        txt(450,450,"Type or D-pad Left/Right + Y to add   |   X deletes",16,palette.muted,true)
        txt(450,480,"Enter / A saves    Esc / B cancels",16,palette.text,true)
    end
    if filters[filterIndex]=="Medical" and not medicalReady then txt(65,782,"Native medicine query unavailable",12,palette.warning,true) end
    if preferredWeaponSlot then txt(65,782,"Assigning: "..Model.findSlot(preferredWeaponSlot).label,13,palette.accent,true) end
    if context then
		local height=68+#context.options*31; local top=669-height
		rect(1080,top,450,height,palette.black,5); rect(1085,top+5,440,height-10,palette.panel,4)
		txt(1098,top+12,trim(context.item.label,38),16,palette.accent,true)
		for i,label in ipairs(context.options) do
			local yy=top+37+(i-1)*31
			rect(1097,yy,415,28,i==context.index and palette.selected or palette.dark,3)
			txt(1108,yy+4,label=="Custom amount" and ("Custom: $"..context.amount.."  < / >") or label,15,i==context.index and palette.accent or palette.text,true)
		end
		txt(1098,649,context.item.type=="cash" and "LEFT / RIGHT amount | SHIFT x100 | ENTER / A" or "UP / DOWN  |  ENTER / A",11,palette.muted,false)
	end
	line(55,801,1485,palette.border)
	txt(55,814,"ARROWS / D-PAD MOVE   |   Q E / LT RT FILTER   |   PGUP PGDN PAGE   |   / SEARCH   |   T SORT   |   V FAVORITE",13,palette.muted,true)
	if X.equipJob then
		txt(55,838,"EQUIPPING  |  ESC / CIRCLE CANCEL  |  INVENTORY SHORTCUT CLOSES WINDOW",13,palette.text,true)
		txt(1541,838,trim("Equipping "..X.equipJob.label.."...",53),12,palette.accent,true,2)
	else
		txt(55,838,"ENTER / A USE   |   RMB / Y ITEM MENU   |   DEL / X REMOVE   |   TAB / L1 R1 MAIN TAB   |   B / BACK CLOSE",13,palette.text,true)
		if noteTime>0 then txt(1541,838,trim(note,53),12,palette.warning,false,2)
		else txt(1541,838,trim(status,53),12,palette.accent,false,2) end
	end
end
local function render()
    if X.gear.on and X.xpHud and cfg.enabled and not X.screen.tab and not labOpen then
        local w,h=UI.viewport_size()
        UI.draw_rect(0,0,w,h,.03,.82,.22,X.gear.tint and .24 or .09,0)
        if UI.draw_text_px then UI.draw_text_px(32,h-74,X.gear.tint and "NVG  /  GREEN FILTER" or "NVG",16,.59,1,.65,1,2,0) end
    end
	if X.screen.tab then
		if X.screen.tab=="settings" then X.renderPause();X.pauseRendered=true
        elseif X.screen.tab=="finance" then
            local w,h=UI.viewport_size();if w>0 and h>0 then X.pageViewport(w,h);X.fin:draw(rect,txt,palette) end
		elseif X.screen.tab=="codex" then
			local w,h=UI.viewport_size()
			if w>0 and h>0 then
				X.pageViewport(w,h)
				X.bookConfig=cfg;X.Book.draw(X,Backpack,pack,rect,txt,palette,function(id,x,y,size)
					if UI.draw_image then UI.draw_image("fieldkit_assets/talents/"..id..".png",originX+x*scale,originY+y*scale,size*scale,size*scale,1,1,1,1) end
				end)
			end
		elseif X.screen.tab=="shop" then
			local w,h=UI.viewport_size();if w>0 and h>0 then X.pageViewport(w,h);X.store:draw(rect,txt,palette,X.thumbnail,noteTime>0 and note or "") end
		elseif X.screen.tab=="inventory" then
			local ok,err=pcall(X.renderInventory)
			if not ok then
				local message=tostring(err)
				if X.inventoryDrawFault~=message then log("Inventory renderer recovered: "..message) end
				X.inventoryDrawFault=message
				local w,h=UI.viewport_size();if w<=0 or h<=0 then return end
				X.pageViewport(w,h);rect(90,130,1420,680,palette.background,6)
				txt(800,350,"Inventory display temporarily unavailable",24,palette.warning,true,1)
				txt(800,390,"Q / E or LT / RT change filter  |  TAB change page  |  ESC close",16,palette.text,true,1)
			else X.inventoryDrawFault=nil end
		else X.renderCharacter() end
		X.drawMainTabs()
		return
	end
	if labOpen then renderLab();return end
	X.renderXP()
    if cfg.enabled and cfg.frEnabled and cfg.outbreak and X.xpHud and X.fracture.hud then
        local w,h=UI.viewport_size();if w>0 and h>0 then X.pageViewport(w,h);X.FrUI.hud(cfg,X.fracture,rect,txt,palette,call) end
    end
	if cfg.enabled and X.xpHud and X.aura.screen then
		local w,h=UI.viewport_size()
		if w>0 and h>0 then scale=math.min(w/1600,h/900);originX=0;originY=0;Combat.flames(X.aura,rect,w/scale,h/scale) end
	end
	if cfg.enabled and cfg.lootMarkers and X.lootMarkers and #X.lootMarkers>0 then
		local w,h=UI.viewport_size();if w>0 and h>0 then
			scale=math.min(w/1600,h/900);originX=0;originY=0
			X.weaponLoot.draw(X.lootMarkers,rect,txt,w/scale,h/scale,X.bindName("inventory"),X.thumbnail)
		end
	end
	if cfg.outbreak and X.outbreak.active and X.xpHud and not open and not phoneIsOpen and not power.flight then
		local vw,vh=UI.viewport_size()
		if vw>0 and vh>0 then
			scale=math.min(vw/1600,vh/900); originX=0; originY=0
			local sw=vw/scale
			if cfg.outbreakHud then
				rect(sw/2-172,28,344,35,palette.panel,5)
				txt(sw/2,36,string.format("OUTBREAK  |  %d INF / %d CLOSE / %d HUMAN",X.outbreak.count,X.outbreak.nearCount,X.outbreak.humans)..(cfg.outbreakHordes and string.format("  |  HORDE %d",X.outbreak.hordeSpawn and X.outbreak.hordeSpawn.count or 0) or "")..(cfg.outbreakStreetThrash and string.format("  |  ARCADE %d / %d ELITE",X.outbreak.hordeSpawn and X.outbreak.hordeSpawn.streetCount or 0,X.outbreak.arcadeEliteCount or 0) or "")..(cfg.outbreakCorpses and string.format("  |  CORPSES %d",X.outbreak.corpses and X.outbreak.corpses:confirmedCount() or 0) or ""),13,{0.93,0.36,0.30,1},true,1)
				if cfg.outbreakInfection or (cfg.outbreakSafe and X.outbreak.playerInside==true) then
					rect(sw/2-172,59,344,24,palette.panel,4)
					local caption=(cfg.outbreakInfection and ("INFECTION "..X.outbreak.exposure.."%") or "")..(cfg.outbreakSafe and X.outbreak.playerInside==true and "  |  INDOOR SAFE ZONE" or "")
					txt(sw/2,65,caption,12,palette.accent,true,1)
				end
				if cfg.outbreakSurvival then
					rect(sw/2-172,85,344,24,palette.panel,4)
					txt(sw/2,91,string.format("FOOD %d%%    WATER %d%%",math.floor(X.outbreak.hunger),math.floor(X.outbreak.hydration)),12,palette.accent,true,1)
				end
				if cfg.outbreakObjectives or X.outbreak.horde then
					rect(sw/2-172,111,344,24,palette.panel,4)
					txt(sw/2,117,(X.outbreak.horde and "HORDE ACTIVE  |  " or "")..(cfg.outbreakObjectives and ("INFECTED KILLS "..X.outbreak.objectiveKills.."/10") or ""),12,{1,0.75,0.42,1},true,1)
				end
				if X.outbreak.objectiveDoneUntil and X.outbreak.clock<X.outbreak.objectiveDoneUntil then
					txt(sw/2,139,"OBJECTIVE COMPLETE - CACHE NEARBY",12,palette.accent,true,1)
				end
				if not cfg.outbreakTrafficLaws then
					txt(sw/2,171,"PANIC TRAFFIC  |  "..X.outbreak.trafficCount.." DRIVERS",12,{1,0.75,0.42,1},true,1)
				end
				local rc=X.outbreak.response.counts
				if (rc.ambulance or 0)+(rc.police or 0)+(rc.fire or 0)+(rc.military or 0)+(rc.guard or 0)>0 then
					txt(sw/2,190,string.format("RESPONSE  |  EMS %d  POLICE %d  FIRE %d  MIL %d",(rc.ambulance or 0),(rc.police or 0),(rc.fire or 0),(rc.military or 0)+(rc.guard or 0)),12,{1,0.75,0.42,1},true,1)
				end
				if X.outbreak.robberyNoticeUntil and X.outbreak.clock<X.outbreak.robberyNoticeUntil then
					txt(sw/2,155,"ARMED ROBBERY ENCOUNTER NEARBY",12,{1,0.75,0.42,1},true,1)
				end
			end
			if cfg.outbreakMarkers then
				for _,m in ipairs(X.outbreak.markers) do
					local x,y=m.x*sw,m.y*vh/scale
					local name=m.arcade and (m.special=="boss" and "ARCADE BOSS" or m.special=="elite" and "ARCADE ELITE" or "ARCADE INFECTED") or (m.special=="boss" and "BOSS INFECTED" or m.special=="elite" and "ELITE INFECTED" or "INFECTED")
					local w=m.arcade and 130 or m.special and 112 or 70
					rect(x-w/2,y-10,w,20,{0.10,0.025,0.025,0.85},3)
					txt(x,y-7,name,11,m.special=="boss" and {1,0.75,0.20,1} or m.special=="elite" and {0.75,0.43,1,1} or {1,0.42,0.37,1},true,1)
				end
			end
		end
	end
	if power.flight and cfg.enabled and not open then
		local w,h=UI.viewport_size()
		if cfg.flightHud and w>0 and h>0 then
			scale=math.min(w/1600,h/900); originX=(w-1600*scale)/2; originY=(h-900*scale)/2
			rect(54,733,590,87,palette.panel,6)
			txt(70,744,power.landing and "FIELDKIT  |  LANDING" or "FIELDKIT  |  FLIGHT ACTIVE",18,palette.accent,true)
			txt(70,771,"WASD / L-STICK  FLY    SPACE CTRL / RT LT  ALTITUDE",14,palette.text,false)
			txt(70,793,X.bindName("boost").." BOOST    "..X.bindName("flight").." LAND",13,palette.muted,true)
		end
		return
	end
	if not open or not cfg.enabled then
		if cfg.combatHud and cfg.enabled and safe and UI.available() and not phoneIsOpen and (combat.slowActive or combat.ghostActive or combat.explosiveActive or combat.elementActive) then
			local w,h=UI.viewport_size()
			if w>0 and h>0 then
				scale=math.min(w/1600,h/900); originX=(w-1600*scale)/2; originY=(h-900*scale)/2
				local active={}
				if combat.ghostActive then table.insert(active,"GHOST") end
				if combat.explosiveActive then table.insert(active,"EXP AMMO") end
				if combat.elementActive and (pack.weaponPrefs.lightning or X.aura.path=="Angelic") then table.insert(active,"ZAP") end
				if combat.elementActive and pack.weaponPrefs.fire then table.insert(active,"FIRE") end
				rect(54,733,520,40,palette.panel,5)
				txt(68,743,table.concat(active,"  |  ").."  |  F11 STOP",14,palette.accent,true)
			end
		end
		if cfg.dealers and cfg.enabled and safe and X.tradeCandidate and not phoneIsOpen and not labOpen and not power.flight then
			local w,h=UI.viewport_size()
			if w>0 and h>0 then
				scale=math.min(w/1600,h/900); originX=(w-1600*scale)/2; originY=(h-900*scale)/2
				rect(54,690,420,31,palette.panel,4)
				txt(66,697,"SELL / TRADE   "..X.bindName("trade"),13,palette.accent,true)
			end
		end
        if safe and cfg.enabled and UI.available() and (X.builder.active or (cfg.frBanner and X.fracture.banner and X.fracture.clock<X.fracture.banner.at+X.fracture.banner.life)) then
            local w,h=UI.viewport_size()
            if w>0 and h>0 then
                scale=math.min(w/1600,h/900);originX=(w-1600*scale)/2;originY=(h-900*scale)/2
                if X.builder.active then
                    rect(360,672,880,100,palette.black,7)
                    txt(800,681,"GUARDS   /   "..X.RecruitCatalog[X.guards.tier].label.."   /   "..#X.guards.posts.." posted     O role    L post here    U undo",15,palette.accent,true,1)
                    txt(800,712,"BUILD    /    "..(X.builder.label or "Aim at a prop").."    /    "..math.floor(X.builder.yaw).." deg    /    "..#X.builder.zones.." shelters",17,palette.accent,true,1)
                    txt(800,743,"N cycle   J copy   Arrows rotate / range   I K height   Enter place   Backspace undo   M shelter   F4 exit",14,palette.text,true,1)
                    rect(797,447,6,6,palette.accent,3)
                end
                if cfg.frBanner and X.fracture.banner then X.frontier.draw(X.fracture.banner,X.fracture.clock,rect,txt) end
            end
        end
		if cfg.notifications and cfg.enabled and noteTime>0 and safe and UI.available() then
			local w,h=UI.viewport_size()
			if w>0 and h>0 then
				scale=math.min(w/1600,h/900); originX=(w-1600*scale)/2; originY=(h-900*scale)/2
				rect(54,782,530,42,palette.panel,5); rect(54,782,3,42,palette.accent)
				txt(70,793,trim(note,65),15,palette.text,false)
			end
		end
		return
	end
end
if UI.on_hud then
	UI.on_hud(function()
		local artOk,artDrawn=pcall(X.loading.render,X.loading,cfg.enabled and cfg.loadingArt and not X.screen.tab and not labOpen and not phoneIsOpen)
		if artOk and artDrawn then return end
		local ok,err=pcall(render)
		if not ok and not nativeErrors.render then
			nativeErrors.render=true; log("HUD failed: "..tostring(err)); close(); labClose()
		end
	end)
end
UI.on_menu(function()
	trainerSeen=true
	UI.window("FieldKit Inventory",function()
		UI.text("FieldKit 1.0.8 | offline single-player")
		UI.text(status)
		if sectionId then UI.text("Settings > Display > FieldKit") end
		do
			local v,changed=UI.checkbox("Enable inventory",cfg.enabled)
			if changed then pendingSettings.enabled=v end
			v,changed=UI.checkbox("Replace weapon wheel",cfg.replace)
			if changed then pendingSettings.replace=v end
			v,changed=UI.checkbox("Free roam only",cfg.freeRoam)
			if changed then pendingSettings.freeRoam=v end
			v,changed=UI.checkbox("Also open with Tab / LB",cfg.physicalWheel)
			if changed then pendingSettings.physicalWheel=v end
			v,changed=UI.checkbox("Enable clothing upgrade effects",cfg.powers)
			if changed then pendingSettings.powers=v end
			v,changed=UI.checkbox("Enable combat and perk effects",cfg.combat)
			if changed then pendingSettings.combat=v end
			v,changed=UI.checkbox("Loading screen artwork",cfg.loadingArt)
			if changed then pendingSettings.loadingArt=v end
			v,changed=UI.checkbox("Pet invincibility",cfg.petInvincible)
			if changed then pendingSettings.petInvincible=v end
		end
		UI.separator()
		UI.text("Full control center: F6 or Pause > FieldKit")
		UI.text("Current XP multiplier: "..string.format("%.2f",cfg.xpRate).."  |  Level cap: "..cfg.levelCap)
		UI.text(X.bindName("inventory")..": open inventory")
		UI.text(X.bindName("partyMenu")..": open Party")
		UI.text("RMB / Y: selected item context menu. Arrows / Enter to act.")
		UI.text("FieldKit Lab: "..labStatus)
		if cfg.enabled and cfg.party and X.Progress.characters[currentCharacter] and X.party.store.ready and UI.button then
			for i,r in ipairs(X.RecruitCatalog) do
				if UI.button("+ "..r.label.."  $"..X.party:price(i)) then X.recruitClick={tier=i,character=currentCharacter,deadline=X.scanClock+25} end
			end
			if X.recruitClick then UI.text("Recruit queued — close overlay to deploy") end
		end
		UI.text("Esc > FieldKit settings; F6 fallback. F8 Lab; F10 ghost, F11 stop.")
		UI.text("Close VISE before playing. Disable for mission conflicts.")
	end,{x=55,y=100,w=460,h=285})
end)
vise.on_tick(function(dt)
	local ok,err=pcall(tick,dt)
	local soundOK,msg=pcall(X.music.update,X.music,cfg,math.clamp(tonumber(dt) or .016,0,.25),player,ok and X.musicActive)
	if not soundOK and not X.musicWarn then X.musicWarn=true;log("Music: "..tostring(msg)) end
	if not ok then
		X.closePause(); close(); labClose(); power:reset(); combat:reset(true); X.progress.effects:reset(); safe=false
		X.cancelEquip()
		X.party:suspend(); X.pets:suspend(); X.garage:reset(); X.aviation:reset(); X.outbreak:reset("runtime error"); X.fracture.map:clear()
		abortOutfit("Cancelled after runtime failure")
		cfg.enabled=false
		log("Runtime error; disabled for this session to restore stock controls: "..tostring(err))
	end
end)
vise.on_unload(function(reason)
    X.gear:off()
    X.guards:clear(nil,true)
    X.builder:reset()
    if X.builder.job then call("VISE::_CREATE_RELEASE","u32->b",X.builder.job.id) end
	X.fracture:reset()
	pcall(X.music.stop,X.music,cfg)
	X.profileLock:reset()
	X.weaponLoot:glow(call,nil)
	X.party:reset();X.pets:reset();X.garage:reset();X.aviation:reset(); X.outbreak:reset("unload")
	X.cancelEquip()
	if X.carryId then call("INVENTORY::_RESET_LONGARM_CARRY_LIMIT","i32->b",X.carryId); X.carryId=nil end
	X.event("fieldkit.pause.unready")
	X.closePause(); close(); labClose(); power:reset(); combat:reset(true); X.progress.effects:reset()
	if reason~="shutdown" then unregisterLab() end
	if reason~="shutdown" then
		if outfitJob then release(outfitJob.coll); outfitJob=nil end
		if sectionId and vise.gameui and vise.gameui.settings then
			for _,id in ipairs(settingRows) do pcall(vise.gameui.settings.row_remove,id) end
			pcall(vise.gameui.settings.section_remove,sectionId)
		end
	end
end)
log("1.0.8 loaded; unified tabs: B / L1 or R1+Triangle inventory | C / L3 character | F6 settings | Tab / L1 R1 navigation | P / R1+D-pad Down Party | F8 Lab")

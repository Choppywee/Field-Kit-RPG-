local Colony=require("@/fieldkit_colony")
local Vendors=require("@/fieldkit_vendors")
local Hideout=require("@/fieldkit_hideout")
local Expedition=require("@/fieldkit_expedition")
local Contracts=require("@/fieldkit_contracts")
local Radiation=require("@/fieldkit_radiation")
-- FieldKit 0.5.0: deterministic, bounded persistent supply ledger.
-- No game natives in this module. All counts are integer units.
local B={}
local I=require("@/fieldkit_implants")
local T=require("@/fieldkit_trauma")
local F=require("@/fieldkit_fracture_config")
B.fracture=F
B.frLootMax=80
B.capacity=15000 -- game-balance grams, not a simulation of real equipment mass
B.artifactCarry=0;B.talentCarry=0;B.talentAmmo=0;B.talentReach=0
function B.setTalentModifiers(m)
    m=m or {};B.talentCarry=math.min(80000,math.max(0,math.floor(m.carry or 0)))
    B.talentAmmo=math.min(200,math.max(0,math.floor(m.ammoReserve or 0)))
    B.talentReach=math.min(1.5,math.max(0,m.pickupReach or 0))
end
B.packMax=10
B.packStep=5000
function B.capacityNow(p) return B.capacity+B.talentCarry+B.artifactCarry+Hideout.carry(p)+(p and p.packLevel or 0)*B.packStep end
-- Save validation must include every earned permanent capacity bonus and the
-- maximum possible reversible talent/artifact bonuses. This is NOT the live cap.
function B.persistedCapacity(p)
    return B.capacity+580000+Hideout.carry(p)+(p and p.packLevel or 0)*B.packStep
end
function B.packUpgrade(p)
    local level=p.packLevel or 0
    if level>=B.packMax or p.pending then return nil end
    local next=B.copy(p);next.packLevel=level+1
    return next,2500*(level+1)
end
B.ammoWeight=20
B.ammoLimit=500
B.maxAmmoTypes=48
B.batch=15
B.maxTransfer=500
B.stackMax=10
B.dropMax=48 -- original loot budget plus space reserved for player drops
B.lootDropMax=24
B.pickupRadius=3
B.upgradeMax=40
B.armorMax=10000
B.upgradeKinds={feet=true,legs=true,top=true,outer=true,hands=true,armor=true,helmet=true}
function B.upgradeCap(kind) return (kind=="armor" or kind=="helmet") and B.armorMax or 3 end
B.supplies={
    {id="ration",label="Trail ration",kind="food",weight=250,max=12,price=6,heal=0.08},
    {id="snack",label="Energy bar",kind="food",weight=80,max=20,price=3,heal=0.04},
    {id="water",label="Water bottle",kind="drink",weight=500,max=12,price=2,heal=0.03},
    {id="bandage",label="Bandage",kind="medical",weight=100,max=12,price=10,heal=0.12},
    {id="tourniquet",label="Tourniquet",kind="medical",weight=80,max=12,price=30,heal=0,sell=15},
    {id="medkit",label="First aid kit",kind="medical",weight=650,max=20,price=35,heal=0.30},
    {id="battery",label="Spare batteries",kind="misc",weight=120,max=12,price=5,heal=0},
    {id="adrenaline",label="Adrenaline shot",kind="medical",weight=80,max=50,price=30,heal=0.18,sell=0},
    {id="cocaine",label="Cocaine",kind="drug",weight=20,max=100,price=12,heal=0,sell=55},
    {id="pills",label="Pills",kind="drug",weight=10,max=100,price=4,heal=0,sell=20},
    {id="weed",label="Cannabis",kind="drug",weight=25,max=100,price=5,heal=0,sell=22},
    {id="meth",label="Methamphetamine",kind="drug",weight=15,max=100,price=9,heal=0,sell=40},
    {id="heroin",label="Heroin",kind="drug",weight=15,max=100,price=10,heal=0,sell=45},
    {id="diamond",label="Diamond",kind="valuable",weight=10,max=100,price=180,heal=0,sell=280},
    {id="jewelry",label="Jewelry",kind="valuable",weight=30,max=100,price=65,heal=0,sell=105},
    {id="marked_bills",label="Marked bills",kind="valuable",weight=20,max=100,price=40,heal=0,sell=65},
    {id="collectable",label="Collectable",kind="valuable",weight=50,max=100,price=30,heal=0,sell=55},
    {id="antidote",label="Outbreak antidote",kind="medical",weight=80,max=20,price=75,heal=0,sell=0},
    {id="ammo_cache",label="Mixed ammo cache",kind="misc",weight=120,max=20,price=25,heal=0,sell=0},
    {id="rare_kit",label="Rare weapon upgrade kit",kind="misc",weight=200,max=10,price=0,heal=0,sell=0,lootOnly=true},
}
B.consumables=require("@/fieldkit_consumables")
for _,d in ipairs(B.consumables.items) do table.insert(B.supplies,d) end
require("@/fieldkit_research").register(B)
T.register(B)
Radiation.register(B)
Hideout.register(B)
B.byId={}
for _,d in ipairs(B.supplies) do B.byId[d.id]=d end
for id,desc in pairs({tourniquet="Advanced: stops limb bleeding",bandage="Advanced: stops light / torso bleeding",splint="Advanced: stabilizes fractures",medkit="Advanced: Heal All regional / native HP"}) do
    B.byId[id].traumaDetail=desc
end
for i,id in ipairs({"cocaine","pills","weed","meth","heroin"}) do
 local d=B.byId[id]
 d.heal=.01;d.channel=i%2==0 and "Melee" or "Guard";d.duration=25+i*9;d.power=9+i*2;d.penalty=6+i;d.cooldown=18;d.food=0;d.drink=0;d.legacy=true
 d.summary="Temporary boost / fatigue penalty";d.detail=d.channel.." +"..d.power.."% / "..d.duration.."s"
end
for _,d in ipairs(B.supplies) do local k=T.classify(d);if k then d.traumaDetail=T.details[k] end end
local function integer(n,lo,hi)
    return type(n)=="number" and n==math.floor(n) and n>=lo and n<=hi
end
B.validHash=function(h) return integer(h,1,4294967295) end
function B.new()
    return {supplies={ration=1,snack=2,water=2,bandage=1,medkit=1,battery=0},ammo={},pending=nil,ground={},packLevel=0,upgrades={},weaponPrefs={explosive=false,damage=0,rocket=0,lightning=false,fire=false},paid={explosive=false,damage=0,rocket=0,lightning=false,fire=false,slow=false,ghost=false},paidKits={},weaponRanks={},cashDrops={},blessings=0,demonic={},grace=0,angelic={},weaponLoot={},weaponLevels={},force=false,forcePaid=false}
end
function B.copy(p)
    local next={supplies=table.clone(p.supplies),ammo=table.clone(p.ammo),pending=p.pending and table.clone(p.pending) or nil,ground={},packLevel=p.packLevel or 0,upgrades={},weaponPrefs={explosive=false,damage=0,rocket=0,lightning=false,fire=false},paid={explosive=false,damage=0,rocket=0,lightning=false,fire=false,slow=false,ghost=false},paidKits={},weaponRanks={},cashDrops={},blessings=0,demonic={},grace=0,angelic={},weaponLoot={},weaponLevels={},force=false,forcePaid=false}
    Colony.copy(p,next);T.copy(p,next);I.copy(p,next);Contracts.copy(p,next);Radiation.copy(p,next);Expedition.copy(p,next);Hideout.copy(p,next);Vendors.copy(p,next)
    next.research=table.clone(p.research or {});next.injuries={};for i,v in pairs(p.injuries or {}) do next.injuries[i]=table.clone(v) end
    next.garage={};for k,v in pairs(p.garage or {}) do next.garage[k]=table.clone(v) end
    next.portfolio=p.portfolio;next.buffExpiry=table.clone(p.buffExpiry or {})
    next.boxes={};for uid,box in pairs(p.boxes or {}) do next.boxes[uid]=table.clone(box) end
    for i,g in ipairs(p.ground) do next.ground[i]=table.clone(g) end
    for h,u in pairs(p.upgrades) do next.upgrades[h]=table.clone(u) end
    next.weaponPrefs=table.clone(p.weaponPrefs)
    next.paid=table.clone(p.paid)
    next.force=p.force==true; next.forcePaid=p.forcePaid==true
    for h,r in pairs(p.weaponRanks or {}) do next.weaponRanks[h]=table.clone(r) end
    for i,g in ipairs(p.cashDrops or {}) do next.cashDrops[i]=table.clone(g) end
    next.frStats=F.ledger(F.statKeys,p.frStats);next.frState=F.ledger(F.stateKeys,p.frState);next.frUsed=table.clone(p.frUsed or {})
    next.grace=p.grace or 0;next.angelic=table.clone(p.angelic or {});next.blessings=p.blessings or 0;next.demonic=table.clone(p.demonic or {})
    for h,g in pairs(p.weaponLoot or {}) do next.weaponLoot[h]=table.clone(g) end
    for h,g in pairs(p.weaponLevels or {}) do next.weaponLevels[h]=table.clone(g) end
    for h,u in pairs(p.paidKits) do next.paidKits[h]=table.clone(u) end
    return next
end
function B.weight(p)
    local grams=0
    for id,n in pairs(p.supplies) do
        local d=B.byId[id]
        if d then grams+=n*d.weight end
    end
    for _,n in pairs(p.ammo) do grams+=n*B.ammoWeight end
    return grams
end
function B.count(p)
    local n=0
    for _,v in pairs(p.supplies) do if v>0 then n+=math.ceil(v/B.stackMax) end end
    for _,v in pairs(p.ammo) do if v>0 then n+=1 end end
    return n
end
function B.room(p,kind,id)
    local remain=math.max(0,B.capacityNow(p)-B.weight(p))
    if kind=="ammo" then
        if not B.validHash(id) then return 0 end
        if not p.ammo[id] then
            local n=0
            for _ in pairs(p.ammo) do n+=1 end
            if n>=B.maxAmmoTypes then return 0 end
        end
        return math.max(0,math.min(B.ammoLimit+B.talentAmmo-(p.ammo[id] or 0),math.floor(remain/B.ammoWeight)))
    end
    local d=B.byId[id]
    if not d then return 0 end
    return math.max(0,math.min(d.max-(p.supplies[id] or 0),math.floor(remain/d.weight)))
end
function B.add(p,kind,id,n)
    if not integer(n,1,500) or n>B.room(p,kind,id) then return false end
    local list=kind=="ammo" and p.ammo or p.supplies
    list[id]=(list[id] or 0)+n
    return true
end
function B.take(p,kind,id,n)
    if not integer(n,1,500) then return false end
    local list=kind=="ammo" and p.ammo or p.supplies
    if (list[id] or 0)<n then return false end
    list[id]-=n
    if kind=="ammo" and list[id]==0 then list[id]=nil end
    return true
end
-- Ground caches are virtual, position-bound, persisted, and never spawn/delete game objects.
function B.validPosition(x,y,z)
    for _,v in ipairs({x,y,z}) do
        if type(v)~="number" or v~=v or math.abs(v)>100000 then return false end
    end
    return type(x)=="number" and type(y)=="number" and type(z)=="number"
end
function B.near(g,x,y,z)
    return B.validPosition(x,y,z) and (g.x-x)^2+(g.y-y)^2+(g.z-z)^2<=(B.pickupRadius+B.talentReach)^2
end
function B.groundLoot(p,id,n,x,y,z,userDrop)
    if not B.byId[id] or not integer(n,1,B.stackMax) or not B.validPosition(x,y,z) then return nil end
    local next=B.copy(p)
    -- Merge with nearby matching stacks when possible, but never above 10.
    for _,g in ipairs(next.ground) do
        if g.id==id and B.near(g,x,y,z) then
            local added=math.min(n,B.stackMax-g.count)
            g.count+=added; n-=added
            if n==0 then return next end
        end
    end
    local supplies,research=0,0
    for _,v in ipairs(next.ground) do if not v.ammo then if B.byId[v.id] and B.byId[v.id].research then research=research+1 else supplies=supplies+1 end end end
    if not userDrop then
        if B.byId[id].research then if research>=8 or #next.ground>=B.dropMax then return nil end
        elseif supplies>=B.lootDropMax then return nil end
    end
    if #next.ground>=B.dropMax and not userDrop then
        for i,v in ipairs(next.ground) do if v.enemy then table.remove(next.ground,i);break end end
    end
    if #next.ground>=B.dropMax then return nil end
    local used={}
    for _,g in ipairs(next.ground) do used[g.key]=true end
    local k=1
    while used[k] do k+=1 end
    table.insert(next.ground,{key=k,id=id,count=n,x=math.round(x*100)/100,y=math.round(y*100)/100,z=math.round(z*100)/100})
    return next
end
function B.drop(p,id,n,x,y,z)
    if not B.byId[id] or not integer(n,1,B.stackMax) then return nil end
    local next=B.copy(p)
    if not B.take(next,"supply",id,n) then return nil end
    return B.groundLoot(next,id,n,x,y,z,true)
end
-- Reserve-ammo caches keep their exact native type hash and can be recovered
-- even when the weapon is stored. No native grants/deletes are involved.
function B.dropAmmo(p,hash,n,x,y,z,enemyLoot)
    if p.pending or not B.validHash(hash) or not integer(n,1,B.ammoLimit+200) or
        not B.validPosition(x,y,z) or (not enemyLoot and (p.ammo[hash] or 0)<n) then return nil end
    local next=B.copy(p)
    if not enemyLoot then
        next.ammo[hash]-=n
        if next.ammo[hash]==0 then next.ammo[hash]=nil end
    end
    for _,g in ipairs(next.ground) do
        if g.ammo==hash and B.near(g,x,y,z) and (not enemyLoot or g.enemy) then
            if not enemyLoot then g.enemy=nil end
            local added=math.min(n,B.ammoLimit+200-g.count)
            g.count+=added;n-=added
            if n==0 then return next end
        end
    end
    if #next.ground>=B.dropMax and enemyLoot then
        local far,index=-1,nil
        for i,g in ipairs(next.ground) do if g.enemy then local d=(g.x-x)^2+(g.y-y)^2+(g.z-z)^2;if d>far then far,index=d,i end end end
        if index then table.remove(next.ground,index) end
    end
    if #next.ground>=B.dropMax then return nil end
    local used={}
    for _,g in ipairs(next.ground) do used[g.key]=true end
    local k=1;while used[k] do k+=1 end
    table.insert(next.ground,{key=k,ammo=hash,count=n,x=math.round(x*100)/100,y=math.round(y*100)/100,z=math.round(z*100)/100,enemy=enemyLoot==true})
    return next
end
function B.groundCash(p,amount,x,y,z)
    if not integer(amount,1,100000000) or not B.validPosition(x,y,z) or #p.cashDrops>=24 then return nil end
    local next=B.copy(p); local used={}
    for _,g in ipairs(next.cashDrops) do used[g.key]=true end
    local key=1; while used[key] do key+=1 end
    table.insert(next.cashDrops,{key=key,amount=amount,x=x,y=y,z=z})
    return next
end
function B.pickup(p,key,x,y,z)
    local next=B.copy(p)
    for i,g in ipairs(next.ground) do
        if g.key==key and B.near(g,x,y,z) then
            local kind,id=g.ammo and "ammo" or "supply",g.ammo or g.id
            local qty=math.min(g.count,500,B.room(next,kind,id))
            if qty<=0 or not B.add(next,kind,id,qty) then return nil end
            g.count-=qty
            if g.count==0 then table.remove(next.ground,i) end
            return next,qty
        end
    end
    return nil
end
-- Upgrade identity is the clothing kit (base garment), not a color variant.
function B.setUpgrade(p,h,kind,level,flight)
    if not B.validHash(h) or not B.upgradeKinds[kind] or not integer(level,0,B.upgradeCap(kind))
        or type(flight)~="boolean" or (flight and kind~="feet") then return nil end
    local next=B.copy(p)
    local paid=next.paidKits[h]
    if paid and paid.kind~=kind then return nil end
    if not paid and (level>0 or flight) then
        local n=0; for _ in pairs(next.paidKits) do n+=1 end
        if n>=B.upgradeMax then return nil end
        paid={kind=kind,level=0,flight=false}; next.paidKits[h]=paid
    end
    if paid then paid.level=math.max(paid.level,level); paid.flight=paid.flight or flight end
    if level==0 and not flight then next.upgrades[h]=nil
    else next.upgrades[h]={kind=kind,level=level,flight=flight} end
    return next
end
function B.setWeaponPrefs(p,explosive,damage,rocket,lightning,fire)
    if type(explosive)~="boolean" or not integer(damage,0,3) or not integer(rocket,0,3) then return nil end
    if lightning==nil then lightning=p.weaponPrefs.lightning end
    if fire==nil then fire=p.weaponPrefs.fire end
    if type(lightning)~="boolean" or type(fire)~="boolean" then return nil end
    local next=B.copy(p)
    next.weaponPrefs={explosive=explosive,damage=damage,rocket=rocket,lightning=lightning,fire=fire}
    for _,k in ipairs({"explosive","lightning","fire"}) do next.paid[k]=next.paid[k] or next.weaponPrefs[k] end
    for _,k in ipairs({"damage","rocket"}) do next.paid[k]=math.max(next.paid[k],next.weaponPrefs[k]) end
    return next
end
function B.unlockPerk(p,k)
    if k~="slow" and k~="ghost" then return nil end
    local next=B.copy(p); next.paid[k]=true; return next
end
-- Incremental prices, in game dollars. Downgrades and already purchased tiers are free.
B.prices={feet={750,1500,3000},legs={500,1250,2500},top={500,1250,2500},outer={500,1250,2500},
    hands={1000,2500,5000},flight=10000,damage={1500,4000,8000},rocket={2500,6000,12000},
    explosive=5000,slow=15000,ghost=18000,lightning=8500,fire=6500}
function B.price(k,paid,want)
    if k=="armor" or k=="helmet" then
        local n=0;for i=math.max(0,paid or 0)+1,math.min(B.armorMax,want) do n+=12500+250*i+math.floor(i*i/40) end;return n
    end
    local t=B.prices[k]
    if type(t)=="number" then return want and not paid and t or 0 end
    local n=0; for i=(paid or 0)+1,want do n+=t[i] end; return n
end
function B.beginTransfer(p,dir,hash,before,target)
    if p.pending or not B.validHash(hash) or not integer(before,0,1000000) or not integer(target,0,1000000) then return nil end
    local qty=math.abs(target-before)
    if not integer(qty,1,B.maxTransfer) then return nil end
    local next=B.copy(p)
    if dir=="deposit" then
        if target>=before or qty>B.room(p,"ammo",hash) then return nil end
    elseif dir=="withdraw" then
        if target<=before or not B.take(next,"ammo",hash,qty) then return nil end
    else return nil end
    next.pending={dir=dir,hash=hash,before=before,target=target,qty=qty}
    return next
end
-- Never replay a native transaction. An exact target is authoritative; partial
-- readback can be reconciled only by an uninterrupted protected caller. For
-- unknown/interrupted transitions keep the original conservative reservation.
function B.finishTransfer(p,observed,verifiedPartial)
    local j=p.pending
    if not j then return nil,"none" end
    local next=B.copy(p)
    next.pending=nil
    local qty
    if observed==j.target then qty=j.qty
    elseif verifiedPartial and integer(observed,math.min(j.before,j.target),math.max(j.before,j.target)) then qty=math.abs(observed-j.before) end
    if qty~=nil then
        if j.dir=="deposit" and qty>0 then
            -- Honor an already verified/reserved native transfer after a respec
            -- or a save load; no new deposits can exceed current live limits.
            if (next.ammo[j.hash] or 0)+qty>B.ammoLimit+200 or B.weight(next)+qty*B.ammoWeight>B.persistedCapacity(p) then return nil,"capacity" end
            if not next.ammo[j.hash] then
                local count=0;for _ in pairs(next.ammo) do count=count+1 end
                if count>=B.maxAmmoTypes then return nil,"capacity" end
            end
            next.ammo[j.hash]=(next.ammo[j.hash] or 0)+qty
        elseif j.dir=="withdraw" and qty<j.qty then
            -- Refund only units not observed in the uninterrupted, blocked
            -- transaction. Reserved capacity was present before submitting.
            next.ammo[j.hash]=(next.ammo[j.hash] or 0)+j.qty-qty
        end
        return next,qty==j.qty and "success" or "partial",qty
    end
    if j.dir=="deposit" then return next,"unconfirmed" end
    -- A failed/late native could still add rounds; do not automatically refund.
    return next,"unconfirmed_reserved"
end
-- Publish the root last. Never overwrite a page referenced by the active root.
B.maxBytes=16188
local function fingerprint(s)
    local v=0
    for i=1,#s do v=(v*131+string.byte(s,i))%2147483647 end
    return v
end
function B.publish(blob,active,write)
    if #blob> B.maxBytes then return nil,"pack capacity" end
    local bank=""
    local root=blob
    if #blob>4096 then
        bank=active=="a" and "b" or "a"
        local i=0
        for offset=3901,#blob,4096 do
            i=i+1
            local suffix="."..bank..i
            if not write(suffix,blob:sub(offset,offset+4095)) then return nil,"page refused "..suffix end
        end
        root=string.format("FKP1,%s,%d,%d\n",bank,#blob,fingerprint(blob))..blob:sub(1,3900)
    end
    if not write("",root) then return nil,"root refused" end
    return bank
end
function B.restore(root,read)
    if root==nil then return nil,"" end
    if type(root)~="string" or #root>4096 then return nil,nil end
    if root:sub(1,5)~="FKP1," then return root,"" end
    local bank,n,sum,start=root:match("^FKP1,([ab]),(%d+),(%d+)\n()")
    n=tonumber(n)
    if not bank or not n or n<=4096 or n>B.maxBytes then return nil,nil end
    local data=root:sub(start)
    if #data~=3900 then return nil,nil end
    for i=1,math.ceil((n-3900)/4096) do
        local chunk=read("."..bank..i)
        if type(chunk)~="string" or #chunk~=math.min(4096,n-#data) then return nil,nil end
        data=data..chunk
    end
    if fingerprint(data)~=tonumber(sum) then return nil,nil end
    return data,bank
end

function B.encode(p)
    local extended=next(p.weaponLoot or {})~=nil or next(p.weaponLevels or {})~=nil
    for _,u in pairs(p.paidKits) do if u.kind=="armor" or u.kind=="helmet" then extended=true;break end end
    for _,g in ipairs(p.ground) do if g.enemy then extended=true;break end end
    local lines={extended and "FIELDKIT_BACKPACK_9" or "FIELDKIT_BACKPACK_8"}
    local modern=(p.grace or 0)>0 or next(p.angelic or {})~=nil or (p.blessings or 0)>0 or next(p.demonic or {})~=nil
    for _,g in pairs(p.weaponLoot or {}) do if g.state=="s" then modern=true end end
    if modern then
        lines[1]="FIELDKIT_BACKPACK_10"
        table.insert(lines,"B,"..(p.blessings or 0))
        if (p.grace or 0)>0 then table.insert(lines,"G,"..p.grace) end
        local angels={}
        for h in pairs(p.angelic or {}) do table.insert(angels,h) end
        table.sort(angels)
        for _,h in ipairs(angels) do table.insert(lines,string.format("H,%08X",h)) end
        local hashes={};for h in pairs(p.demonic or {}) do table.insert(hashes,h) end;table.sort(hashes)
        for _,h in ipairs(hashes) do table.insert(lines,string.format("D,%08X",h)) end
    end
    table.insert(lines,"P,"..tostring(p.packLevel or 0))
    for uid,box in pairs(p.boxes or {}) do
        for id,n in pairs(box) do table.insert(lines,string.format("BX,%d,%s,%d",uid,id,n)) end
    end
    for _,d in ipairs(B.supplies) do
        if (not d.radiation and (d.legacy or not d.channel) and not (d.gpu and d.gpu>1)) or (p.supplies[d.id] or 0)>0 then table.insert(lines,"S,"..d.id..","..tostring(p.supplies[d.id] or 0)) end
    end
    local hashes={}
    for h,_ in pairs(p.ammo) do table.insert(hashes,h) end
    table.sort(hashes)
    for _,h in ipairs(hashes) do table.insert(lines,string.format("A,%08X,%d",h,p.ammo[h])) end
    for _,g in ipairs(p.ground) do
        if g.ammo then table.insert(lines,string.format("%s,%d,%08X,%d,%.2f,%.2f,%.2f",g.enemy and "Z" or "Q",g.key,g.ammo,g.count,g.x,g.y,g.z))
        else table.insert(lines,string.format("D,%d,%s,%d,%.2f,%.2f,%.2f",g.key,g.id,g.count,g.x,g.y,g.z)) end
    end
    local w=p.weaponPrefs
    local b=function(v) return v and 1 or 0 end
    local q=p.paid
    table.insert(lines,string.format("W,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d",b(w.explosive),w.damage,w.rocket,b(w.lightning),b(w.fire),b(q.explosive),q.damage,q.rocket,b(q.lightning),b(q.fire),b(q.slow),b(q.ghost)))
    local kits={}
    for h in pairs(p.paidKits) do table.insert(kits,h) end
    table.sort(kits)
    for _,h in ipairs(kits) do
        local q=p.paidKits[h]; local u=p.upgrades[h] or {level=0,flight=false}
        table.insert(lines,string.format("U,%08X,%s,%d,%d,%d,%d",h,q.kind,u.level,b(u.flight),q.level,b(q.flight)))
    end
    table.insert(lines,"F,"..(p.force and "1" or "0")..","..(p.forcePaid and "1" or "0"))
    local ranks={}; for h in pairs(p.weaponRanks or {}) do table.insert(ranks,h) end; table.sort(ranks)
    for _,h in ipairs(ranks) do local r=p.weaponRanks[h]; table.insert(lines,string.format("R,%08X,%d,%d,%d,%d,%d,%d,%d,%d",h,r[1],r[2],r[3],r[4],r[5],r[6],r[7],r[8])) end
    for _,g in ipairs(p.cashDrops or {}) do table.insert(lines,string.format("M,%d,%d,%.2f,%.2f,%.2f",g.key,g.amount,g.x,g.y,g.z)) end
    local lootHashes={};for h in pairs(p.weaponLoot or {}) do table.insert(lootHashes,h) end;table.sort(lootHashes)
    for _,h in ipairs(lootHashes) do local g=p.weaponLoot[h];table.insert(lines,string.format("L,%08X,%08X,%s,%.2f,%.2f,%.2f",h,g.base,g.manual and g.state=="g" and "m" or g.state,g.x,g.y,g.z)) end
    local fracture=false
    for _,v in pairs(p.frState or {}) do if v~=0 then fracture=true end end
    for _,v in pairs(p.frStats or {}) do if v~=0 then fracture=true end end
    if fracture or next(p.frUsed or {}) then
        for i,keys in ipairs({F.statKeys,F.stateKeys}) do
            local list=i==1 and p.frStats or p.frState;local vals={}
            for _,k in ipairs(keys) do table.insert(vals,tostring(list and list[k] or 0)) end
            table.insert(lines,(i==1 and "FT," or "FS,")..table.concat(vals,","))
        end
        local used={};for id in pairs(p.frUsed or {}) do table.insert(used,id) end;table.sort(used)
        for _,id in ipairs(used) do table.insert(lines,"FU,"..id) end
        for _,h in ipairs(lootHashes) do local g=p.weaponLoot[h];if g.hunt then table.insert(lines,string.format("FL,%08X,%d,%d",h,g.protected and 1 or 0,g.counted and 1 or 0)) end end
    end
    local levels={};for h in pairs(p.weaponLevels or {}) do table.insert(levels,h) end;table.sort(levels)
    for _,h in ipairs(levels) do local v=p.weaponLevels[h];table.insert(lines,string.format("E,%08X,%d,%d",h,v.level,v.paid)) end
    if p.pending then
        local j=p.pending
        table.insert(lines,string.format("J,%s,%08X,%d,%d,%d",j.dir,j.hash,j.before,j.target,j.qty))
    end
    for _,d in ipairs(B.supplies) do
        local expires=p.buffExpiry and p.buffExpiry[d.id]
        if expires then table.insert(lines,"FX,"..d.id..","..tostring(expires)) end
    end
    if p.portfolio then table.insert(lines,"FI,"..p.portfolio) end
    for i=1,10 do local r=p.research and p.research[i];if r and r>0 then table.insert(lines,string.format("LR,%d,%d",i,r)) end end
    for i=1,7 do local r=p.injuries and p.injuries[i];if r then table.insert(lines,string.format("TR,%d,%d,%d,%d",i,r.hp,r.bleed,r.fracture and 1 or 0)) end end
    Colony.encode(p,lines);T.encode(p,lines);I.encode(p,lines);Contracts.encode(p,lines);Radiation.encode(p,lines);Expedition.encode(p,lines);Hideout.encode(p,lines);Vendors.encode(p,lines)
    local keys={};for k in pairs(p.garage or {}) do keys[#keys+1]=k end;table.sort(keys)
    for _,k in ipairs(keys) do local r=p.garage[k];table.insert(lines,string.format("VG,%s,%d,%.1f,%.1f,%.1f,%s",k,r.tier,r.x,r.y,r.z,r.kind)..(r.cloned==true and ",K" or "")) end
    return table.concat(lines,"\n")
end
function B.decode(s)
    if s==nil then return B.new() end
    if type(s)~="string" or #s>B.maxBytes or not (string.match(s,"^FIELDKIT_BACKPACK_[23456789]\n") or s:match("^FIELDKIT_BACKPACK_10\n")) then return nil,"invalid backpack blob" end
    local p={supplies={},ammo={},pending=nil,ground={},packLevel=0,upgrades={},weaponPrefs={explosive=false,damage=0,rocket=0,lightning=false,fire=false},paid={explosive=false,damage=0,rocket=0,lightning=false,fire=false,slow=false,ghost=false},paidKits={},weaponRanks={},cashDrops={},blessings=0,demonic={},grace=0,angelic={},weaponLoot={},weaponLevels={},force=false,forcePaid=false}
    local ntypes=0
    local dropKeys={}
    local upgradeCount=0
    local weaponPrefsSeen=false;local packSeen=false
    local modern=s:match("^FIELDKIT_BACKPACK_10\n");local currency=false
    local first=true
    for line in string.gmatch(s,"[^\n]+") do
        if first then first=false
        else
            if line:sub(1,2)=="X8" then
                if not Colony.decode(p,line,B) then return nil,"invalid 1.8 ledger" end;continue
            end
            if line:sub(1,3)=="VR," then
                if not Vendors.decode(p,line) then return nil,"invalid vendor reputation" end;continue
            end
            if line:sub(1,3)=="HO," or line:sub(1,3)=="HB," or line:sub(1,3)=="HF," or line:sub(1,3)=="IP," or line:sub(1,3)=="IB," or line:sub(1,3)=="IJ," or line:sub(1,3)=="IG," then
                if not Hideout.decode(p,line) then return nil,"invalid hideout record" end;continue
            end
            if line:sub(1,3)=="EX," then
                if not Expedition.decode(p,line) then return nil,"invalid expedition record" end;continue
            end
            if line:sub(1,3)=="RD," or line:sub(1,3)=="RF," then
                if not Radiation.decode(p,line) then return nil,"invalid radiation record" end;continue
            end
            if line:sub(1,3)=="CT," or line:sub(1,3)=="CA," then
                if not Contracts.decode(p,line) then return nil,"invalid contract record" end;continue
            end
            if line:sub(1,3)=="IM," or line:sub(1,3)=="IA," then
                if not I.decode(p,line) then return nil,"invalid implant record" end;continue
            end
            if line:sub(1,3)=="MX," or line:sub(1,3)=="MY," then
                if not T.decode(p,line) then return nil,"invalid expanded trauma record" end;continue
            end
            if line:sub(1,3)=="LR," then
                local i,r=line:match("^LR,(%d+),(%d+)$");i,r=tonumber(i),tonumber(r)
                p.research=p.research or {}
                if not integer(i,1,10) or not integer(r,1,5) or p.research[i] then return nil,"invalid LAZARUS research" end
                p.research[i]=r;continue
            end
            if line:sub(1,3)=="TR," then
                local i,h,b,f=line:match("^TR,(%d+),(%d+),(%d+),([01])$")
                i,h,b=tonumber(i),tonumber(h),tonumber(b)
                local limits={35,80,70,60,60,65,65}
                p.injuries=p.injuries or {}
                if not i or not limits[i] or p.injuries[i] or not integer(h,0,limits[i]) or not integer(b,0,2) or (i<4 and f=="1") then return nil,"invalid trauma record" end
                p.injuries[i]={hp=h,bleed=b,fracture=f=="1"};continue
            end
            if line:sub(1,3)=="VG," then
                local cloned=line:sub(-2)==",K";local record=cloned and line:sub(1,-3) or line
                local model,plate,t,x,y,z,kind=record:match("^VG,(0x%x+):(%x+),([012]),(-?%d+%.%d+),(-?%d+%.%d+),(-?%d+%.%d+),(%a+)$")
                x,y,z=tonumber(x),tonumber(y),tonumber(z)
                if not model or #model~=18 or not model:sub(3):find("[1-9A-F]") or model:sub(3)~=model:sub(3):upper() or not plate or plate~=plate:upper() or #plate<2 or #plate>16 or #plate%2~=0 or not x or not y or not z or math.abs(x)>=1000000 or math.abs(y)>=1000000 or math.abs(z)>=1000000 or not ({car=true,bike=true,boat=true,heli=true,plane=true,train=true,vehicle=true})[kind] then return nil,"invalid registered vehicle" end
                for j=1,#plate,2 do local c=tonumber(plate:sub(j,j+1),16);if c<32 or c>126 then return nil,"invalid vehicle plate" end end
                p.garage=p.garage or {};local key=model..":"..plate
                if p.garage[key] then return nil,"duplicate registered vehicle" end
                local count=0;for _ in pairs(p.garage) do count=count+1 end;if count>=64 then return nil,"vehicle registry capacity" end
                if cloned and ((kind~="car" and kind~="bike") or not plate:gsub("20",""):find("%x")) then return nil,"invalid cloned key" end
                p.garage[key]={tier=tonumber(t),x=x,y=y,z=z,kind=kind,cloned=cloned or nil};continue
            end
            if line:sub(1,3)=="FX," then
                local id,endAt=line:match("^FX,([%a_]+),(%d+)$")
                endAt=tonumber(endAt);p.buffExpiry=p.buffExpiry or {}
                if not B.byId[id] or not B.byId[id].channel or not integer(endAt,1,9999999999) or p.buffExpiry[id] then return nil,"invalid effect" end
                p.buffExpiry[id]=endAt;continue
            end
            if line:sub(1,3)=="FI," then
                if p.portfolio or #line>1024 then return nil,"invalid finance entry" end
                p.portfolio=line:sub(4);continue
            end
            local uid,supply,qty=line:match("^BX,(%d+),([%a_]+),(%d+)$")
            if uid then
                uid=tonumber(uid);qty=tonumber(qty)
                if not integer(uid,1,2147483647) or not B.byId[supply] or not integer(qty,1,B.byId[supply].max) then return nil,"bad box" end
                p.boxes=p.boxes or {};p.boxes[uid]=p.boxes[uid] or {}
                if p.boxes[uid][supply] then return nil,"duplicate storage" end
                p.boxes[uid][supply]=qty;continue
            end
            local tag,values=line:match("^F([TS]),([%d,]+)$")
            if tag then
                local key=tag=="T" and "frStats" or "frState"
                local keys=tag=="T" and F.statKeys or F.stateKeys
                if p[key] then return nil,"duplicate Fractured ledger" end
                local vals={};for v in values:gmatch("[^,]+") do table.insert(vals,tonumber(v)) end
                if #vals~=#keys then return nil,"invalid Fractured ledger" end
                p[key]={}
                for i,k in ipairs(keys) do
                    local max=k=="xpId" and 4294967295 or 1000000000
                    if not integer(vals[i],0,max) then return nil,"invalid Fractured stat" end
                    p[key][k]=vals[i]
                end
                continue
            end
            local site=line:match("^FU,(%d+)$")
            if site then
                site=tonumber(site);p.frUsed=p.frUsed or {}
                if not integer(site,1,1000000000) or p.frUsed[site] then return nil,"invalid hunt site" end
                p.frUsed[site]=true;continue
            end
            local fh,protect,counted=line:match("^FL,(%x%x%x%x%x%x%x%x),([01]),([01])$")
            if fh then
                local g=p.weaponLoot[tonumber(fh,16)]
                if not g or g.hunt then return nil,"invalid hunt loot tag" end
                g.hunt=true;g.protected=protect=="1";g.counted=counted=="1";continue
            end
            local balance=line:match("^B,(%d+)$")
            if balance then
                if not modern or currency or not integer(tonumber(balance),0,1000000000) then return nil,"invalid Blessings" end
                p.blessings=tonumber(balance);currency=true;continue
            end
            local grace=line:match("^G,(%d+)$")
            if grace then
                if not modern or p.grace~=0 or not integer(tonumber(grace),1,1000000000) then return nil,"invalid grace" end
                p.grace=tonumber(grace);continue
            end
            local demon=line:match("^[DH],(%x%x%x%x%x%x%x%x)$")
            if demon then
                local h=tonumber(demon,16)
                if not modern or not B.validHash(h) or p.angelic[h] or p.demonic[h] then return nil,"invalid ascension" end
                if line:sub(1,1)=="H" then p.angelic[h]=true else p.demonic[h]=true end;continue
            end
            local pl=line:match("^P,(%d+)$")
            if pl then
                pl=tonumber(pl)
                if packSeen or not integer(pl,0,B.packMax) then return nil,"invalid pack upgrade" end
                packSeen=true;p.packLevel=pl;continue
            end
            local origin,ak,ah,ac,ax,ay,az=line:match("^([QZ]),(%d+),(%x%x%x%x%x%x%x%x),(%d+),([%d%.%-]+),([%d%.%-]+),([%d%.%-]+)$")
            if ak then
                ak,ah,ac,ax,ay,az=tonumber(ak),tonumber(ah,16),tonumber(ac),tonumber(ax),tonumber(ay),tonumber(az)
                if not integer(ak,1,B.dropMax) or dropKeys[ak] or #p.ground>=B.dropMax or not B.validHash(ah) or not integer(ac,1,B.ammoLimit+200) or not B.validPosition(ax,ay,az) then return nil,"invalid ammo cache" end
                dropKeys[ak]=true;table.insert(p.ground,{key=ak,ammo=ah,count=ac,x=ax,y=ay,z=az,enemy=origin=="Z"});continue
            end
            local f,fp=line:match("^F,([01]),([01])$")
            if f then p.force=f=="1"; p.forcePaid=fp=="1"; if p.force and not p.forcePaid then return nil,"bad force state" end; continue end
            local eh,el,ep=line:match("^E,(%x%x%x%x%x%x%x%x),(%d+),(%d+)$")
            if eh then
                eh,el,ep=tonumber(eh,16),tonumber(el),tonumber(ep)
                if not B.validHash(eh) or not integer(el,0,B.armorMax) or not integer(ep,1,B.armorMax) or el>ep or p.weaponLevels[eh] then return nil,"invalid weapon level" end
                p.weaponLevels[eh]={level=el,paid=ep};continue
            end
            local lh,lb,ls,lx,ly,lz=line:match("^L,(%x%x%x%x%x%x%x%x),(%x%x%x%x%x%x%x%x),([gposm]),([%d%.%-]+),([%d%.%-]+),([%d%.%-]+)$")
            if lh then
                lh,lb,lx,ly,lz=tonumber(lh,16),tonumber(lb,16),tonumber(lx),tonumber(ly),tonumber(lz)
                if not B.validHash(lh) or not B.validHash(lb) or lh==lb or p.weaponLoot[lh] or not B.validPosition(lx,ly,lz) then return nil,"invalid weapon loot" end
                p.weaponLoot[lh]={base=lb,manual=ls=="m",state=ls=="m" and "g" or ls,x=lx,y=ly,z=lz};continue
            end
            local rh,rest=line:match("^R,(%x%x%x%x%x%x%x%x),(.+)$")
            if rh then
                local h=tonumber(rh,16); local r={}
                for v in rest:gmatch("[^,]+") do local n=tonumber(v); if not integer(n,0,20) then return nil,"bad workshop rank" end; table.insert(r,n) end
                if #r~=8 or p.weaponRanks[h] then return nil,"bad workshop record" end
                for i=1,4 do if r[i]>r[i+4] then return nil,"bad purchased rank" end end
                p.weaponRanks[h]=r; continue
            end
            local mk,amt,mx,my,mz=line:match("^M,(%d+),(%d+),([%d%.%-]+),([%d%.%-]+),([%d%.%-]+)$")
            if mk then
                mk,amt,mx,my,mz=tonumber(mk),tonumber(amt),tonumber(mx),tonumber(my),tonumber(mz)
                if not integer(mk,1,24) or not integer(amt,1,100000000) or not B.validPosition(mx,my,mz) or #p.cashDrops>=24 then return nil,"bad cash cache" end
                for _,g in ipairs(p.cashDrops) do if g.key==mk then return nil,"duplicate cash cache" end end
                table.insert(p.cashDrops,{key=mk,amount=amt,x=mx,y=my,z=mz}); continue
            end
            local id,num=string.match(line,"^S,([%a_]+),(%d+)$")
            if id then
                local d=B.byId[id]; local n=tonumber(num)
                if not d or p.supplies[id]~=nil or not integer(n,0,d.max) then return nil,"invalid supply entry" end
                p.supplies[id]=n
            else
                local hex,quantity=string.match(line,"^A,(%x%x%x%x%x%x%x%x),(%d+)$")
                if hex then
                    local h=tonumber(hex,16); local n=tonumber(quantity)
                    if not B.validHash(h) or p.ammo[h]~=nil or not integer(n,1,B.ammoLimit+200) or ntypes>=B.maxAmmoTypes then return nil,"invalid ammo entry" end
                    p.ammo[h]=n; ntypes+=1
                else
                    if line:sub(1,2)=="W," then
                        if weaponPrefsSeen then return nil,"duplicate weapon preferences" end
                        local v={}
                        for n in line:sub(3):gmatch("[^,]+") do
                            if not n:match("^[0-3]$") then return nil,"invalid weapon prefs" end
                            table.insert(v,tonumber(n))
                        end
                        if #v==3 then v={v[1],v[2],v[3],0,0,v[1],v[2],v[3],0,0,0,0} end
                        if #v~=12 or v[1]>1 or v[4]>1 or v[5]>1 or v[6]>1 or v[9]>1 or v[10]>1 or v[11]>1 or v[12]>1
                            or v[1]>v[6] or v[2]>v[7] or v[3]>v[8] or v[4]>v[9] or v[5]>v[10] then return nil,"invalid paid weapon prefs" end
                        p.weaponPrefs={explosive=v[1]==1,damage=v[2],rocket=v[3],lightning=v[4]==1,fire=v[5]==1}
                        p.paid={explosive=v[6]==1,damage=v[7],rocket=v[8],lightning=v[9]==1,fire=v[10]==1,slow=v[11]==1,ghost=v[12]==1}
                        weaponPrefsSeen=true; continue
                    end
                    local uh,uk,ul,uf,pl,pf=string.match(line,"^U,(%x%x%x%x%x%x%x%x),(%a+),(%d+),([01]),(%d+),([01])$")
                    if not uh then uh,uk,ul,uf=string.match(line,"^U,(%x%x%x%x%x%x%x%x),(%a+),(%d+),([01])$"); pl,pf=ul,uf end
                    if uh then
                        local h,l,flight,paidL,paidF=tonumber(uh,16),tonumber(ul),uf=="1",tonumber(pl),pf=="1"
                        if not B.validHash(h) or not B.upgradeKinds[uk] or not integer(l,0,B.upgradeCap(uk)) or not integer(paidL,0,B.upgradeCap(uk)) or l>paidL or (flight and not paidF)
                            or (paidF and uk~="feet") or (paidL==0 and not paidF) or p.paidKits[h] or upgradeCount>=B.upgradeMax then
                            return nil,"invalid clothing upgrade"
                        end
                        p.paidKits[h]={kind=uk,level=paidL,flight=paidF}
                        if l>0 or flight then p.upgrades[h]={kind=uk,level=l,flight=flight} end
                        upgradeCount+=1; continue
                    end
                    local k,d,c,x,y,z=string.match(line,"^D,(%d+),([%a_]+),(%d+),([%d%.%-]+),([%d%.%-]+),([%d%.%-]+)$")
                    if k then
                        k,c,x,y,z=tonumber(k),tonumber(c),tonumber(x),tonumber(y),tonumber(z)
                        if not integer(k,1,B.dropMax) or dropKeys[k] or #p.ground>=B.dropMax or not B.byId[d] or
                            not integer(c,1,B.stackMax) or not B.validPosition(x,y,z) then return nil,"invalid ground cache" end
                        dropKeys[k]=true
                        table.insert(p.ground,{key=k,id=d,count=c,x=x,y=y,z=z})
                        continue
                    end
                    local dir,h,b,t,q=string.match(line,"^J,(%a+),(%x%x%x%x%x%x%x%x),(%d+),(%d+),(%d+)$")
                    local hash=if h then tonumber(h,16) else nil
                    local before,target,qty=tonumber(b),tonumber(t),tonumber(q)
                    if p.pending or (dir~="deposit" and dir~="withdraw") or not B.validHash(hash) or
                        not integer(before,0,1000000) or not integer(target,0,1000000) or
                        not integer(qty,1,B.maxTransfer) or math.abs(target-before)~=qty or
                        (dir=="deposit" and target>=before) or (dir=="withdraw" and target<=before) then
                        return nil,"invalid transaction entry"
                    end
                    p.pending={dir=dir,hash=hash,before=before,target=target,qty=qty}
                end
            end
        end
    end
    local lootCount,ordinary=0,0
    for h,g in pairs(p.weaponLoot) do
        lootCount+=1;if not g.hunt then ordinary+=1 end
        if lootCount>B.frLootMax or ordinary>40 or not p.weaponRanks[h] then return nil,"invalid weapon loot ranks" end
    end
    if not Colony.valid(p) then return nil,"invalid colony or stash ledger" end
    if not Hideout.validate(p) then return nil,"invalid industrial ledger" end
    if Hideout.tank(p)>0 and Hideout.level(p,1)<1 then return nil,"fuel tank without power plant" end
    if not Contracts.valid(p) then return nil,"invalid contract ledger" end
    if p.frState and (p.frState.active>p.frState.serial or p.frState.cooldown>3600 or (p.frState.xpId==0 and p.frState.xpAmount~=0)) then return nil,"invalid hunt state" end
    if p.frStats and (p.frStats.highestPreset>6 or p.frStats.highestHealth>10000) then return nil,"invalid hunt statistics" end
    p.frStats=F.ledger(F.statKeys,p.frStats);p.frState=F.ledger(F.stateKeys,p.frState);p.frUsed=p.frUsed or {}
    for _,d in ipairs(B.supplies) do if p.supplies[d.id]==nil then if d.channel or d.sell~=nil then p.supplies[d.id]=0 else return nil,"missing supply entry" end end end
    if B.weight(p)>B.persistedCapacity(p) then return nil,"overweight blob" end
    if p.pending and p.pending.dir=="deposit" and ((p.ammo[p.pending.hash] or 0)+p.pending.qty>B.ammoLimit+200 or B.weight(p)+p.pending.qty*B.ammoWeight>B.persistedCapacity(p)) then return nil,"invalid reserved capacity" end
    if not I.validate(p) then return nil,"unowned active implant" end
    if modern and not currency then return nil,"missing Blessings" end
    return p
end
function B.rank(p,h)
    return p.weaponRanks[h] or {0,0,0,0,0,0,0,0}
end
function B.workshop(p,h,i,delta)
    if not B.validHash(h) or not integer(i,1,4) or math.abs(delta)~=1 then return nil end
    local r=table.clone(B.rank(p,h)); local n=math.clamp(r[i]+delta,0,20)
    if n==r[i] then return nil end
    local price=n>r[i+4] and (250+250*n) or 0
    r[i]=n; r[i+4]=math.max(n,r[i+4])
    local next=B.copy(p); next.weaponRanks[h]=r
    if #B.encode(next)>B.maxBytes then return nil end
    return next,price
end
function B.weaponLevel(p,h) return p and p.weaponLevels and p.weaponLevels[h] or {level=0,paid=0} end
function B.setWeaponLevel(p,h,delta)
    if not B.validHash(h) or not integer(math.abs(delta),1,50) then return nil end
    local old=B.weaponLevel(p,h);local level=math.clamp(old.level+delta,0,B.armorMax)
    if level==old.level then return nil end
    local n=B.copy(p);n.weaponLevels[h]={level=level,paid=math.max(old.paid,level)}
    return n,B.price("armor",old.paid,level)
end
local function rarityTotal(n)
    if n>=32 then return "LEGENDARY", {1,.75,.20,1}
    elseif n>=16 then return "ASCENDANT",{1,.35,.67,1}
    elseif n>=8 then return "ELITE",{.68,.35,1,1}
    elseif n>=4 then return "SPECIAL",{.28,.67,1,1}
    elseif n>=2 then return "ENHANCED",{.35,.87,.44,1}
    else return "STOCK",{.63,.67,.66,1} end
end
B.market={gold={1,.86,.39,1},cost=50,bonus=.15,sale=250,color={1,.14,.32,1},rates={STOCK=1,ENHANCED=2,SPECIAL=3,ELITE=5,ASCENDANT=7,LEGENDARY=10,ANGELIC=25,DEMONIC=25}}
function B.factor(p,h,project)
    return (project or (p and (p.demonic[h] or p.angelic[h]))) and 1+math.clamp(B.market.bonus,0,.5) or 1
end
function B.ascend(p,h,path)
    if not p or p.pending or not B.validHash(h) or p.demonic[h] or p.angelic[h] then return nil end
    if path~="Angelic" and path~="Demonic" then return nil end
    local key=path=="Angelic" and "grace" or "blessings"
    if p[key]<B.market.cost then return nil end
    local n=B.copy(p);n[key]=n[key]-B.market.cost
    n[path=="Angelic" and "angelic" or "demonic"][h]=true
    return n
end
function B.exchange(p,h)
    local name=B.rarity(p,h);return B.market.rates[name:match("^%a+")]
end
function B.exchangeGun(p,h,sacrifice)
    if not p or p.pending or not p.weaponLoot[h] or p.weaponLoot[h].state~="s" or (p.stashGuns and p.stashGuns[h]) then return nil end
    local n=B.copy(p)
    n.weaponLoot[h]=nil;n.weaponRanks[h]=nil;n.weaponLevels[h]=nil;n.demonic[h]=nil;n.angelic[h]=nil
    if sacrifice=="Angelic" then n.grace=n.grace+B.exchange(p,h)
    elseif sacrifice=="Demonic" then n.blessings=n.blessings+B.exchange(p,h)
    elseif sacrifice~=false then return nil end
    if n.grace>1000000000 or n.blessings>1000000000 then return nil end
    return n
end
function B.guide()
    local m=B.market;local rates={}
    for _,k in ipairs({"STOCK","ENHANCED","SPECIAL","ELITE","ASCENDANT","LEGENDARY","DEMONIC","ANGELIC"}) do table.insert(rates,k.." "..m.rates[k]) end
    return {"EXTRACT / PROFESSIONAL = ANGELIC GRACE     IRREDEEMABLE = DEMONIC BLESSINGS","Nearby > RMB or Y > Collect for trade. Sell for cash or sacrifice once. Favorites and native weapons are protected.",
    table.concat(rates,"   /   "),"ASCENSION / "..m.cost.." MATCHING CURRENCY",
    "Weapon Upgrades > Right twice. Permanent +"..math.floor(m.bonus*100+.5).."% damage. Keeps levels, ranks and talents.",
    "One path per gun. Angelic heals, restores Focus, stops stamina drain and adds lightning. Demonic burns foes and reflects hits.",
    "AMMUNITION / LIVE DELIVERY","Left and Right select preset, custom, weapon, type or all. Shared types count once. Review before confirming.",
    "Buy stores reserve boxes in Pack. Ammunition verifies live delivery. Unverified pools require a compatible carried gun.",
    "ZOMBIE LOOT / NEARBY","Ammo on each detected death. Weapon roll every 2–3 infected with drops enabled. Colored marks indicate rarity.",
    "Approach for details. Open Inventory > Nearby in pickup range. Enter claims directly. Use item options to trade."}
end
function B.rarity(p,h)
    if p.angelic and p.angelic[h] then return "ANGELIC",B.market.gold end
    if p.demonic and p.demonic[h] then return "DEMONIC",B.market.color end
    local r=B.rank(p,h);local n=r[1]+r[2]+r[3]+r[4];local level=B.weaponLevel(p,h).level
    local milestone=math.floor(level/50)
    if milestone>=5 then return "LEGENDARY +"..(milestone-4),{1,.75,.20,1} end
    return rarityTotal(math.max(n,({0,2,4,8,16})[milestone+1]))
end
function B.armorRarity(level)
    local milestone=math.floor(math.clamp(level or 0,0,B.armorMax)/50)
    if milestone>=5 then return "LEGENDARY +"..(milestone-4),{1,.75,.20,1} end
    local thresholds={0,2,4,8,16}
    local n=thresholds[milestone+1]
    return rarityTotal(n)
end
return B

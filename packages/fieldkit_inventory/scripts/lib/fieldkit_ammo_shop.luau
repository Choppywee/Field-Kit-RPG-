-- Original gameplay-only supply prices. Native weapon ammo types are the source
-- of truth; no guessed ammo hashes or duplicate shared-ammo purchases.
local S={}
local function validHash(h) return type(h)=="number" and h==math.floor(h) and h>0 and h<=4294967295 end
S.prices={pistols=2,revolvers=3,smgs=2,shotguns=4,rifles=4,snipers=8,heavy=10,explosives=65}
S.art={pistols="ammo_side",revolvers="ammo_revolver",smgs="ammo_smg",shotguns="ammo_shell",rifles="ammo_rifle",snipers="ammo_precision",heavy="ammo_heavy",explosives="ammo_throw"}
function S.rows(weapons,catalog,price)
    local seen,rows={},{}
    for _,w in pairs(weapons) do
        if type(w)=="table" and validHash(w.hash) and validHash(w.ammoType) and (w.kind=="side" or w.kind=="long" or w.kind=="throw") then
            local old=seen[w.ammoType]
            if not old or (old.stored and not w.stored) or (old.stored==w.stored and w.hash<old.hash) then seen[w.ammoType]=w end
        end
    end
    for h,w in pairs(seen) do
        local e=catalog[w.hash] or {}
        local cat=w.kind=="throw" and "explosives" or e.category or (w.kind=="side" and "pistols" or "rifles")
        local qty=w.kind=="throw" and 5 or 30
        local unit=S.prices[cat] or 4
        local label=type(w.label)=="string" and w.label~="" and w.label or ("Weapon "..string.format("%08X",w.hash))
        rows[#rows+1]={type="ammoshop",hash=h,weaponHash=w.hash,kind="ammo",category=cat,art=w.kind=="throw" and string.format("w%08X",w.hash) or S.art[cat] or "ammo",
            label=(w.kind=="throw" and label.." refill" or label.." ammo"),weaponLabel=label,qty=qty,baseUnit=unit,price=price({kind="ammo",id="ammo_cache",price=unit*qty}),throwable=w.kind=="throw"}
    end
    table.sort(rows,function(a,b) if a.throwable~=b.throwable then return a.throwable end;if a.label==b.label then return a.hash<b.hash end;return a.label<b.label end)
    return rows
end
function S.quote(item,room,price)
    if not item or not validHash(item.hash) or type(room)~="number" or room<1 then return nil end
    local qty=math.min(item.qty,math.floor(room))
    return qty,price({kind="ammo",id="ammo_cache",price=qty*item.baseUnit})
end
function S.find(hash,X,weapons)
    local items,seen={},{}
    local function check(w,verifiedCurrent)
        if not w or seen[w.hash] then return end
        local owned,carried=X.owned(w.hash)
        -- The current GUID can prove a locker item is actually drawn even
        -- when its inventory item hash and runtime weapon type differ.
        if (owned and carried or verifiedCurrent) and X.ammoTypeForWeapon(w,true)==hash then
            local entry=table.clone(w)
            if verifiedCurrent and X.workshopLiveWeapon then entry.nativeHash=X.workshopLiveWeapon.hash end
            items[#items+1]=entry;seen[w.hash]=true
        end
    end
    check(X.workshopLiveItem,X.workshopLiveItem~=nil)
    check(X.liveWeapon,false)
    for _,w in pairs(weapons) do
        if not seen[w.hash] and w.ammoType==hash then check(w,false) end
    end
    return items
end
function S.capacity(call,player,hash,items)
    local b=buffer.create(4)
    local ok,r=call("WEAPON::GET_MAX_AMMO_BY_TYPE","h,buf,u32->b",player,b,hash)
    if ok and r==true then
        local n=buffer.readi32(b,0)
        if n>0 and n<=1000000 then return n,"type" end
    end
    for _,w in ipairs(items) do
        for _,h in ipairs({w.nativeHash or w.hash,w.hash}) do
            local out=buffer.create(4)
            local a,yes=call("WEAPON::GET_MAX_AMMO","h,buf,u32->b",player,out,h)
            if a and yes==true then
                local n=buffer.readi32(out,0)
                if n>0 and n<=1000000 then return n,"weapon "..w.label end
            end
            if h==w.hash then break end
        end
    end
    -- The SDK example also exposes the weapon's real magazine capacity.
    -- If reserve-capacity queries fail, fill at most one verified magazine
    -- worth of total ammo; never invent a reserve capacity or overfill it.
    for _,w in ipairs(items) do
        if w.kind=="side" or w.kind=="long" then
            local okClip,clip=call("WEAPON::GET_MAX_AMMO_IN_CLIP","h,u32->i32",player,w.nativeHash or w.hash)
            if okClip and type(clip)=="number" and clip>0 and clip<=500 and clip==math.floor(clip) then
                return clip,"verified magazine minimum"
            end
        end
    end
    return nil
end
function S.nextAuto(X,reserve,dt)
    X.autoAmmoClock=(X.autoAmmoClock or 0)+dt
    if X.autoAmmoClock<0.25 then return end
    X.autoAmmoClock=0
    local done=X.autoAmmoDone or {};X.autoAmmoDone=done
    local hash=X.autoAmmoPriority;X.autoAmmoPriority=nil
    if not hash or done[hash] or (reserve[hash] or 0)<=0 then
        hash=nil
        for h,n in pairs(reserve) do if n>0 and not done[h] and (not hash or h<hash) then hash=h end end
    end
    if not hash then return end
    -- Protect against retry loops on a full capacity, unsupported native or
    -- locker-only item. Next purchase/equip/visit may retry a fresh transfer.
    done[hash]=true
    return hash
end
return S

-- Permanent FieldKit entitlements. Native outfit data and weapon IDs stay untouched.
local G={prices={helmet=3500,armor=8500,nvg=12500},zones=6,minimum=100}
-- Local keys only. No synthetic hash may enter an outfit collection.
G.named={}
local byId={}
local function define(h,kind,name,price,pct)
    local id=tostring(h)
    local item={named=true,type="clothing",hash=h,kit=h,kind=kind,id=id,art=kind,
        label=name..(kind=="armor" and " Armor Kit" or kind=="helmet" and " Helmet" or " Gloves"),price=price,protection=pct}
    table.insert(G.named,item)
    byId[id]=item
end
define(0x7F010101,"helmet","Scout",12000,4)
define(0x7F010102,"helmet","Vanguard",35000,7)
define(0x7F010103,"helmet","Blackout",90000,10)
define(0x7F010104,"helmet","Crown of Ash",225000,14)
define(0x7F010201,"armor","Patrol",25000,8)
define(0x7F010202,"armor","Bulwark",75000,13)
define(0x7F010203,"armor","Ironclad",175000,19)
define(0x7F010204,"armor","Last Bastion",450000,26)
define(0x7F010301,"hands","Scout",3050,2)
define(0x7F010302,"hands","Vanguard",4700,3)
define(0x7F010303,"hands","Blackout",7450,3)
define(0x7F010304,"hands","Cinder",11300,4)
define(0x7F010305,"hands","Steelweave",16250,4)
define(0x7F010306,"hands","Sentinel",22300,5)
define(0x7F010307,"hands","Phantom",29450,5)
define(0x7F010308,"hands","Warden",37700,6)
define(0x7F010309,"hands","Nomad",47050,6)
define(0x7F01030A,"hands","Havoc",57500,7)
define(0x7F01030B,"hands","Ranger",69050,7)
define(0x7F01030C,"hands","Specter",81700,8)
define(0x7F01030D,"hands","Titan",95450,8)
define(0x7F01030E,"hands","Ironclad",110300,9)
define(0x7F01030F,"hands","Stormguard",126250,9)
define(0x7F010310,"hands","Emberguard",143300,10)
define(0x7F010311,"hands","Nightfall",161450,10)
define(0x7F010312,"hands","Seraph",180700,11)
define(0x7F010313,"hands","Abyss",201050,11)
define(0x7F010314,"hands","Last Bastion",222500,12)
for _,m in ipairs(require("@/fieldkit_radiation").masks) do
    local item={named=true,type="clothing",hash=m.hash,kit=m.hash,kind="facemask",id=m.id,art=m.art,label=m.name,price=m.price,protection=0,filterCapacity=m.capacity}
    table.insert(G.named,item);byId[m.id]=item
end
-- FieldKit-only equipment, persisted by the existing entitlement ledger.
local function accessory(hash,kind,label,price,set,desc,art)
    local id=tostring(hash)
    local item={named=true,type="clothing",hash=hash,kit=hash,kind=kind,id=id,art=art or "misc",label=label,price=price,protection=0,set=set,description=desc,rarity=set and "Set" or "Legendary",fall=kind=="feet"}
    G.named[#G.named+1]=item;byId[id]=item
end
accessory(0x7F010601,"feet","Skyfall Treads",1000000,nil,"Fall protection while falling and briefly on landing.","skyfall")
accessory(0x7F010602,"feet","Gravitas Boots",1000000,nil,"Fall protection while falling and briefly on landing.","gravitas")
accessory(0x7F010603,"feet","Seraph Striders",1000000,nil,"Fall protection while falling and briefly on landing.","seraph")
local sets={
    {"Eternal Covenant",{"Covenant Signet","Covenant Seal","Eternal Pendant"},{750000,750000,1500000},"2 pieces: +25% max health. 3 pieces: +50% max stamina, 20% damage reduction."},
    {"Black Lazarus",{"Obsidian Vow","Void Circuit","Lazarus Reliquary"},{1000000,1000000,2000000},"2 pieces: +20% accuracy. 3 pieces: +0.5 focus/sec, 15% damage reduction."},
}
for i,set in ipairs(sets) do
    for j,slot in ipairs({"leftRing","rightRing","necklace"}) do
        accessory(0x7F010500+i*16+j,slot,set[2][j],set[3][j],set[1],set[4],({{"covenant_signet","covenant_seal","eternal_pendant"},{"obsidian_vow","void_circuit","lazarus_reliquary"}})[i][j])
    end
end
function G.new(host,call,notice,catalog,model)
    local g={dropped={},equipped={},owned={},names={},catalog={},elapsed=0}
    for hash,kind in pairs(catalog.clothing) do
        if G.prices[kind] and kind~="nvg" then table.insert(g.catalog,{kind=kind,hash=hash}) end
    end
    table.sort(g.catalog,function(a,b)return a.hash<b.hash end)
    function g:off()
        if self.changed then
            local ok=call("GRAPHICS::SET_NIGHTVISION","b->",false)
            if ok then self.changed=nil end
        end
        self.on=false;self.tint=false
    end
    function g:bind(character)
        self:releaseFall();self:off();self.edit=nil;self.dropped={};self.equipped={};self.owned={};self.names={};self.key=nil;self.floor=nil;self.kit=nil;self.falling=false;self.fallTime=0
        if not character or character==0 then return end
        local key=string.format("gear108_%08X",character)
        local ok,v=pcall(host.storage.get,key)
        if not ok or (v~=nil and type(v)~="table") then return end
        self.key=key
        if v then
            if type(v.owned)=="table" then
                for h,b in pairs(v.owned) do if b==true and (h=="nvg" or byId[h] or G.prices[catalog.clothing[tonumber(h)]]) then self.owned[h]=true end end
            end
            if type(v.dropped)=="table" then
                for id,q in pairs(v.dropped) do
                    if byId[id] and not self.owned[id] and type(q)=="table" and type(q.x)=="number" and type(q.y)=="number" and type(q.z)=="number" then self.dropped[id]=q end
                end
            end
            if type(v.equipped)=="table" then
                for slot,id in pairs(v.equipped) do
                    if self.owned[id] and byId[id] and byId[id].kind==slot then self.equipped[slot]=id end
                end
            end
            if type(v.names)=="table" then
                for h,n in pairs(v.names) do if type(n)=="string" and #n<=22 and n:match("^[%w %-]+$") then self.names[h]=n end end
            end
        end
    end
    function g:write(field,k,value)
        if not self.key then return false end
        local old=self[field][k];self[field][k]=value
        local ok,result=pcall(host.storage.set,self.key,{dropped=table.clone(self.dropped),owned=table.clone(self.owned),names=table.clone(self.names),equipped=table.clone(self.equipped)})
        if not ok or result~=true then self[field][k]=old;return false end
        return true
    end
    function g:cache(rows,B,x,y,z)
        for id,pos in pairs(self.dropped) do
            if B.near(pos,x,y,z) then
                local item=table.clone(byId[id]);item.type="gearcache";item.count=1
                table.insert(rows,item)
            end
        end
    end
    function g:transfer(item,B,state,x,y,z)
        local id=item.id;local t=byId[id]
        if not self.key or not t or not B.validPosition(x,y,z) then return false end
        local pos=self.dropped[id]
        local pickup=item.type=="gearcache"
        if pickup then
            if not pos or not B.near(pos,x,y,z) or self.owned[id] then return false end
            self.dropped[id]=nil
        else
            if not self.owned[id] or pos or self.equipped[t.kind]==id then return false end
            self.dropped[id]={x=x,y=y,z=z}
        end
        if not self:write("owned",id,pickup or nil) then self.dropped[id]=pos;return false end
        state.clothes[t.hash]=pickup and t or nil
        return true
    end
    function g:wear(item,remove)
        if not self.owned[item.id] or not byId[item.id] then return false end
        local id=item.id
        if remove or self.equipped[item.kind]==id then
            if self.equipped[item.kind]~=id then return false end
            id=nil
        end
        if not self:write("equipped",item.kind,id) then notice("Equipment save failed");return false end
        notice(item.label..(id and " equipped" or " removed"))
        return true
    end
    function g:overlay(worn)
        local out={}
        for _,v in ipairs(worn) do if not v.named and not self.equipped[v.kind] then table.insert(out,v) end end
        for _,kind in ipairs({"helmet","armor","hands","facemask","feet","leftRing","rightRing","necklace"}) do
            local t=byId[self.equipped[kind]]
            if t then table.insert(out,t) end
        end
        return out
    end
    function g:setCount(name)
        local n=0
        for _,slot in ipairs({"leftRing","rightRing","necklace"}) do
            local t=byId[self.equipped[slot]]
            if t and t.set==name and self.owned[t.id] then n+=1 end
        end
        return n
    end
    function g:mods(m)
        local a,b=self:setCount("Eternal Covenant"),self:setCount("Black Lazarus")
        if a>=2 then m.maxHealth=(m.maxHealth or 0)+.25 end
        if a==3 then m.maxStamina=(m.maxStamina or 0)+.5 end
        if b>=2 then m.accuracy=1-(1-(m.accuracy or 0))*.8 end
        if b==3 then m.focus=(m.focus or 0)+.5 end
    end
    function g:releaseFall()
        self.falling=false;self.fallTime=0
        local h=self.fallProtected
        if not h then return true end
        if host.native and host.native.handle_valid and not host.native.handle_valid(h) then self.fallProtected=nil;return true end
        local ok,v=call("ENTITY::GET_ENTITY_CAN_BE_DAMAGED","h->b",h)
        if ok and v==true then self.fallProtected=nil;return true end
        if ok and v==false and call("ENTITY::SET_ENTITY_CAN_BE_DAMAGED","h,b->",h,true) then
            local yes,restored=call("ENTITY::GET_ENTITY_CAN_BE_DAMAGED","h->b",h)
            if yes and restored==true then self.fallProtected=nil;return true end
        end
        return false
    end
    function g:fall(ped,enabled,dt)
        local footwear=byId[self.equipped.feet]
        if not enabled or not footwear or not footwear.fall or not self.owned[self.equipped.feet] or not ped then self:releaseFall();return false end
        if self.fallPed~=ped then
            if not self:releaseFall() then return false end
            self.fallPed=ped
        end
        local vehicle,inVehicle=call("PED::IS_PED_IN_ANY_VEHICLE","h,b,b,b->b",ped,false,false,false)
        local swim,swimming=call("PED::IS_PED_SWIMMING","h->b",ped)
        if (vehicle and inVehicle==true) or (swim and swimming==true) then self:releaseFall();return false end
        local ok,f=call("PED::IS_PED_FALLING","h->b",ped)
        local air,inAir=call("ENTITY::IS_ENTITY_IN_AIR","h->b",ped)
        local v,x,y,z=call("ENTITY::GET_ENTITY_VELOCITY","h,i32->v3",ped,-1)
        local height,h=call("ENTITY::GET_ENTITY_HEIGHT_ABOVE_GROUND","h->f32",ped)
        local descending=v and type(z)=="number" and z==z and z< -1.2
        local airborne=air and inAir==true
        local high=height and type(h)=="number" and h==h and h>1.4
        local falling=ok and f==true or descending and (airborne or high)
        -- Arm before impact even if the movement flag drops during ragdoll
        -- or while coming off a wall. Do not depend on UI or armor settings.
        self.fallTime=falling and .75 or math.max(0,(self.fallTime or 0)-dt)
        self.falling=falling or self.fallTime>0
        if not self.falling then self:releaseFall();return false end
        local a,damageable=call("ENTITY::GET_ENTITY_CAN_BE_DAMAGED","h->b",ped)
        if a and damageable==true then
            -- Record ownership before changing the flag; restore even after
            -- a refused readback. Preserve an already protected player.
            self.fallProtected=ped
            call("ENTITY::SET_ENTITY_CAN_BE_DAMAGED","h,b->",ped,false)
        end
        -- A physics safeguard independent of the damage modifier. Preserve
        -- horizontal velocity; cap only downward movement during a fall.
        if descending and z< -7.5 and type(x)=="number" and x==x and type(y)=="number" and y==y and math.abs(x)<10000 and math.abs(y)<10000 then
            call("ENTITY::SET_ENTITY_VELOCITY","h,v3->",ped,x,y,-7.5)
        end
        return true
    end
    function g:resistance()
        local a,b,g=byId[self.equipped.helmet],byId[self.equipped.armor],byId[self.equipped.hands]
        return 1-(1-(a and a.protection or 0)/100)*(1-(b and b.protection or 0)/100)*(1-(g and g.protection or 0)/100)*(self:setCount("Eternal Covenant")==3 and .8 or 1)*(self:setCount("Black Lazarus")==3 and .85 or 1)
    end
    function g:buy(row,X)
        local def=byId[row.id]
        if def and (def.hash~=row.hash or def.kind~=row.kind) then return false end
        if self.key~=row.owner or not self.key or self.owned[row.id] or self.dropped[row.id] or row.price~=(def and def.price or G.prices[row.kind]) then return false end
        local receipt=X.debit(row.price)
        if not receipt then return false end
        if not self:write("owned",row.id,true) then
            notice(X.refund(receipt) and "Gear save refused. Refunded" or "Gear save failed. Check balance")
            return false
        end
        notice(row.label.." purchased / Loadout")
        return true
    end
    function g:goods(rows,state,resolve)
        if not self.key then return rows end
        local seen={}
        for _,t in pairs(state.clothes) do seen[t.kit]=true end
        for _,t in ipairs(state.worn) do seen[t.kit]=true end
        local function offer(kind,h,id,label)
            if not self.owned[id] then
                table.insert(rows,{type="equipment",hash=h,kind=kind,id=id,price=G.prices[kind],label=label,owner=self.key,art=kind=="nvg" and "eyes" or string.format("c%08X",h)})
            end
        end
        offer("nvg",0,"nvg","NVG / Night vision")
        for _,e in ipairs(self.catalog) do
            local item=resolve(e.hash)
            if item and not seen[item.kit] then
                seen[item.kit]=true
                offer(e.kind,e.hash,tostring(e.hash),item.label)
            end
        end
        for _,t in ipairs(G.named) do
            if not self.owned[t.id] and not self.dropped[t.id] and not catalog.clothing[t.hash] then
                local row=table.clone(t)
                row.type="equipment";row.owner=self.key;row.label="Named / "..t.label
                table.insert(rows,row)
            end
        end
        return rows
    end
    function g:merge(state,resolve)
        for h in pairs(self.owned) do
            local id=tonumber(h)
            if id and not state.clothes[id] then state.clothes[id]=byId[h] or resolve(id) end
        end
    end
    function g:toggle()
        if not self.owned.nvg then notice("Buy NVG in Shop / Buy");return end
        if self.on then self:off();notice("Night vision off");return end
        self.on=true
        local ok,active=call("GRAPHICS::GET_USINGNIGHTVISION","->b")
        if ok and active==false then
            self.changed=call("GRAPHICS::SET_NIGHTVISION","b->",true)
        end
        self.tint=true;self.elapsed=1
        notice("Night vision on")
    end
    function g:tick(dt,ped,c,state,ready)
        if not c.clothing then self:off();self.kit=nil;return end
        self.elapsed=self.elapsed+dt
        if self.elapsed<.15 then return end
        self.elapsed=0
        if self.on then
            local ok,v=call("GRAPHICS::GET_USINGNIGHTVISION","->b")
            self.tint=not(ok and v==true)
        end
        if not ready then return end
        local vest=model.slotItem(state,"armor")
        if not vest or vest.named or not c.unbreakable then self.kit=nil;self.floor=nil;self.warning=nil;return end
        local ok,total=call("PED::_GET_PED_TOTAL_ARMOUR","h->f32",ped)
        if not ok or type(total)~="number" or total<0 or total>100000 or total~=total then self.warning=true;return end
        if self.kit~=vest.kit then self.kit=vest.kit;self.floor=math.max(G.minimum,total);self.warning=nil;self.retry=0 end
        self.floor=math.max(self.floor,total)
        if total+.1>=self.floor then self.warning=nil;self.retry=0;return end
        if self.retry>0 then self.retry=self.retry-1;return end
        -- VISE 1.0 helper signature. SET_PED_ARMOUR is unrelated on this build.
        for zone=0,G.zones-1 do
            if not call("PED::_FORCE_SET_PED_ARMOUR_ON_BODY_PART","h,f32,i32,b->",ped,self.floor/G.zones,zone,false) then break end
        end
        local yes,value=call("PED::_GET_PED_TOTAL_ARMOUR","h->f32",ped)
        self.warning=not(yes and type(value)=="number" and value+.1>=self.floor)
        if self.warning then self.retry=30 end
    end
    function g:renameInput(key,pad)
        local e=self.edit
        if key("ESCAPE") or pad("B") then self.edit=nil;return end
        if key("ENTER") or pad("A") then
            local v=e.text:match("^%s*(.-)%s*$")
            if e.done then if e.done(v) then self.edit=nil end;return end
            if self:write("names",e.id,v~="" and v or nil) then notice("Name saved");self.edit=nil else notice("Name save failed") end
            return
        end
        local chars="ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 -"
        if key("BACKSPACE") or pad("X") then e.text=e.text:sub(1,-2)
        elseif pad("DPAD_LEFT") or pad("DPAD_RIGHT") then e.i=(e.i-1+(pad("DPAD_LEFT") and -1 or 1))%#chars+1
        elseif #e.text<22 then
            if pad("Y") then e.text=e.text..chars:sub(e.i,e.i)
            elseif key("SPACE") then e.text=e.text.." "
            else for i=1,36 do if key(chars:byte(i)) then e.text=e.text..chars:sub(i,i);break end end end
        end
        e.letter=chars:sub(e.i,e.i)
    end
    return g
end
return G

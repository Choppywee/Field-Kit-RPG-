-- FieldKit: state-only inventory model. Game ownership remains authoritative.
local M = {}
M.slots = {
    {id="primary",label="PRIMARY",kind="long"}, {id="secondary",label="SECONDARY",kind="long"},
    {id="sidearm",label="SIDEARM",kind="side"}, {id="backup",label="BACKUP",kind="side"},
    {id="melee",label="MELEE",kind="melee"}, {id="throwable",label="THROWABLE",kind="throw"},
    {id="head",label="HEADWEAR",kind="head"}, {id="helmet",label="HELMET",kind="helmet"},
    {id="top",label="TOP",kind="top"}, {id="outer",label="OUTERWEAR",kind="outer"},
    {id="armor",label="BODY ARMOR",kind="armor"}, {id="pack",label="BAG",kind="pack"},
    {id="legs",label="LEGS",kind="legs"}, {id="feet",label="FOOTWEAR",kind="feet"},
    {id="hands",label="GLOVES",kind="hands"}, {id="face",label="FACE",kind="face"},
    {id="eyes",label="EYEWEAR",kind="eyes"}, {id="socks",label="SOCKS",kind="socks"},
    {id="neck",label="NECK",kind="neck"}, {id="wrist",label="WRIST / RINGS",kind="wrist"},
    {id="ears",label="EARWEAR",kind="ears"}, {id="outfit",label="FULL OUTFIT",kind="outfit"},
}
table.insert(M.slots,{id="nvg",label="NVG",kind="nvg"})
table.insert(M.slots,{id="facemask",label="FACE MASK",kind="facemask"})
for _,slot in ipairs({{"leftRing","LEFT RING"},{"rightRing","RIGHT RING"},{"necklace","NECKLACE"}}) do table.insert(M.slots,{id=slot[1],label=slot[2],kind=slot[1]}) end
M.labels = {long="Long gun",side="Sidearm",melee="Melee",throw="Throwable",utility="Utility",
  top="Top",outer="Outerwear",armor="Armor",pack="Bag",legs="Legwear",feet="Footwear",head="Headwear",
  helmet="Helmet",hands="Gloves",face="Facewear",facemask="Respirator",eyes="Eyewear",socks="Socks",neck="Neckwear",
  leftRing="Left ring",rightRing="Right ring",necklace="Necklace",wrist="Accessory",ears="Earwear",outfit="Outfit",other="Other clothing"}
M.weaponLabels = {pistols="Pistol",revolvers="Revolver",smgs="SMG",shotguns="Shotgun",rifles="Rifle",
  snipers="Precision rifle",heavy="Heavy weapon",explosives="Throwable",melee="Melee weapon",tools_sports="Tool"}
function M.new()
    return {weapons={}, clothes={}, worn={}, assigned={}, dismissed={}, active=0, armor=nil, maxArmor=nil}
end
function M.findSlot(id)
    for _,s in ipairs(M.slots) do if s.id==id then return s end end
    return nil
end
function M.slotItem(state,id)
    local slot=M.findSlot(id)
    if not slot then return nil end
    local hash=state.assigned[id]
    if hash then return state.weapons[hash] end
    for _, item in ipairs(state.worn) do if item.kind==slot.kind and item.type=="clothing" then return item end end
    return nil
end
function M.assign(state,hash,preferred)
    local item=state.weapons[hash]
    if not item then return nil end
    local existing=nil
    for id,h in pairs(state.assigned) do if h==hash then existing=id end end
    local target=nil
    if preferred then
        local s=M.findSlot(preferred)
        if not s or s.kind~=item.kind then return nil end
        target=preferred
    elseif existing then
        return existing
    else
        for _,s in ipairs(M.slots) do
            if s.kind==item.kind and not state.assigned[s.id] then target=s.id break end
        end
        if not target then
            for _,s in ipairs(M.slots) do if s.kind==item.kind then target=s.id break end end
        end
    end
    if not target then return nil end
    if existing then state.assigned[existing]=nil end
    local displaced=state.assigned[target]
    if displaced and displaced~=hash then state.dismissed[displaced]=true end
    state.assigned[target]=hash
    state.dismissed[hash]=nil
    return target
end
function M.clearSlot(state,id)
    local h=state.assigned[id]
    if not h then return false end
    state.assigned[id]=nil
    state.dismissed[h]=true
    return true
end
function M.reconcile(state)
    for id,h in pairs(state.assigned) do
        if not state.weapons[h] then state.assigned[id]=nil end
    end
    local hashes={}
    for h,_ in pairs(state.weapons) do table.insert(hashes,h) end
    table.sort(hashes)
    for _,h in ipairs(hashes) do
        local item=state.weapons[h]
        local assigned=false
        for _,v in pairs(state.assigned) do if v==h then assigned=true break end end
        if not assigned and not state.dismissed[h] then
            for _,s in ipairs(M.slots) do
                if s.kind==item.kind and not state.assigned[s.id] then
                    state.assigned[s.id]=h
                    break
                end
            end
        end
    end
end
function M.isAssigned(state,hash)
    for id,h in pairs(state.assigned) do if h==hash then return id end end
    return nil
end
function M.isWorn(state,item)
    if not item or item.type~="clothing" then return false end
    for _,w in ipairs(state.worn) do if w.kit==item.kit then return true end end
    return false
end
function M.items(state,filter)
    local list={}
    if filter~="Clothing" then
        for _,w in pairs(state.weapons) do table.insert(list,w) end
    end
    if filter~="Weapons" then
        for _,c in pairs(state.clothes) do
            if filter~="Armor" or c.kind=="armor" or c.kind=="helmet" or c.kind=="facemask" then table.insert(list,c) end
        end
        for _,w in ipairs(state.worn) do
            local exists=false
            for _,c in pairs(state.clothes) do if c.kit==w.kit then exists=true break end end
            if not exists and (filter~="Armor" or w.kind=="armor" or w.kind=="helmet" or w.kind=="facemask") then table.insert(list,w) end
        end
    end
    if filter=="Armor" then
        for i=#list,1,-1 do if list[i].type=="weapon" then table.remove(list,i) end end
    end
    table.sort(list,function(a,b)
        if a.type~=b.type then return a.type=="weapon" end
        if a.label~=b.label then return a.label<b.label end
        return a.hash<b.hash
    end)
    return list
end
return M

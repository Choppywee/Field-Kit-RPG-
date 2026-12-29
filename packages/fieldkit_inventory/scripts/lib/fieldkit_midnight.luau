-- Layout navigation is independent of Model.slots order.
local M={weapons={1,2,3,4,5,6},armor={8,23,11,24},clothes={7,9,10,15,13,14,12,16,17,18,19,20,21,22,25,26,27}}
local mint={.46,.98,.73,1}
local ink={.025,.033,.045,.97}
local card={.055,.069,.083,.97}
local active={.067,.135,.115,1}
local white={.94,.965,.98,1}
local muted={.63,.7,.74,1}
local blue={.49,.78,1,1}
function M.move(idx,dx,dy)
    local i=table.find(M.weapons,idx)
    if i then
        if dx>0 then return i==1 and 8 or M.clothes[i-1] end
        return M.weapons[math.clamp(i+dy,1,6)]
    end
    i=table.find(M.armor,idx)
    if i then
        if dy>0 then return M.clothes[1] end
        if dx<0 and i==1 then return 1 end
        return M.armor[math.clamp(i+dx,1,#M.armor)]
    end
    i=table.find(M.clothes,idx) or 1
    if dx<0 then return math.min(6,i+1) end
    if dy<0 and i==1 then return 8 end
    return M.clothes[math.clamp(i+dy,1,#M.clothes)]
end
function M.draw(a)
    local rect,txt=a.rect,a.txt
    local function label(x,y,s,n,c,b)txt(x,y,tostring(s),n,c or white,true,b or 0)end
    local function tile(x,y,w,h,sel)
        rect(x,y,w,h,sel and mint or {.14,.17,.19,1},7)
        local pad=sel and 2 or 1
        rect(x+pad,y+pad,w-pad*2,h-pad*2,sel and active or card,6)
    end
    local function name(t)return t and a.gear.names[tostring(t.hash)] and t.type=="weapon" and a.gear.names[tostring(t.hash)] or (t and t.label or "Empty") end
    rect(33,32,1534,835,ink,12)
    label(60,55,"LIVE INVENTORY",24)
    label(355,62,"HP  "..(a.hp or "-").." / "..(a.max or "-").."      ARMOR  "..(a.state.armor and math.floor(a.state.armor) or "-"),16,muted)
    label(1535,58,a.weight.."      |      $"..tostring(a.cash or "--"),18,mint,2)
    local tw=1480/#a.filters
    for i,t in ipairs(a.filters) do
        local x=60+(i-1)*tw
        local sel=i==a.filter
        label(x+tw/2,110,t:upper(),15,sel and mint or white,1)
        if sel then rect(x+6,138,tw-12,3,mint,1) end
    end
    if a.load then
        local function item(i)return a.model.slotItem(a.state,a.model.slots[i].id)end
        local function row(i,x,y,w,h)
            local t=item(i)
            tile(x,y,w,h,i==a.slot)
            if t then a.art(t,x+8,y+3,h-6,mint) end
            label(x+h+18,y+8,a.model.slots[i].label,13,muted)
            label(x+h+18,y+27,a.trim(name(t),27),18,t and (t.set and {.23,.95,.79,1} or white) or muted)
            if t and t.ammo then label(x+w-15,y+10,t.ammo.." OH",14,mint,2) end
        end
        label(60,165,"Weapons",24)
        for j,i in ipairs(M.weapons) do row(i,60,214+(j-1)*96,470,88) end
        rect(548,159,467,621,card,8)
        label(570,178,"Loadout",24)
        local chosen=item(a.slot)
        if a.slot==23 then
            label(780,338,"NVG",54,a.gear.on and mint or muted,1)
            label(780,427,a.gear.on and "Night vision active" or "Night vision off",18,mint,1)
        elseif chosen then a.art(chosen,637,243,288,mint)
        else label(780,359,"Empty slot",25,muted,1) end
        label(780,548,a.trim(a.slot==23 and "Night vision goggles" or name(chosen),29),22,chosen and chosen.set and {.23,.95,.79,1} or white,1)
        if chosen and chosen.set then label(780,575,chosen.set.." / "..a.gear:setCount(chosen.set).."/3",14,mint,1) end
        label(780,592,a.slot==24 and a.rad and (chosen and a.rad:maskInfo() or "Select to browse respirators") or a.slot==23 and (a.gear.owned.nvg and "Enter / A   Switch on or off" or "Enter / A   Visit Shop") or chosen and a.status(chosen).."    /    Y or RMB to swap" or "Select to browse",16,mint,1)
        label(575,660,"Health",16);label(985,660,(a.hp or "--").." / "..(a.max or "--"),16,mint,2)
        rect(575,687,410,6,ink,3)
        if a.hp and a.max and a.max>0 then rect(575,687,410*math.clamp(a.hp/a.max,0,1),6,mint,3) end
        label(575,710,"Armor",16);label(985,710,a.state.armor and math.floor(a.state.armor) or "--",16,blue,2)
        if a.gear.floor then rect(575,740,410*math.clamp((a.state.armor or 0)/a.gear.floor,0,1),6,blue,3) end
        label(1034,165,"Armor",24)
        local reduction=a.gear:resistance()
        label(1535,172,reduction>0 and string.format("Named gear  /  %.1f%% DR",100*reduction) or a.gear.warning and "Check armor" or a.gear.floor and "Unbreakable" or "",15,mint,2)
        for j,i in ipairs(M.armor) do
            local x=1035+(j-1)*126
            tile(x,215,118,140,a.slot==i)
            local t=item(i)
            if i==23 then
                for _,offset in ipairs({20,62}) do
                    rect(x+offset,252,36,44,muted,11);rect(x+offset+3,256,30,36,ink,10);rect(x+offset+8,266,20,20,a.gear.on and mint or muted,9)
                end
            elseif t then a.art(t,x+15,229,88,mint) end
            label(x+59,324,i==23 and (a.gear.owned.nvg and (a.gear.on and "NVG ON" or "NVG OFF") or "NVG / SHOP") or a.model.slots[i].label,13,mint,1)
            if i==24 and a.rad and t then label(x+59,339,a.rad:maskInfo(),10,mint,1) end
        end
        label(1035,372,"Clothing",22)
        local first=math.clamp((table.find(M.clothes,a.slot) or 1)-5,1,#M.clothes-5)
        label(1535,376,first.." - "..(first+5).." / "..#M.clothes,14,muted,2)
        for j=0,5 do row(M.clothes[first+j],1035,411+j*62,500,57) end
        return
    end
    label(60,162,a.search~="" and "SEARCH: "..a.search or a.filters[a.filter],21,mint)
    label(943,166,a.sort.."    /    "..a.page.." of "..math.max(1,math.ceil(#a.items/9)),15,muted,2)
    for i=0,8 do
        local k=(a.page-1)*9+i+1
        local t=a.items[k]
        if t then
            local x=60+(i%3)*299;local y=207+math.floor(i/3)*194
            tile(x,y,288,184,k==a.cursor)
            local rarity,col=a.rarity(t)
            if rarity then label(x+273,y+11,rarity,12,col,2) end
            if a.favorite(t) then label(x+12,y+10,"FAV",12,mint) end
            a.art(t,x+83,y+9,122,mint)
            label(x+15,y+132,a.trim(name(t),25),17)
            label(x+15,y+157,a.trim(a.status(t)..(t.ammo and " / "..t.ammo or ""),32),13,k==a.cursor and mint or muted)
        end
    end
    local t=a.items[a.cursor]
    rect(970,158,570,622,card,10)
    if not t then label(999,205,a.empty,17,muted);return end
    label(998,181,a.trim(name(t),32),24)
    local tier,col=a.rarity(t)
    label(998,222,tier or a.status(t),15,col or mint)
    if t.type=="weapon" then
        label(1514,222,"Level "..a.level.."  /  "..a.trim(t.label,25),15,muted,2)
    end
    a.art(t,1154,247,202,mint)
    label(997,458,a.status(t),15,mint)
    label(997,485,a.trim(a.detail,57),15,white)
    label(997,510,a.trim(a.upgrade,56),14,mint)
    if a.rank then
        for j,s in ipairs({"Damage","Fire rate","Accuracy","Power range"}) do
            local y=543+(j-1)*25
            label(997,y,s,14,muted);rect(1115,y+6,285,6,ink,2)
            if j~=2 and a.rank[j]>0 then rect(1115,y+6,285*a.rank[j]/20,6,mint,2) end
            label(1510,y,j==2 and "Stock" or "+"..a.rank[j].." / 20",14,white,2)
        end
    end
    rect(994,662,520,42,mint,5)
    label(1254,673,a.trim(a.one,49),16,ink,1)
    label(997,717,a.trim(a.two,57),14,muted)
    label(997,747,t.type=="weapon" and "Y / RMB   Rename or upgrade" or a.extra,14,mint)
end
return M

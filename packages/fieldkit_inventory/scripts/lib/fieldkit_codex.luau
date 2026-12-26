-- Read-only browser of the actual character and equipment registries.
local D={page=1,index=1,names={"ASCENSION","CHARACTER","WEAPONS","CLOTHING","FRACTURED"}}
function D.input(X)
    local b=X.bind
    local d=X.localTabBind("prev") and -1 or X.localTabBind("next") and 1 or 0
    if d~=0 then D.page=(D.page-1+d)%#D.names+1;D.index=1;return end
    local n=({2,#X.Talent.definitions,#X.Equipment.weapon,#X.Equipment.armor,1})[D.page]
    local move=b("up") and -1 or b("down") and 1 or (b("left") or b("pageup")) and -10 or (b("right") or b("pagedown")) and 10 or 0
    D.index=(D.index-1+move)%n+1
end
function D.draw(X,B,pack,rect,txt,p,img)
    local t,a,m=p.text,p.accent,p.muted
    local E=X.Equipment
    local i=D.index
    local page=D.page
    local list=({{"Angelic","Demonic"},X.Talent.definitions,E.weapon,E.armor,{false}})[page]
    local v=list[i]
    local function wrap(x,y,str,width,size,color)
        local line=""
        for word in str:gmatch("%S+") do
            if #line+#word>width then txt(x,y,line,size,color,false);line="";y=y+size+7 end
            line=line..word.." "
        end
        txt(x,y,line,size,color,false)
    end
    rect(60,70,1480,790,p.background,8)
    txt(96,95,"FIELDKIT / CODEX",29,a,true)
    txt(1504,103,(#X.Talent.definitions+#E.weapon+#E.armor).." TALENTS    /    02 PATHS",16,m,true,2)
    for j,name in ipairs(D.names) do
        local width=1416/#D.names
        local x=94+width*(j-1)
        rect(x,155,width-10,46,page==j and p.selected or p.card,5)
        txt(x+(width-10)/2,169,name,16,page==j and a or t,true,1)
        if j==page then rect(x,198,width-10,3,a,1) end
    end
    if page==5 then require("@/fieldkit_fracture_ui").codex(rect,txt,p,X.bookConfig or {frCooldown=5})
    elseif page==1 then
        local path=X.bookPath
        txt(98,232,"EXTRACT   /   "..(path and path:upper().." AVAILABLE" or "PROFILE LOCKED"),18,a,true)
        txt(1500,232,"SHOP  /  EXTRACT     >     WEAPON UPGRADES  /  RIGHT TWICE",15,m,true,2)
        for j,name in ipairs(list) do
            local angel=j==1
            local x=94+(j-1)*715
            local c=angel and B.market.gold or B.market.color
            local bal=pack and (angel and pack.grace or pack.blessings) or 0
            local cost=B.market.cost
            local n=0
            if pack then for _ in pairs(angel and pack.angelic or pack.demonic) do n=n+1 end end
            rect(x,276,693,446,p.panel,8);rect(x,276,693,5,c,2)
            txt(x+26,306,name:upper(),32,c,true)
            txt(x+665,315,angel and "PROFESSIONAL" or "IRREDEEMABLE",16,c,true,2)
            txt(x+26,365,bal.." / "..cost..(angel and " GRACE" or " BLESSINGS"),18,t,true)
            txt(x+665,365,n.." ASCENDED",15,m,true,2)
            rect(x+26,400,639,7,p.dark,3)
            if bal>0 then rect(x+26,400,639*math.min(1,bal/cost),7,c,3) end
            local rows=angel and {{"Regeneration","+3 HP every 0.5 s"},{"Storm rounds","Lightning on impact"},{"Stamina","Zero depletion"},{"Unlocked Focus","Refill every 0.1 s"}} or {{"Inferno","Flame aura + extinguish"},{"Fire guard","Recover detected burn loss"},{"Ignition","4 m radius every second"},{"Thorns","50% of observed HP loss"}}
            table.insert(rows,1,{"Weapon damage","+"..math.floor(B.market.bonus*100+.5).."%"})
            for k,r in ipairs(rows) do
                local y=431+(k-1)*53
                if k%2==1 then rect(x+18,y,657,43,p.card,4) end
                txt(x+30,y+11,r[1],17,t,true);txt(x+660,y+11,r[2],17,c,true,2)
            end
        end
        txt(800,752,"Nearby > Collect for trade first. One permanent path per weapon. Draw the weapon to activate its powers.",17,t,false,1)
    else
        local char=page==2
        local level=(page==3 and X.bookGunLevel or X.bookArmorLevel) or 0
        local first=math.clamp(i-4,1,#list-9)
        rect(94,224,576,543,p.panel,7)
        for j=first,first+9 do
            local y=236+(j-first)*52
            local r=list[j]
            if i==j then rect(106,y,552,48,p.selected,5);rect(106,y,4,48,a,1) end
            txt(126,y+13,string.format("%03d",j),15,m,true)
            txt(181,y+13,r.name,16,i==j and a or t,true)
        end
        rect(688,224,818,543,p.panel,7)
        rect(688,224,818,4,a,2)
        txt(723,259,char and (v.category:upper().."    /    "..v.tier:upper()) or (page==3 and "WEAPON" or "BODY ARMOR").."    /    EQUIPPED LV "..level,17,a,true)
        txt(723,310,v.name,25,t,true)
        if char then
            img(v.icon,1390,250,80)
            local data=X.progress.data
            local ledger=data and data.talents
            local rank=ledger and X.Talent:rank(ledger,v.id) or 0
            local req={}
            for _,id in ipairs(v.prerequisites) do table.insert(req,X.Talent.byId[id].name) end
            wrap(723,374,v.description,61,18,t)
            txt(723,477,"RANK "..rank.." / "..v.maxRank.."     •     "..(v.enabled and v.type or "UNAVAILABLE"),18,a,true)
            txt(723,529,"Levels    "..table.concat(v.rankLevels,"  /  "),17,t,true)
            txt(723,571,"Costs     "..table.concat(v.costs,"  /  ").."  points",17,t,true)
            wrap(723,620,"Requires    "..(#req>0 and table.concat(req,", ") or "No prerequisite talents"),65,16,m)
            wrap(723,689,v.implementation.." / "..v.module,68,15,m)
        else
            local base=#list-250
            local period=i>base and 250 or base
            local unlock=(i>base and i-base or i)*10
            local stacks=E.stacks(level,i,#list)
            txt(723,380,E.description(v),17,a,true)
            wrap(723,433,"Condition    "..E.conditions[v.when],58,18,t)
            txt(723,524,"FIRST UNLOCK    LV "..unlock.."      /      REPEATS EVERY "..(period*10).." LEVELS",16,m,true)
            txt(723,582,stacks.." STACKS    /    "..E.stacks(10000,i,#list).." AT MAX LEVEL",20,a,true)
            rect(723,634,745,9,p.dark,4)
            if stacks>0 then rect(723,634,745*stacks/E.stacks(10000,i,#list),9,a,4) end
            wrap(723,687,"Every 10 levels unlocks one original and one bonus talent. Bonuses stack while equipped.",68,16,m)
        end
        txt(102,784,i.." / "..#list,15,m,true)
    end
    txt(800,814,"Q E / LT RT   SECTION        UP DOWN   ENTRY        LEFT RIGHT   10 ENTRIES        TAB / LB RB   MAIN TAB",15,a,true,1)
end
return D

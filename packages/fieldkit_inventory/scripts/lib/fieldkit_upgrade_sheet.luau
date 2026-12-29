-- Original FieldKit comparison sheet; figures are actual modifier formulas
-- rather than invented raw game weapon damage, rate or accuracy values.
local S={}
local Polish=require("@/fieldkit_polish")
local function metric(label,now,future,max,suffix,precision)
    return {label=label,now=now,future=future,max=max,suffix=suffix or "%",precision=precision or 2}
end
function S.weapon(B,T,pack,gun,selected,path)
    if not gun or not pack then return nil end
    local h=gun.hash;local r=B.rank(pack,h);local l=B.weaponLevel(pack,h).level
    local a=T.modifiers("weapon",l,{});local b=T.modifiers("weapon",math.min(10000,l+1),{})
    local dr,ar,rr=math.min(20,r[1]+(selected=="Damage" and 1 or 0)),math.min(20,r[3]+(selected=="Accuracy" and 1 or 0)),math.min(20,r[4]+(selected=="Range" and 1 or 0))
    local level=selected=="weaponlevel"
    local damage=(1+r[1]*.05)*(1+(a.damage or 0))
    local nextDamage=level and (1+r[1]*.05)*(1+(b.damage or 0)) or (1+dr*.05)*(1+(a.damage or 0))
    damage=damage*B.factor(pack,h);nextDamage=nextDamage*B.factor(pack,h,selected=="ascend")
    local acc=100*(1-(1-(a.accuracy or 0))/(1+r[3]*.05))
    local nextAcc=level and 100*(1-(1-(b.accuracy or 0))/(1+r[3]*.05)) or 100*(1-(1-(a.accuracy or 0))/(1+ar*.05))
    local powers=pack.weaponPrefs
    local rangeActive=pack.angelic[h] or powers.explosive or powers.fire or powers.lightning or pack.force
    local rarity,color=B.rarity(pack,h)
    return {name=gun.label,kind=gun.kind,art=gun,level=l,rarity=rarity,color=color,sub=(gun.stored and "LOCKER" or "CARRIED").." • Stock-relative modifiers",
        stats={metric("Damage multiplier",damage,nextDamage,7.5,"x",5),
        metric("Accuracy improvement",acc,nextAcc,100,"%",3),
        {label="Fire rate",text="STOCK • NATIVE LOCKED"},
        {label="Ballistic range",text="STOCK • NATIVE LOCKED"},
        rangeActive and metric("Power-ray reach",180+r[4]*8,level and 180+r[4]*8 or 180+rr*8,450," m",0) or {label="Power-ray reach",text="ENABLE AMMO POWER"},
        metric("Equipment XP bonus",(a.xp or 0)*100,((level and b or a).xp or 0)*100,200,"%",3),
        {label="On-hand ammunition",text=gun.ammo~=nil and tostring(gun.ammo).." rounds (live)" or "NATIVE COUNT UNAVAILABLE"}},
        footer=selected=="ascend" and (pack.demonic[h] or pack.angelic[h]) and (B.rarity(pack,h).." / Already ascended") or selected=="ascend" and ((path or "Profile locked").." / +"..math.floor(B.market.bonus*100+.5).."% damage once") or level and "Projection: +1 weapon level • RMB/Y change gun" or "Projection: +1 "..(selected or "selected rank").." • RMB/Y change gun"}
end
function S.clothing(B,P,T,pack,row)
    if not pack then return nil end
    if not row then local l=pack.packLevel or 0;return {name="Backpack",kind="pack",art={type="packupgrade",kind="pack"},level=l,rarity="CAPACITY UPGRADE",stats={metric("Base capacity",B.capacityNow(pack)/1000,B.capacityNow(pack)/1000+(l<B.packMax and 5 or 0),145," kg",1)},footer="Projection: +1 capacity rank"} end
    if not row.item then return nil end
    local l=row.level or 0;local n=math.min(B.upgradeCap(row.kind),l+1)
    local rarity,color=B.armorRarity(l)
    local out={name=row.item.label,kind=row.kind,art=row.item,level=l,rarity=(row.kind=="armor" or row.kind=="helmet") and rarity or "LV "..l,color=(row.kind=="armor" or row.kind=="helmet") and color or nil,sub="Effects only while worn",footer="Projection: +1 garment rank"}
    if (row.kind=="armor" or row.kind=="helmet") then
        local a,b=P.armorBonus(l),P.armorBonus(n)
        local x,y=T.modifiers("armor",l,{}),T.modifiers("armor",n,{})
        local function armor(base,t) return 100*(1-(1-base)*(1-(t.resist or 0))) end
        out.stats={metric("Maximum health bonus",(a.maxHealth+(x.maxHealth or 0))*100,(b.maxHealth+(y.maxHealth or 0))*100,150,"%",3),
            metric("Armor mitigation",armor(a.resist,x),armor(b.resist,y),85,"%",3),
            metric("XP bonus",(a.xp+(x.xp or 0))*100,(b.xp+(y.xp or 0))*100,400,"%",3),
            metric("Clothing talent stacks",2*math.floor(l/10),2*math.floor(n/10),2000,"",0)}
        out.footer="Unconditional effects • situational talents in Codex"
    elseif row.kind=="feet" then out.stats={metric("Jump override velocity",P.jump[l+1],P.jump[n+1],17," m/s",0),{label="Flight",text=row.flight and "ACTIVE WHEN WORN" or "OPTIONAL UNLOCK"}}
    elseif row.kind=="hands" then out.stats={metric("Punch multiplier",P.punch[l+1],P.punch[n+1],10,"x",1)}
    else out.stats={metric("Damage resistance",l*5,n*5,45,"%",0)} end
    return out
end
function S.draw(ui,data)
    local rect,txt,p=ui.rect,ui.txt,ui.palette
    if not data then txt(309,350,"Choose an owned item",18,p.muted,true,1);return end
    Polish.panel(rect,p,130,235,359,86,false,data.color or p.accent);ui.thumbnail(data.art,141,243,69,p.accent)
    txt(221,245,data.name,15,p.text,true,0,260)
    txt(221,270,"LV "..data.level.."  |  "..data.rarity,12,data.color or p.accent,true,0,260)
    if data.sub then txt(221,291,data.sub,10,p.muted,false,0,260) end
    txt(134,333,"STAT SHEET",14,p.accent,true)
    txt(485,333,"CURRENT  /  NEXT +",10,p.muted,true,2)
    local height=math.min(52,math.floor(329/math.max(1,#data.stats)))
    for i,m in ipairs(data.stats) do
        local y=355+(i-1)*height
        Polish.panel(rect,p,130,y-3,359,height-3,false,nil)
        Polish.icon(ui.image,({["Damage multiplier"]="attack",["Accuracy improvement"]="recon",["Fire rate"]="attack",["Ballistic range"]="recon",["Power-ray reach"]="power",["Equipment XP bonus"]="star",["On-hand ammunition"]="attack",["Maximum health bonus"]="medical",["Armor mitigation"]="shield",["XP bonus"]="star",["Clothing talent stacks"]="star",["Base capacity"]="pack",["Jump override velocity"]="up",["Flight"]="up",["Punch multiplier"]="attack",["Damage resistance"]="shield"})[m.label] or "gear",137,y+1,18)
        if m.text then
            txt(161,y,m.label,12,p.text,true,0,315);txt(481,y+16,m.text,10,p.muted,true,2,310)
        else
            local format="%."..m.precision.."f"
            local a=string.format(format,m.now)..m.suffix
            local b=string.format(format,m.future)..m.suffix
            local delta=m.future-m.now
            txt(161,y,m.label,12,p.text,true,0,170)
            txt(481,y,b.."  (+"..string.format(format,delta)..")",11,delta>0 and p.accent or p.muted,true,2,145)
            rect(161,y+18,320,5,p.card,2)
            local current=math.clamp(m.now/m.max,0,1)*320;local future=math.clamp(m.future/m.max,0,1)*320
            rect(161,y+18,current,5,p.muted,2)
            if future>current then rect(161+current,y+18,math.max(1,future-current),5,p.accent,1) end
            txt(161,y+26,"Current "..a,10,p.muted,false,0,320)
        end
    end
    txt(134,695,data.footer or "",10,p.muted,false,0,351)
end
return S

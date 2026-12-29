local root="scripts/lib/"
local C=assert(loadfile(root.."fieldkit_talent_catalog.luau"))()
local config=assert(loadfile(root.."fieldkit_talent_config.luau"))()
local R=assert(loadfile(root.."fieldkit_talents.luau"))().new(C,config)
local U=assert(loadfile(root.."fieldkit_talent_ui.luau"))()
local modules={};local icons={};local effects={}
assert(#C.definitions==381 and R.usable==64)
local active=0
for _,d in ipairs(C.definitions) do
    assert(not icons[d.icon]);icons[d.icon]=true
    local f=assert(io.open("scripts/fieldkit_assets/talents/"..d.icon..".png","rb"));assert(f:read(8)=="\137PNG\r\n\26\n");f:close()
    if d.enabled then active=active+1;modules[d.module]=true;assert(config.caps[d.effect]);effects[d.effect]=true
        for _,pre in ipairs(d.prerequisites) do assert(R.byId[pre].enabled) end
    end
end
assert(active==64)
local function visit(id,seen)
    assert(not seen[id],"prerequisite cycle")
    seen[id]=true
    for _,p in ipairs(R.byId[id].prerequisites) do visit(p,seen) end
    seen[id]=nil
end
for _,d in ipairs(C.definitions) do visit(d.id,{}) end
local s=R:newLedger(1);assert(R:points(s)==5)
local mule
for _,d in ipairs(C.definitions) do if d.name=="Pack Mule" then mule=d.id end end
assert(mule and R.byId[mule].enabled)
s=assert(R:purchase(s,mule,1,modules))
assert(R:points(s)==4 and R:rank(s,mule)==1 and R:modifiers(s,modules).carry==10000)
assert(not R:purchase(s,mule,1,modules))
s=R:sync(s,1000);assert(R:points(s)==204 and R:sync(s,1000)==s)
for i=2,5 do s=assert(R:purchase(s,mule,1000,modules)) end
assert(R:spent(s)==8 and R:modifiers(s,modules).carry==50000)
assert(not R:purchase(s,mule,1000,modules));assert(next(R:modifiers(s,{}))==nil)
assert(R:encode(assert(R:decode(R:encode(s))))==R:encode(s))
assert(not R:decode("0,0,5,1,0,0,0|1:5:8"))
assert(not R:decode("0,0,5,1,0,0,0|1:1:1,1:1:1"))
assert(not R:decode("0,0,5,1,0,0,0|1:1:-1"))
assert(R:decode("0,0,5,1,0,0,0|9999:1:1"))
assert(R:respecPrice(s)==0)
local undone=assert(R:respec(s));assert(R:points(undone)==205 and R:respecPrice(undone)==5000)
assert(not R:prestige(s,999))
local asc=assert(R:prestige(s,1000));assert(asc.prestige==1 and asc.legacyCredit==999 and R:points(asc)==202 and R:rank(asc,mule)==5)
for i=2,10 do asc=assert(R:prestige(R:sync(asc,1000),1000));assert(asc.prestige==i and R:decode(R:encode(asc))) end
assert(not R:prestige(asc,1000))
local maxed=R:newLedger(1000)
for _,d in ipairs(C.definitions) do if d.enabled then maxed.ranks[d.id]={rank=d.maxRank,paid=1} end end
local all=R:modifiers(maxed,modules)
for e in pairs(effects) do assert(all[e] and all[e]>0 and all[e]<=config.caps[e],e) end
local ui=U.new(R)
ui:start()
local calls=0
local function bounds(x,y,w,h) assert(x>=0 and y>=0 and x+w<=1600 and y+h<=900,string.format("out of bounds: %s,%s,%s,%s",x,y,w,h));calls=calls+1 end
local ctx={rect=bounds,txt=function(x,y)bounds(x,y,0,0)end,line=function(x,y,w)bounds(x,y,w,0)end,draw=function(x,y,x2,y2)bounds(x,y,0,0);bounds(x2,y2,0,0)end,image=function(id,x,y,size)assert(icons[id]);bounds(x,y,size,size);return true end}
for i=1,#ui:categories() do
    ui.cat=i;ui.index=1
    local rows=ui:items(s,1000,modules)
    for j=1,#rows do ui.index=j;ui:render(ctx,s,1000,0,0,0,"Jason Duval",modules) end
end
assert(calls>1000)
-- Visual-only regression: every filter, page and selected state is rendered
-- against the real ledger. Rendering must never grant ranks or spend points.
local draws,seen={},{}
local layout={rect=bounds,line=ctx.line,draw=ctx.draw,image=ctx.image,
    fit=function(text,size,width)return math.min(size,width/math.max(1,#text*.66))end,
    txt=function(x,y,text,size,col,bold,align)
        bounds(x,y,0,0);assert(size>0)
        seen[text]=true;draws[#draws+1]={x=x,y=y,text=text,size=size}
    end}
for _,state in ipairs({R:newLedger(1),s,maxed}) do
    local old=R:encode(state)
    for _,level in ipairs({1,1000}) do
        for branch=1,#ui:categories() do
            ui.cat=branch;ui.search=""
            for filter=1,#ui.filters do
                ui.filter=filter;ui.index=1
                local rows=ui:items(state,level,modules)
                for j=1,math.max(1,#rows) do
                    seen={};draws={};ui.index=j
                    ui:render(layout,state,level,0,0,100,"Lucia Caminos",modules)
                    assert(seen["FIELDKIT / TALENT TREE"] and seen["TALENT POINTS"])
                    if rows[j] then
                        local d=rows[j];local rank=R:rank(state,d.id);local _,reason=R:evaluate(state,d.id,level,modules)
                        assert(seen[d.name] and seen[reason] and seen["RANK "..rank.." / "..d.maxRank])
                        for _,id in ipairs(d.prerequisites) do assert(seen[R.byId[id].name]) end
                        assert(seen["PAGE "..(math.floor((j-1)/16)+1).."/"..math.ceil(#rows/16)])
                    else assert(seen["No talents match this filter"] and seen["No talent selected"]) end
                end
            end
        end
    end
    assert(R:encode(state)==old,"render mutated talent ledger")
end
ui.filter=1;ui.search="impossible_search_term";seen={};ui:render(layout,s,1000,0,0,100,"Jason Duval",modules)
assert(seen["No talents match this filter"])
ui.search="";ui.confirm="respec";seen={};ui:render(layout,s,1000,0,0,100,"Jason Duval",modules)
assert(seen["PRESS R / X AGAIN: RESPEC  $"..R:respecPrice(s)])
ui.confirm="prestige";seen={};ui:render(layout,s,1000,0,0,100,"Jason Duval",modules)
assert(seen["PRESS P / RS AGAIN: RESET LEVEL TO 1, KEEP TALENTS"])
print("PASS talent visual states: categories, filters, all visible ranks, pages, search, prerequisites, confirmation and ledger preservation")

if arg[1] then
    math.clamp=function(n,a,b)return math.max(a,math.min(b,n))end
    math.round=function(n)return math.floor(n+.5)end
    table.clone=function(t)local n={};for k,v in pairs(t)do n[k]=v end;return n end
    local P=assert(loadfile(arg[1]))()
    P.setTalents(R)
    local p=P.new();p.xp=P.threshold[1000];p.attrs[1]=500;p.attrs[2]=100
    local old=P.encode(p);assert(P.decode(old).attrs[1]==500)
    p.talents=s;local oldPoints=P.points(p);local oldXP=p.xp
    local restored=assert(P.decode(P.encode(p)));assert(restored.xp==oldXP and restored.attrs[1]==500)
    p.talents=assert(R:prestige(s,1000));p.xp=0
    restored=assert(P.decode(P.encode(p)));assert(P.points(restored)==oldPoints and restored.attrs[1]==500 and restored.talents.prestige==1)
    local n,gain=P.award(restored,1,50,nil,{xpCombat=.1});assert(gain==165 and n.xp==165 and n.attrs[1]==500)
    assert(P.award(n,1,0,123,{}))
    print("Progression prefix: legacy migration, prestige attribute retention, XP modifiers & serialization passed")
end
print("Talent tests passed: 381 definitions/icons, 64 usable, gates, ranks, caps, respec, ten prestige cycles, codecs and all tree nodes rendered")

-- Data-driven, deterministic talent ledger. No native calls in this module.
-- The authoritative progression blob contains this ledger atomically with XP.
local T={}
function T.new(registry,config)
    local R={definitions=registry.definitions,categories=registry.categories,config=config,byId={},byCategory={},usable=0}
    local function int(n,a,b) return type(n)=="number" and n==math.floor(n) and n>=a and n<=b end
    local function clamp(n,a,b) return math.max(a,math.min(b,n)) end
    local start=clamp(math.floor(config.startingPoints or 5),0,100)
    local every=clamp(math.floor(config.pointEvery or 5),1,100)
    local threshold=clamp(math.floor(config.prestigeLevel or 1000),100,5000)
    local maxPrestige=clamp(math.floor(config.prestigeMax or 10),0,10)
    local function allowed(d)
        return config.enabled~=false and d and d.enabled==true and not (config.disabledCategories or {})[d.category] and not (config.disabledTalents or {})[d.id]
    end
    for _,d in ipairs(R.definitions) do
        assert(int(d.id,1,9999) and not R.byId[d.id],"duplicate talent ID")
        R.byId[d.id]=d
        R.byCategory[d.category]=R.byCategory[d.category] or {}
        if allowed(d) then table.insert(R.byCategory[d.category],d);R.usable=R.usable+1 end
    end
    for _,d in ipairs(R.definitions) do for _,p in ipairs(d.prerequisites) do assert(R.byId[p] and p~=d.id,"invalid prerequisite") end end
    -- Existing characters are reconciled using their actual highest earned level,
    -- never awarded again based on loading/switching.
    function R:newLedger(level)
        return {prestige=0,completed=0,cycleEarned=start+math.floor(math.min(level or 1,threshold)/every),peak=clamp(level or 1,1,5000),legacyCredit=0,freeUsed=false,cooldown=0,ranks={}}
    end
    function R:copy(s)
        local t={prestige=s.prestige,completed=s.completed,cycleEarned=s.cycleEarned,peak=s.peak,legacyCredit=s.legacyCredit,freeUsed=s.freeUsed,cooldown=s.cooldown,ranks={}}
        for id,r in pairs(s.ranks) do t.ranks[id]={rank=r.rank,paid=r.paid} end
        return t
    end
    function R:entitlement(s)
        return s.completed+s.cycleEarned
    end
    function R:spent(s)
        local n=0;for _,r in pairs(s.ranks) do n=n+r.paid end;return n
    end
    function R:points(s) return math.max(0,self:entitlement(s)-self:spent(s)) end
    function R:sync(s,level)
        if level>s.peak then local n=self:copy(s);n.peak=math.min(5000,level);n.cycleEarned=s.cycleEarned+math.max(0,math.floor(math.min(n.peak,threshold)/every)-math.floor(math.min(s.peak,threshold)/every));return n end
        return s
    end
    function R:rank(s,id) local v=s and s.ranks[id];return v and v.rank or 0 end
    function R:evaluate(s,id,level,modules)
        local d=self.byId[id];local rank=self:rank(s,id)
        if not allowed(d) then return false,"Unavailable" end
        if rank>=d.maxRank then return false,"Mastered" end
        if not modules[d.module] then return false,"Enable "..d.module end
        if level<d.rankLevels[rank+1] then return false,"Requires level "..d.rankLevels[rank+1] end
        for _,p in ipairs(d.prerequisites) do if self:rank(s,p)<1 then return false,"Requires "..self.byId[p].name end end
        local cost=d.costs[rank+1]
        if not int(cost,1,100) or self:points(s)<cost then return false,"Not enough talent points" end
        return true,"Available"
    end
    function R:purchase(s,id,level,modules)
        local yes,why=self:evaluate(s,id,level,modules)
        if not yes then return nil,why end
        local d=self.byId[id];local t=self:copy(s);local old=t.ranks[id] or {rank=0,paid=0}
        t.ranks[id]={rank=old.rank+1,paid=old.paid+d.costs[old.rank+1]}
        return t
    end
    function R:modifiers(s,modules)
        local m={}
        if not s or config.enabled==false then return m end
        for id,r in pairs(s.ranks) do
            local d=self.byId[id]
            if allowed(d) and modules[d.module] then
                local v=d.maxEffect*math.min(d.maxRank,r.rank)/math.max(1,d.maxRank)
                local cap=(config.caps or {})[d.effect]
                if type(cap)=="number" and cap>0 then m[d.effect]=math.min(cap,(m[d.effect] or 0)+v) end
                if d.effect=="buyDiscount" then m.saleBonus=math.min(.15,(m.saleBonus or 0)+v) end
            end
        end
        return m
    end
    function R:readyPrestige(s,level) return config.enabled~=false and level>=threshold and s.prestige<maxPrestige end
    function R:prestige(s,level)
        if not self:readyPrestige(s,level) then return nil,"Reach level "..threshold.." first (max prestige "..maxPrestige..")" end
        local n=self:copy(s)
        n.completed=self:entitlement(s);n.prestige=s.prestige+1;n.peak=1;n.cycleEarned=start+math.floor(1/every)
        n.legacyCredit=s.legacyCredit+math.max(0,level-1);n.freeUsed=false
        return n
    end
    function R:respecPrice(s)
        if s.peak>=(config.freeRespecLevel or 500) and not s.freeUsed then return 0 end
        return clamp(math.floor(config.respecCost or 5000),0,1000000)
    end
    function R:respec(s)
        if not next(s.ranks) then return nil,"No purchased talents" end
        local t=self:copy(s);t.ranks={}
        if self:respecPrice(s)==0 and s.peak>=(config.freeRespecLevel or 500) then t.freeUsed=true end
        return t
    end
    function R:title(s,level)
        if s.prestige>0 then return "Prestige "..s.prestige end
        if level>=1000 then return "Ascendant" elseif level>=800 then return "Mythic" elseif level>=600 then return "Legendary" elseif level>=400 then return "Master" elseif level>=200 then return "Expert" elseif level>=100 then return "Experienced" elseif level>=50 then return "Apprentice" end
        return "Novice"
    end
    function R:encode(s)
        local ids={};for id in pairs(s.ranks) do ids[#ids+1]=id end;table.sort(ids)
        local records={};for _,id in ipairs(ids) do local v=s.ranks[id];records[#records+1]=id..":"..v.rank..":"..v.paid end
        return table.concat({s.prestige,s.completed,s.cycleEarned,s.peak,s.legacyCredit,s.freeUsed and 1 or 0,s.cooldown},",").."|"..table.concat(records,",")
    end
    function R:decode(blob)
        if type(blob)~="string" or #blob>12000 then return nil end
        local a,b,ce,c,d,e,f,items=blob:match("^(%d+),(%d+),(%d+),(%d+),(%d+),(%d+),(%d+)|([%d:,]*)$")
        a,b,ce,c,d,e,f=tonumber(a),tonumber(b),tonumber(ce),tonumber(c),tonumber(d),tonumber(e),tonumber(f)
        if not int(a,0,10) or not int(b,0,100000) or not int(ce,0,10000) or not int(c,1,5000) or not int(d,0,49990) or not int(e,0,1) or not int(f,0,9999999999) then return nil end
        local s={prestige=a,completed=b,cycleEarned=ce,peak=c,legacyCredit=d,freeUsed=e==1,cooldown=f,ranks={}}
        if (a==0 and (b~=0 or d~=0)) or (a>0 and (b==0 or d<a*99)) then return nil end
        for item in items:gmatch("[^,]+") do
            local i,r,p=item:match("^(%d+):(%d+):(%d+)$");i,r,p=tonumber(i),tonumber(r),tonumber(p)
            if not int(i,1,9999) or not int(r,1,5) or not int(p,r,500) or s.ranks[i] then return nil end
            -- Retain unknown IDs and spent points, but never apply effects.
            s.ranks[i]={rank=r,paid=p}
        end
        if self:encode(s)~=blob or self:spent(s)>self:entitlement(s) then return nil end
        return s
    end
    return R
end
return T

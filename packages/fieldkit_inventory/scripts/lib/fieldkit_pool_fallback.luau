-- A bounded fallback for the existing native nearby-entity bridge.
-- Never publish a partial snapshot as a complete scan.
local M={}
function M.new(host,call)
    local r={last={},next={}}
    function r:reset() self.last={};self.next={};self.densityAt=nil;self.densityValue=nil;self.poolLimit=nil end
    function r:note(kind,clock) self.last[kind]=clock end
    local function finite(v) return type(v)=="number" and v==v and math.abs(v)<1000000 end
    local function valid(h) return type(h)=="string" and #h==16 and host.native.handle_valid(h) end
    local function hex(h) return (h:gsub(".",function(v)return string.format("%02X",string.byte(v)) end)) end
    function r:scan(kind,clock,player)
        if clock-(self.last[kind] or 0)<2 or clock<(self.next[kind] or 0) or not valid(player) then return end
        self.next[kind]=clock+1
        if not host.native.resolve then return end
        for _,n in ipairs({"VISE::_POOL_SNAPSHOT","VISE::_POOL_SNAPSHOT_AT"}) do local ok,v=pcall(host.native.resolve,n);if not ok or not v then self.next[kind]=clock+10;return end end
        local ok,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",player,true)
        if not ok or not finite(x) or not finite(y) or not finite(z) then return end
        local yes,count=call("VISE::_POOL_SNAPSHOT","i32->i32",kind)
        if not yes or type(count)~="number" or count<1 or count>64 or count~=math.floor(count) then return end
        local list,seen={},{}
        for i=0,count-1 do
            local a,h=call("VISE::_POOL_SNAPSHOT_AT","i32,i32->h",kind,i)
            if not a or not valid(h) then return end
            if h~=player and not seen[h] then
                seen[h]=true
                local k,px,py,pz=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
                if not k or not finite(px) or not finite(py) or not finite(pz) then return end
                local d=(px-x)^2+(py-y)^2+(pz-z)^2
                if d<=(kind==0 and 150 or 200)^2 then table.insert(list,{h=h,d=d}) end
            end
        end
        table.sort(list,function(a,b)return a.d<b.d end)
        local rows={};for _,v in ipairs(list) do table.insert(rows,hex(v.h)) end
        return {player=hex(player),[kind==0 and "peds" or "vehicles"]=rows}
    end
    -- The SDK documents a real ped-pool capacity/count. Read sparingly;
    -- never force a spawn or remove an existing entity. Preserve the requested
    -- density and existing frame-time feedback when the probe is unavailable.
    function r:density(dt,requested)
        if not requested or requested<=1 then self.densityValue=nil;self.densityAt=nil;self.poolLimit=nil;return end
        self.densityClock=(self.densityClock or 0)+dt
        if self.densityClock>=(self.densityAt or 0) then
            self.densityAt=self.densityClock+2;self.poolLimit=nil
            local function has(n)
                if not host.native.resolve then return false end
                local ok,v=pcall(host.native.resolve,n);return ok and v and v~=0
            end
            if has("VISE::_POOL_GET_CAPACITY") and has("VISE::_POOL_GET_COUNT") then
                local a,cap=call("VISE::_POOL_GET_CAPACITY","i32->i32",0)
                local b,used=call("VISE::_POOL_GET_COUNT","i32->i32",0)
                if a and b and finite(cap) and finite(used) and cap>=1 and used>=0 and used<=cap then
                    local load=used/cap
                    if load>=.9 then self.poolLimit=1
                    elseif load>.7 then self.poolLimit=math.max(1,requested*(.9-load)/.2) end
                end
            end
        end
        local ceiling=math.min(requested,self.poolLimit or requested)
        self.densityValue=math.max(1,math.min(ceiling,(self.densityValue or 1)+(dt>.04 and -2 or dt<.03 and .1 or 0)))
        call("PED::SET_PED_DENSITY_MULTIPLIER_THIS_FRAME","f32->",self.densityValue)
    end
    return r
end
return M

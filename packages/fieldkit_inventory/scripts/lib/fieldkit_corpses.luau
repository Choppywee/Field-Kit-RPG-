-- Bounded retention of observed ambient corpses. Never claim live/mission actors.
-- Engine entity handles are session-local; no corpse spawning or save coordinates.
local C={}
local function dist(a,b) return (a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2 end
local function finite(v) return type(v)=="number" and v==v and math.abs(v)<1000000 end
function C.new(host,call,log)
    local r={held={},retry={},count=0,limit=48,radius=150}
    local function valid(h) return type(h)=="string" and #h==16 and host.native.handle_valid(h) end
    local function flag(n,w,s,...) local a,b=call(n,s,...);return a and b==w end
    local function position(h)
        local a,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
        if a and finite(x) and finite(y) and finite(z) then return {x=x,y=y,z=z} end
    end
    local function identity(h)
        local a,m=call("ENTITY::GET_ENTITY_MODEL","h->u64",h)
        if a and (type(m)=="string" or type(m)=="number") then return m end
    end
    local function same(h,rec)
        if not valid(h) or not flag("ENTITY::IS_ENTITY_A_PED",true,"h->b",h) or identity(h)~=rec.model then return false end
        return true
    end
    function r:release(h)
        local rec=self.held[h];if not rec then return end
        self.held[h]=nil;self.count=math.max(0,self.count-1)
        if same(h,rec) and flag("ENTITY::IS_ENTITY_A_MISSION_ENTITY",true,"h->b",h) then
            local b=buffer.create(16);buffer.writestring(b,0,h)
            call("ENTITY::SET_PED_AS_NO_LONGER_NEEDED","buf->",b)
        end
    end
    function r:clear()
        for h in pairs(self.held) do self:release(h) end;self.retry={}
    end
    function r:hold(h,player,pp,clock)
        if self.held[h] or (self.retry[h] or 0)>clock or h==player or not valid(h) or not pp then return false end
        local model=identity(h)
        local modelHex=type(model)=="string" and model:gsub("^0[xX]",""):upper() or ""
        local street=modelHex=="FBC06C02C6060292" or modelHex=="45AB7E764CE674A0" or modelHex=="CF33E8150110E5C8" -- vise-validate: model-hash
        if not flag("ENTITY::IS_ENTITY_A_PED",true,"h->b",h) or (not street and not flag("PED::IS_PED_HUMAN",true,"h->b",h))
            or not flag("PED::IS_PED_A_PLAYER",false,"h->b",h) or not flag("PED::IS_PED_IN_GROUP",false,"h,b->b",h,false)
            or not flag("PED::IS_PED_IN_ANY_VEHICLE",false,"h,b,b,b->b",h,false,false,false)
            or not flag("ENTITY::IS_ENTITY_DEAD",true,"h->b",h) or not flag("ENTITY::IS_ENTITY_A_MISSION_ENTITY",false,"h->b",h) then return false end
        local p,m=position(h),identity(h)
        if not p or not m or dist(p,pp)>85^2 then return false end
        if self.count>=self.limit then
            local oldest,at
            for k,v in pairs(self.held) do if not at or v.at<at then oldest,at=k,v.at end end
            if oldest then self:release(oldest) end
        end
        -- Never grab an entity that is already owned by another script.
        if not call("ENTITY::SET_ENTITY_AS_MISSION_ENTITY","h,b,b->",h,true,false) then self.retry[h]=clock+15;return false end
        self.held[h]={model=m,pos=p,at=clock,confirmed=false};self.count=self.count+1
        if flag("ENTITY::IS_ENTITY_A_MISSION_ENTITY",true,"h->b",h) then self.held[h].confirmed=true;return true end
        -- Allow queued claims a short time to become visible; no duplicate calls.
        return false
    end
    function r:update(pp,clock,enabled)
        if not enabled then self:clear();return end
        for h,at in pairs(self.retry) do if clock>=at or not valid(h) then self.retry[h]=nil end end
        for h,v in pairs(self.held) do
            if not same(h,v) then self.held[h]=nil;self.count=math.max(0,self.count-1)
            elseif not pp or dist(pp,v.pos)>self.radius^2 or not flag("ENTITY::IS_ENTITY_DEAD",true,"h->b",h) then self:release(h)
            elseif flag("ENTITY::IS_ENTITY_A_MISSION_ENTITY",true,"h->b",h) then v.confirmed=true
            elseif v.confirmed or clock-v.at>2 then self.held[h]=nil;self.count=math.max(0,self.count-1);self.retry[h]=clock+15 end
        end
    end
    function r:confirmedCount() local n=0;for _,v in pairs(self.held) do if v.confirmed then n=n+1 end end;return n end
    return r
end
return C

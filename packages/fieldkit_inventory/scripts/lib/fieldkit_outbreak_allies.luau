-- Runtime relationship changes scoped to infected and current story partner only.
-- ABI evidence: VISE 0.9.9 vise_helpers.luau, protagonist_switcher.luau and
-- validate-luau-scripts.py (GTA VI 1.0.2.1 relationship-group ABI).
local A={}
function A.new(host,call,log)
    local r={group=type(host.joaat)=="function" and (host.joaat("FIELDKIT_INFECTED")%4294967296) or 0,edges={},next=0,attempted=false}
    local function valid(h) return type(h)=="string" and #h==16 and host.native.handle_valid(h) end
    local function group(h)
        if not valid(h) then return nil end
        local ok,g=call("PED::GET_PED_RELATIONSHIP_GROUP_HASH","h->u32",h)
        if ok and type(g)=="number" and g>0 and g<=4294967295 and g~=0x252FF97D then return g end
    end
    local function edge(other)
        if not other or other==r.group or r.edges[other] then return end
        local a=call("PED::SET_RELATIONSHIP_BETWEEN_GROUPS","i32,u32,u32->",5,r.group,other)
        local b=call("PED::SET_RELATIONSHIP_BETWEEN_GROUPS","i32,u32,u32->",5,other,r.group)
        if a and b then r.edges[other]=true end
    end
    function r:release(rec)
        if rec.originalGroup and group(rec.h)==self.group then call("PED::SET_PED_RELATIONSHIP_GROUP_HASH","h,u32->",rec.h,rec.originalGroup) end
        rec.originalGroup=nil;rec.groupTried=nil
    end
    function r:infect(rec)
        if not self.enabled or not self.created then return end
        if rec.groupTried then return end
        rec.groupTried=true
        local before=group(rec.h)
        if before and before~=self.group then
            if call("PED::SET_PED_RELATIONSHIP_GROUP_HASH","h,u32->",rec.h,self.group) and group(rec.h)==self.group then
                rec.originalGroup=before
            end
        end
    end
    function r:releasePartner()
        local h=self.partner
        if self.target and valid(h) and valid(self.target) then
            local ok,v=call("PED::IS_PED_IN_COMBAT","h,h->b",h,self.target)
            if ok and v==true then call("TASK::CLEAR_PED_TASKS","h,b->",h,false) end
        end
        self.target=nil
        if self.ownedFlag and valid(h) then
            local ok,v=call("PED::GET_PED_CONFIG_FLAG","h,i32->b",h,222)
            if ok and v==true then call("PED::SET_PED_CONFIG_FLAG","h,i32,b->",h,222,false) end
        end
        self.partner=nil;self.ownedFlag=false
    end
    function r:reset(records)
        for _,rec in pairs(records or {}) do self:release(rec) end
        self:releasePartner()
        self.enabled=false;self.next=0
    end
    function r:tick(clock,settings,player,records,party)
        if not settings.outbreakEnemies and self.enabled then
            for _,rec in pairs(records) do self:release(rec) end
        end
        self.enabled=settings.outbreakEnemies==true
        if self.enabled and self.group~=0 and not self.attempted then
            self.attempted=true
            -- VISE SDK vise_game.hpp: u32 hash, writable u32* outHash -> BOOL.
            -- VISE 1.0 Luau buf passes the address of buffer bytes. A NULL
            -- output pointer caused a confirmed live native access violation.
            local out=buffer.create(4)
            local ok,v=call("PED::ADD_RELATIONSHIP_GROUP","u32,buf->b",self.group,out)
            local returned=ok and v==true and buffer.readu32(out,0) or 0
            self.created=ok and v==true and returned==self.group
            log("Outbreak infected relationship group creation confirmed="..tostring(self.created).." requested="..string.format("%08X",self.group).." returned="..string.format("%08X",returned))
            -- Refusal or unexpected output: do not modify any group edges.
            -- The explicit infected/ally combat and partner retention paths
            -- remain available independently of the custom group.
        end
        if not settings.outbreakPartner then self:releasePartner() end
        if clock<self.next then return end
        self.next=clock+1
        if self.created and self.enabled then edge(group(player));edge(0x6F0783F5);edge(0x880E50D5)
            if party then for _,a in ipairs(party.partyTargets or {}) do edge(group(a.h)) end end
        end
        if not settings.outbreakPartner and not self.enabled then return end
        local ok,h=call("PLAYER::_GET_PARTNER_PED","->h")
        local a,inGroup
        if ok and valid(h) and h~=player then a,inGroup=call("PED::IS_PED_IN_GROUP","h,b->b",h,false) end
        if not a or inGroup~=true then h=nil end
        if h~=self.partner then self:releasePartner();self.partner=h end
        if h and self.created and self.enabled then edge(group(h)) end
        if h and settings.outbreakPartner and not self.ownedFlag then
            local yes,v=call("PED::GET_PED_CONFIG_FLAG","h,i32->b",h,222)
            if yes and v==false and call("PED::SET_PED_CONFIG_FLAG","h,i32,b->",h,222,true) then
                local read,after=call("PED::GET_PED_CONFIG_FLAG","h,i32->b",h,222);self.ownedFlag=read and after==true
            end
        end
    end
    function r:assist(clock,threat)
        local h=self.partner
        if not self.enabled or not valid(h) or not valid(threat) or clock<(self.assistAt or 0) then return end
        self.assistAt=clock+3
        local ok,inCar=call("PED::IS_PED_IN_ANY_VEHICLE","h,b,b,b->b",h,false,false,false)
        local a,dead=call("ENTITY::IS_ENTITY_DEAD","h->b",h)
        if not ok or inCar~=false or not a or dead~=false then return end
        local yes,fighting=call("PED::IS_PED_IN_COMBAT","h,h->b",h,threat)
        if yes and fighting==false and call("TASK::TASK_COMBAT_PED","h,h,i32,i32,i32,u32->",h,threat,0,16,6500,0) then self.target=threat end
    end
    return r
end
return A

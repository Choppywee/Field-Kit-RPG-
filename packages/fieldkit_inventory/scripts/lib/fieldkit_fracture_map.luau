-- Only manage blips created by this instance. No waypoint/global map edits.
local M={}
function M.new(host,call)
    local r={status="Waiting for encounter",next=0}
    local function available(entity)
        if not host.native or not host.native.resolve then return false end
        for _,n in ipairs({entity and "MAP::BLIP_ADD_FOR_ENTITY" or "MAP::BLIP_ADD_FOR_COORDS","MAP::DOES_BLIP_EXIST","MAP::REMOVE_BLIP"}) do
            local ok,v=pcall(host.native.resolve,n);if not ok or not v then return false end
        end
        return true
    end
    function r:clear()
        if not self.id then self.site=nil;return true end
        local ok,exists=call("MAP::DOES_BLIP_EXIST","i32->b",self.id)
        if ok and exists==false then self.id=nil;self.site=nil;return true end
        local b=buffer.create(4);buffer.writei32(b,0,self.id)
        if call("MAP::REMOVE_BLIP","buf->",b) and buffer.readi32(b,0)==0 then self.id=nil;self.site=nil;return true end
        self.status="Marker cleanup waiting";return false
    end
    function r:tick(clock,enabled,site)
        if clock<self.next then return end
        self.next=clock+2
        if not enabled or not site then
            if self:clear() then self.status=enabled and "Waiting for encounter" or "Off" end
            return
        end
        if self.id and self.site~=site.id and not self:clear() then return end
        if self.id then
            local ok,exists=call("MAP::DOES_BLIP_EXIST","i32->b",self.id)
            if ok and exists==true then self.status="Active";return end
            if not ok or exists~=false then return end
            self.id=nil;self.site=nil
        end
        if not available(site.entity) then self.status="Map API unavailable";self.next=clock+10;return end
        local ok,id
        if site.entity then
            ok,id=call("MAP::BLIP_ADD_FOR_ENTITY","u32,h,u32,i32,v3,b->i32",0x85C4987B,site.entity,0,0,0,0,0,false)
        else
            ok,id=call("MAP::BLIP_ADD_FOR_COORDS","u32,v3->i32",0x85C4987B,site.x,site.y,site.z)
        end
        if not ok or type(id)~="number" or id==0 or id~=math.floor(id) or math.abs(id)>2147483647 then
            self.status="Marker creation refused";self.next=clock+5;return
        end
        self.id=id;self.site=site.id
        local yes,exists=call("MAP::DOES_BLIP_EXIST","i32->b",id)
        self.status=yes and exists==true and "Active" or "Awaiting readback"
        call("MAP::_BLIP_OVERRIDE_COLOUR","i32,b,u32->b",id,true,site.entity and 0x333FC632 or 0x96085F9C)
    end
    return r
end
return M

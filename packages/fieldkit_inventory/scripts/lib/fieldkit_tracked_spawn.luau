-- VISE 1.0 exact async creator, with legacy compatibility only if the full
-- tracked API is absent. A refused tracked create is never retried via legacy.
local M={}
function M.new(host,call)
    local r={}
    local function has(n)
        if type(host.native.resolve)~="function" then return false end
        local ok,v=pcall(host.native.resolve,n);return ok and v~=nil and v~=false
    end
    function r:tracked()
        return has("VISE::_CREATE_PED_TRACKED") and has("VISE::_CREATE_RESULT") and has("VISE::_CREATE_RELEASE")
    end
    function r:available() return self:tracked() or has("VISE::_CREATE_PED") end
    function r:start(j,model,p,heading)
        if self:tracked() then
            local ok,id=call("VISE::_CREATE_PED_TRACKED","u64,v3,f32->u32",model,p.x,p.y,p.z,heading)
            if not ok or type(id)~="number" or id<1 or id>=4294967296 or id~=math.floor(id) then return false end
            j.request=id;return true
        end
        local ok,v=call("VISE::_CREATE_PED","u64,v3,f32->i32",model,p.x,p.y,p.z,heading)
        return ok and v==1
    end
    function r:results(j,list)
        if not j.request then return list end
        local ok,state,h=call("VISE::_CREATE_RESULT","u32->i32,h",j.request)
        if not ok or state==0 or state==3 then return nil,"failed" end
        if state~=2 or type(h)~="string" or #h~=16 or not host.native.handle_valid(h) then return {} end
        return {h}
    end
    function r:release(j)
        if j and j.request then local id=j.request;j.request=nil;call("VISE::_CREATE_RELEASE","u32->b",id) end
    end
    return r
end
return M

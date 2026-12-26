-- Session-only construction. Only objects returned by our own request are edited.
local M={}
M.models={"prop_barrier_work05","prop_barrier_work06a","prop_fnclink_03e","prop_fncwood_16e","prop_conc_blocks01a","prop_container_01a","prop_box_wood02a_pu"}
function M.new(host,call,notice)
    local r={placed={},zones={},index=0,d=6,z=0,yaw=0,clock=0}
    local function match(o)
        if not o or not host.native.handle_valid(o.h) then return false end
        local a,b=call("ENTITY::DOES_ENTITY_EXIST","h->b",o.h)
        if not a or not b then return false end
        local ok,m=call("ENTITY::GET_ENTITY_MODEL","h->u64",o.h)
        return ok and type(m)=="string" and m:upper()==o.model:upper()
    end
    local function remove(o)
        if match(o) then
            local buf=buffer.create(16);buffer.writestring(buf,0,o.h)
            return call("OBJECT::DELETE_OBJECT","buf->",buf)
        end
        return true
    end
    function r:inside(p)
        for _,v in ipairs(self.zones) do
            if (p.x-v.x)^2+(p.y-v.y)^2<=100 and math.abs(p.z-v.z)<=4 then return true end
        end
        return false
    end
    function r:close()
        remove(self.preview);self.preview=nil;self.active=false;self.ray=nil
        if self.job then self.job.cancel=true end
    end
    function r:reset()
        self:close()
        if self.guards then self.guards:clear() end
        for _,o in ipairs(self.placed) do remove(o) end
        self.placed={};self.zones={}
    end
    local function supported(hash)
        if type(hash)~="string" then return false end
        local ok,v=call("STREAMING::_IS_THIS_MODEL_AN_OBJECT","u64->b",hash)
        return ok and v==true
    end
    function r:pick(hash,label)
        if not supported(hash) then return false end
        remove(self.preview);self.preview=nil
        if self.job then self.job.cancel=true end
        self.model=hash;self.label=label;self.failed=false
        return true
    end
    function r:cycle()
        for i=1,#M.models do
            self.index=self.index%#M.models+1
            local name=M.models[self.index]
            if host.mm3_64 and self:pick(host.mm3_64(name),name) then return end
        end
        notice("Aim at a standalone wall or prop and press J to copy")
    end
    function r:tick(dt,ped,allowed,key)
        self.clock=self.clock+dt
        if not allowed and self.active then self:close() end
        local j=self.job
        if j then
            local a,state,h=call("VISE::_CREATE_RESULT","u32->i32,h",j.id)
            if a and state==2 or not a or state==0 or state==3 or self.clock>j.untilTime then
                call("VISE::_CREATE_RELEASE","u32->b",j.id);self.job=nil
                local o={h=h,model=j.model}
                if a and state==2 and type(h)=="string" and match(o) then
                    if j.cancel or not self.active then remove(o)
                    elseif call("ENTITY::SET_ENTITY_COLLISION","h,b,b,b->",h,false,false,false) and call("ENTITY::FREEZE_ENTITY_POSITION","h,b->",h,true) then self.preview=o
                    else remove(o);self.failed=true end
                elseif not j.cancel then self.failed=true;notice("Object unavailable. Press N or copy with J") end
            end
        end
        if not allowed then return end
        if key("F4") then
            if self.active then self:close();return end
            self.active=true;self.failed=false
            if not self.model then self:cycle() end
        end
        if not self.active then return end
        if key("BACKSPACE") then remove(table.remove(self.placed));return end
        if key("N") then self:cycle() end
        if key("M") then
            local ok,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",ped,true)
            if ok and z then
                for i,v in ipairs(self.zones) do
                    if (x-v.x)^2+(y-v.y)^2<=100 and math.abs(z-v.z)<=4 then if self.guards then self.guards:clear(v) end;table.remove(self.zones,i);notice("Shelter removed");return end
                end
                if #self.zones<12 then table.insert(self.zones,{x=x,y=y,z=z});notice("10 m shelter marked. Enable Outbreak safe zones") end
            end
        end
        local a,x,y,z=call("CAMERA::GET_GAMEPLAY_CAM_COORD","->v3")
        local b,p,_,yaw=call("CAMERA::GET_GAMEPLAY_CAM_ROT","i32->v3",2)
        if not a or not b or not z or not yaw then return end
        local dx,dy,dz=-math.sin(yaw)*math.cos(p),math.cos(yaw)*math.cos(p),math.sin(p)
        if key("J") and not self.ray then
            local ok,id=call("SHAPETEST::START_SHAPE_TEST_CAPSULE","v3,v3,f32,i32,h,i32->i32",x,y,z,x+dx*30,y+dy*30,z+dz*30,.08,511,ped,7)
            if ok and id and id>0 then self.ray=id;self.deadline=self.clock+1 end
        end
        if self.ray then
            local hit,ent=buffer.create(4),buffer.create(16)
            local ok,state=call("SHAPETEST::GET_SHAPE_TEST_RESULT","i32,buf,buf,buf,buf,b->u32",self.ray,hit,buffer.create(16),buffer.create(16),ent,false)
            if not ok or state~=1 or self.clock>self.deadline then
                self.ray=nil
                local h=buffer.readstring(ent,0,16)
                if ok and state==2 and buffer.readi32(hit,0)~=0 and host.native.handle_valid(h) then
                    local got,m=call("ENTITY::GET_ENTITY_MODEL","h->u64",h)
                    if got and self:pick(m,"Copied prop") then return end
                end
                notice("Aim at a separate object, not building geometry")
            end
        end
        local function axis(k,l) return (host.input.is_down(k) and 1 or 0)-(host.input.is_down(l) and 1 or 0) end
        local step=math.min(dt,.05)*(host.input.is_down("SHIFT") and .2 or 1)
        self.yaw=(self.yaw+axis("RIGHT","LEFT")*90*step)%360
        self.d=math.clamp(self.d+axis("UP","DOWN")*6*step,2,40)
        self.z=math.clamp(self.z+axis("I","K")*4*step,-25,25)
        x=x+dx*self.d;y=y+dy*self.d;z=z+dz*self.d+self.z
        if not self.preview and self.model and not self.job and not self.failed and #self.placed<64 then
            local ok,id=call("VISE::_CREATE_OBJECT_TRACKED","u64,v3,b->u32",self.model,x,y,z,false)
            if ok and type(id)=="number" and id>0 then self.job={id=id,model=self.model,untilTime=self.clock+10}
            else self.failed=true;notice("Spawn refused. Press N or J") end
        end
        local o=self.preview
        if not o then return end
        if not match(o) then self.preview=nil;self.failed=true;return end
        if not call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET","h,v3,b,b,b,f32->",o.h,x,y,z,false,false,false,0.0) then return end
        if not call("ENTITY::SET_ENTITY_HEADING","h,f32->",o.h,self.yaw) then return end
        if key("ENTER") and call("ENTITY::SET_ENTITY_COLLISION","h,b,b,b->",o.h,true,false,false) then
            table.insert(self.placed,o);self.preview=nil;notice("Placed / "..#self.placed.." of 64")
        end
    end
    return r
end
return M

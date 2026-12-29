-- Session posts are independent from paid mobile Party members.
local Track=require("@/fieldkit_tracked_spawn")
local G={}
local function distance(a,b)return (a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2 end
function G.new(host,call,note,catalog,store,world)
    local tracker=Track.new(host,call)
    local r={posts={},owned={},tier=2,clock=0,next=0}
    local function test(n,s,...)
        local ok,v=call(n,s,...);return ok and v==true
    end
    local function pos(h)
        local ok,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
        if ok and type(x)=="number" and type(y)=="number" and type(z)=="number" then return {x=x,y=y,z=z} end
    end
    local function same(j)
        if not j.h or not host.native.handle_valid(j.h) then return false end
        local ok,v=call("ENTITY::GET_ENTITY_MODEL","h->u64",j.h)
        return ok and store.hash(v)==j.model
    end
    local function drop(j)
        if not j.h then return end
        r.owned[j.h]=nil
        if same(j) then
            call("TASK::CLEAR_PED_TASKS","h,b->",j.h,false)
            call("ENTITY::FREEZE_ENTITY_POSITION","h,b->",j.h,false)
            call("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS","h,b->",j.h,false)
            local b=buffer.create(16);buffer.writestring(b,0,j.h)
            call("ENTITY::SET_PED_AS_NO_LONGER_NEEDED","buf->",b)
        end
    end
    local function finish(j)
        tracker:release(j)
        call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED","u64->",j.model)
        r.job=nil
    end
    function r:clear(zone,unload)
        for i=#self.posts,1,-1 do
            if not zone or self.posts[i].zone==zone then drop(table.remove(self.posts,i)) end
        end
        local j=self.job
        if j and (not zone or j.zone==zone) then
            j.cancel=true
            if unload or not j.request then finish(j) end
        end
    end
    function r:order(player,zones)
        if self.job then note("Guard deployment pending");return end
        local p=pos(player);local zone
        if not p then return end
        for _,v in ipairs(zones) do
            if (p.x-v.x)^2+(p.y-v.y)^2<=9.5^2 and math.abs(p.z-v.z)<3.8 then zone=v;break end
        end
        if not zone then note("Stand inside a shelter. M marks a shelter");return end
        if #self.posts>=24 then note("24 guard posts active");return end
        for _,v in ipairs(self.posts) do if distance(p,v.p)<2.25 then note("Move 1.5 m from existing guard");return end end
        if not tracker:tracked() then note("Tracked ped creation unavailable");return end
        local row=catalog[self.tier]
        for _,name in ipairs(row.models) do
            local m=store.hash(name) or store.hash(host.mm3_64(name))
            if m and test("STREAMING::IS_MODEL_VALID","u64->b",m) and test("STREAMING::IS_MODEL_A_PED","u64->b",m) and call("STREAMING::REQUEST_MODEL","u64->",m) then
                local ok,heading=call("ENTITY::GET_ENTITY_HEADING","h->f32",player)
                self.job={zone=zone,p=p,model=m,label=row.label,heading=ok and heading or 0,deadline=self.clock+18}
                note("Post marked. Step 2 m away to deploy");return
            end
        end
        note("No supported guard model for this role")
    end
    function r:tick(dt,player,build,key,play)
        self.clock=self.clock+dt
        if build.active and play then
            if key("O") then self.tier=self.tier%3+1;note(catalog[self.tier].label.." guard selected") end
            if key("U") then
                if self.job then self.job.cancel=true
                elseif #self.posts>0 then drop(table.remove(self.posts)) end
                note("Guard order undone")
            end
            if key("L") then self:order(player,build.zones) end
        end
        local j=self.job
        if j and not j.request then
            local p=pos(player)
            if j.cancel or not play or self.clock>j.deadline or not p or distance(p,j.p)>1600 then finish(j);note("Guard order cancelled")
            elseif distance(p,j.p)>=4 and test("STREAMING::HAS_MODEL_LOADED","u64->b",j.model) then
                if tracker:start(j,j.model,j.p,j.heading) then j.deadline=self.clock+30
                else finish(j);note("Guard spawn refused") end
            end
        elseif j then
            local list=tracker:results(j,{})
            if list and list[1] then
                j.h=list[1];finish(j)
                if j.h==player or not same(j) or not test("PED::IS_PED_HUMAN","h->b",j.h) then note("Guard identity unconfirmed");return end
                if j.cancel or not play then drop(j);return end
                if not test("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",j.h) then call("ENTITY::SET_ENTITY_AS_MISSION_ENTITY","h,b,b->",j.h,true,false) end
                if not test("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",j.h) or
                    not call("ENTITY::FREEZE_ENTITY_POSITION","h,b->",j.h,true) or
                    not call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET","h,v3,b,b,b,f32->",j.h,j.p.x,j.p.y,j.p.z,false,false,false,0.0) then
                    drop(j);note("Guard post refused");return
                end
                call("TASK::CLEAR_PED_TASKS","h,b->",j.h,false)
                call("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS","h,b->",j.h,true)
                call("ENTITY::SET_ENTITY_HEADING","h,f32->",j.h,j.heading)
                self.owned[j.h]=true;table.insert(self.posts,j)
                note(j.label.." on watch"..(test("WEAPON::IS_PED_ARMED","h,i32->b",j.h,7) and "" or " / unarmed"))
            elseif not list or self.clock>j.deadline then finish(j);note("Guard spawn not confirmed") end
        end
        if self.clock<self.next or #self.posts==0 then return end
        self.next=self.clock+.5
        for i=#self.posts,1,-1 do
            local g=self.posts[i]
            if not same(g) or test("ENTITY::IS_ENTITY_DEAD","h->b",g.h) then drop(table.remove(self.posts,i))
            else
                local q=pos(g.h)
                if q and distance(q,g.p)>.16 then
                    call("ENTITY::FREEZE_ENTITY_POSITION","h,b->",g.h,true)
                    call("ENTITY::SET_ENTITY_COORDS_NO_OFFSET","h,v3,b,b,b,f32->",g.h,g.p.x,g.p.y,g.p.z,false,false,false,0.0)
                end
                local t=play and world:partyThreat(g.h,g.p) or nil
                if g.target and g.target~=t then call("TASK::CLEAR_PED_TASKS","h,b->",g.h,false);g.target=nil end
                if t and (g.target~=t or self.clock>=g.refresh) then
                    if call("TASK::TASK_COMBAT_PED","h,h,i32,i32,i32,u32->",g.h,t,0,16,6500,0) then g.target=t;g.refresh=self.clock+5 end
                end
            end
        end
    end
    return r
end
return G

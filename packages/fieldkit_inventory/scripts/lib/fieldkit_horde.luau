-- Bounded nonblocking reinforcement queue, separate from ambient conversion.
-- Only new verified human peds are enrolled; no global spawn replacement.
local Track=require("@/fieldkit_tracked_spawn")
local M={}
local function dist(a,b) return (a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2 end
local function finite(v) return type(v)=="number" and v==v and math.abs(v)<1000000 end
local function hash64(v)
    if type(v)~="string" then return nil end
    local n=v:gsub("^0[xX]",""):upper();if #n>16 or not n:match("^%x+$") then return nil end; if not n:find("[1-9A-F]") then return nil end
    return "0x"..string.rep("0",16-#n)..n
end
local function bounded(v,default,min,max)
    if not finite(v) then return default end
    return math.max(min,math.min(max,math.floor(v)))
end
function M.new(host,call,log,config)
    config=config or {}
    local r={clock=0,peds={},spawned={},next=0,scanAt=-99,vehicleAt=-99,vehicleScanAt=0,vehicles={},serial=0,failed={},count=0,
        baseline=bounded(config.baselineTarget,16,1,40),surge=bounded(config.surgeTarget,35,1,60),
        maxSpawned=bounded(config.maxSpawned,24,1,32)}
    local tracker=Track.new(host,call)
    local function valid(h)
        return type(h)=="string" and #h==16 and h~=string.rep(string.char(0),16) and host.native.handle_valid(h)
    end
    local function flag(n,s,...)
        local ok,v=call(n,s,...); return ok and v==true
    end
    local function pos(h)
        if not valid(h) then return nil end
        local ok,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
        if ok and finite(x) and finite(y) and finite(z) then return {x=x,y=y,z=z} end
    end
    local function model(h)
        local ok,v=call("ENTITY::GET_ENTITY_MODEL","h->u64",h)
        if ok then return hash64(v) end
    end
    local function resolve(name)
        local h=hash64(name)
        if h then return h end
        if type(name)~="string" or #name>100 or not name:match("^[%w_]+$") or type(host.mm3_64)~="function" then return nil end
        local ok,v=pcall(host.mm3_64,name:lower()); if ok then return hash64(v) end
    end
    local function isStreetHash(h)
        return h=="0xFBC06C02C6060292" or h=="0x45AB7E764CE674A0" or h=="0xCF33E8150110E5C8" -- vise-validate: model-hash
    end
    local function cleanPed(h,allowDead,allowStreet,fresh)
        if h==r.player or not valid(h) then return false end
        if not flag("ENTITY::IS_ENTITY_A_PED","h->b",h) then return false end
        if not flag("PED::IS_PED_HUMAN","h->b",h) and not ((allowStreet or (r.spawned[h] and r.spawned[h].street)) and isStreetHash(model(h))) then return false end
        local ok,v=call("PED::IS_PED_A_PLAYER","h->b",h);if not ok or v~=false then return false end
        ok,v=call("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",h);if not ok or (v~=false and not fresh) then return false end
        local ok,g=call("PED::IS_PED_IN_GROUP","h,b->b",h,false)
        if not ok or g~=false then return false end
        ok,g=call("PED::IS_PED_IN_ANY_VEHICLE","h,b,b,b->b",h,false,false,false)
        if not ok or g~=false then return false end
        if not allowDead then ok,g=call("ENTITY::IS_ENTITY_DEAD","h->b",h);if not ok or g~=false then return false end end
        return true
    end
    local function outdoor(h)
        local ok,id=call("INTERIOR::GET_INTERIOR_FROM_ENTITY","h->i32",h)
        if not ok or type(id)~="number" then return false end
        local yes,b=call("INTERIOR::IS_VALID_INTERIOR","i32->b",id)
        return yes and b==false
    end
    local function releaseModel(j)
        tracker:release(j)
        if j and j.hash then call("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED","u64->",j.hash) end
    end
    local function fail(j,msg)
        releaseModel(j);r.failed[j.hash]=r.clock+60;if j.street then r.streetRetry=r.clock+25 end;r.job=nil;r.next=r.clock+4
        log("Outbreak horde: "..msg.." "..j.hash)
    end
    function r:cancelSpawn()
        if self.job then releaseModel(self.job);self.job=nil;self.next=self.clock+4 end
    end
    function r:reset()
        releaseModel(self.job);self.job=nil
        -- Spawned actors are not marked mission entities. Leave them to the
        -- ambient population after FieldKit restores their combat/visual state.
        self.peds={};self.spawned={};self.count=0;self.streetCount=0;self.player=nil;self.scanAt=-99;self.next=self.clock+2
        self.failed={};self.streetRetry=0;self.vehicles={};self.vehicleAt=-99;self.vehicleScanAt=0;self.nextTick=0
    end
    function r:observeSpawn(ev)
        local j=self.job
        if not j or j.stage~="arrive" or type(ev)~="table" or ev.kind~="ped" or ev.source~="vise_native" or hash64(ev.model)~=j.hash then return end
        if finite(ev.x) and finite(ev.y) and finite(ev.z) and dist(j.point,ev)<5^2 then j.event=true end
    end
    function r:receive(p,list)
        if p~=self.player then return end
        self.peds=table.clone(list);self.scanAt=self.clock
    end
    function r:receiveVehicles(p,list)
        if p==self.player then self.vehicles=table.clone(list);self.vehicleAt=self.clock end
    end
    function r:isSpawned(h) return self.spawned[h]~=nil end
    function r:isPending(h)
        local j=self.job
        if not j or j.stage~="arrive" or j.before[h] or not valid(h) or model(h)~=j.hash then return false end
        local p=pos(h);return p~=nil and dist(p,j.point)<5^2
    end
    function r:isStreet(h) return self.spawned[h]~=nil and self.spawned[h].street==true and isStreetHash(model(h)) end
    function r:append(list,pp)
        local added,seen={},{}
        for _,h in ipairs(list) do table.insert(added,h);seen[h]=true end
        for h,v in pairs(self.spawned) do
            local p=pos(h)
            if not p or dist(p,pp)>85^2 or not cleanPed(h,true) then self.spawned[h]=nil
            elseif not seen[h] and #added<96 then table.insert(added,h) end
        end
        return added
    end
    local function chooseModel(records,settings,streetFirst,streetOnly,allowStreet)
        local choices={}
        local excluded={}
        if settings.outbreakStreetThrash==false or allowStreet==false then for _,name in ipairs(config.streetThrashModels or {}) do local h=resolve(name);if h then excluded[h]=true end end end
        local function add(h)
            if h and not excluded[h] and r.clock>=(r.failed[h] or 0) and not table.find(choices,h) then table.insert(choices,h) end
        end
        -- Never take a mission model from an existing actor. The optional
        -- explicitly configured model names are requested as new entities only.
        local alternate=bounded(config.alternatePercent,20,0,100)
        if streetFirst or ((r.serial*13)%100)<alternate then
            local street=settings.outbreakStreetThrash~=false and allowStreet~=false and (config.streetThrashModels or {}) or {}
            local ufo=(config.useUfoCandidates==true or settings.outbreakUfoModels==true) and (config.ufoCandidates or {}) or {}
            local function pool(list) for i=1,#list do add(resolve(list[(r.serial+i-1)%#list+1])) end end
            if streetOnly or streetFirst then pool(street);if not streetOnly then pool(ufo) end elseif r.serial%4==0 then pool(ufo);pool(street) else pool(street);pool(ufo) end
        end
        local ordinary={}
        if not streetOnly then
        for _,rec in pairs(records) do
            if rec.inside==false and not rec.cop and not rec.military and not r:isSpawned(rec.h) and cleanPed(rec.h,false) then
                local h=model(rec.h);if h and not table.find(ordinary,h) then table.insert(ordinary,h) end
            end
        end
        table.sort(ordinary)
        if #ordinary>0 then
            for i=1,#ordinary do add(ordinary[(r.serial+i-1)%#ordinary+1]) end
        end
        add("0x4BEC7AD8E68C98D3") -- vise-validate: model-hash; VISE SDK's verified civilian skater model
        end
        for _,h in ipairs(choices) do
            -- The three explicitly identified arcade models may fail pre-load type checks.
            -- Request only those whitelisted IDs and require loaded status and confirmed ped identity.
            if isStreetHash(h) then
                if settings.outbreakStreetThrash~=false and r.clock>=(r.streetRetry or 0) then return h,true end
            elseif flag("STREAMING::IS_MODEL_VALID","u64->b",h) and flag("STREAMING::IS_MODEL_A_PED","u64->b",h) then return h
            else r.failed[h]=r.clock+60 end
        end
    end
    local function spawnPoint(pp,vehicles,minimum)
        -- Choose a road point at a stand-off distance. Use an approximate
        -- height check and clear radius, and avoid steep elevation changes.
        local phase=r.serial*2.399963
        for i=1,12 do
            local a=phase+i*0.52
            local radius=minimum+5+(i%3)*4
            local x,y=pp.x+math.cos(a)*radius,pp.y+math.sin(a)*radius
            local ok,z=call("PATH::GET_APPROX_HEIGHT_FOR_POINT","f32,f32->f32",x,y)
            if ok and finite(z) and math.abs(z-pp.z)<4 then
                local p={x=x,y=y,z=z}
                local a,nx,ny,nz=call("PATH::_FIND_CLOSEST_NAVMESH_POINT","v3,f32,i32->v3",x,y,z,3.0,0)
                local clear=false
                if a and finite(nx) and finite(ny) and finite(nz) and dist(p,{x=nx,y=ny,z=nz})<9 then p={x=nx,y=ny,z=nz};clear=true
                elseif flag("PATH::IS_POINT_ON_ROAD","v3->b",x,y,z) then clear=true end
                for _,h in ipairs(r.peds) do local q=pos(h);if q and dist(p,q)<4^2 then clear=false;break end end
                if clear then for h in pairs(r.spawned) do local q=pos(h);if q and dist(p,q)<4^2 then clear=false;break end end end
                if clear then for _,h in ipairs(vehicles or {}) do local q=pos(h);if q and dist(p,q)<8^2 then clear=false;break end end end
                if clear and (p.x-pp.x)^2+(p.y-pp.y)^2>=minimum^2 and dist(p,pp)<=85^2 then return p end
            end
        end
    end
    function r:tick(clock,player,pp,settings,records,count,near,activeHorde,outside,vehicles,reserved,otherJob)
        self.clock=clock
        if self.player~=player then self:reset();self.player=player end
        local hunt=self.huntRequest
        if self.job and self.job.hunt and self.job.hunt~=hunt then self:cancelSpawn() end
        if not outside or (not hunt and ((not settings.outbreakHordes and settings.outbreakStreetThrash~=true) or settings.outbreakShare<=0 or not settings.outbreakRespawn)) then
            if self.job then releaseModel(self.job);self.job=nil;self.next=clock+12 end
            return
        end
        if clock<(self.nextTick or 0) then return end
        self.nextTick=clock+0.25
        if clock>=self.vehicleScanAt then
            self.vehicleScanAt=clock+0.75
            if host.events and host.events.emit then pcall(host.events.emit,"fieldkit.response.scan") end
        end
        local minimum=math.max(15,math.min(65,hunt and hunt.minimum or settings.outbreakSpawnDistance or 60))
        local limit=settings.outbreakLimit or 40
        local n,unregistered,streetCount=0,0,0
        for h in pairs(self.spawned) do
            if not valid(h) or not cleanPed(h,true) then self.spawned[h]=nil
            elseif not flag("ENTITY::IS_ENTITY_DEAD","h->b",h) then
                n=n+1;if self.spawned[h].street then streetCount=streetCount+1 end;if not records[h] then unregistered=unregistered+1 end
            end
        end
        self.count=n;self.streetCount=streetCount
        local streetNeed=settings.outbreakStreetThrash==true and streetCount<3
        local target=math.min(limit,math.max(settings.outbreakMinimum or 5,activeHorde and self.surge or self.baseline))
        self.target=target
        local j=self.job
        if j then
            if j.stage=="load" and settings.outbreakStreetThrash==false then
                for _,name in ipairs(config.streetThrashModels or {}) do
                    if resolve(name)==j.hash then releaseModel(j);self.job=nil;self.next=clock+1;return end
                end
            end
            if j.stage=="load" and ((j.point.x-pp.x)^2+(j.point.y-pp.y)^2<minimum^2 or dist(j.point,pp)>85^2) then
                releaseModel(j);self.job=nil;self.next=clock+0.5;return
            end
            if j.stage=="arrive" and dist(j.point,pp)>85^2 then fail(j,"player left spawn area");return end
            if clock>=j.deadline then
                fail(j,j.stage=="load" and "model streaming timeout" or ("actor confirmation timeout (scan size "..#self.peds..", nearby model matches "..(j.matches or 0)..", spawn event "..tostring(j.event==true)..")"))
                return
            end
            if j.stage=="load" then
                if otherJob or clock-self.scanAt>2 or count+unregistered+(reserved or 0)>=limit then return end
                if flag("STREAMING::HAS_MODEL_LOADED","u64->b",j.hash) then
                    local p=j.point
                    if clock-self.vehicleAt>2 then return end
                    for _,h in ipairs(self.peds) do
                        local q=pos(h);if q and dist(p,q)<4^2 then fail(j,"spawn point occupied");return end
                        j.before[h]=true
                    end
                    for _,h in ipairs(self.vehicles) do
                        local q=pos(h);if q and dist(p,q)<8^2 then fail(j,"spawn point occupied by vehicle");return end
                    end
                    local heading=math.atan2(pp.y-p.y,pp.x-p.x)-math.pi/2
                    local accepted=tracker:start(j,j.hash,p,heading)
                    if accepted then j.stage="arrive";j.deadline=clock+18;j.submittedScan=self.scanAt;if j.street then log("Outbreak Street Thrash: model loaded; creation submitted "..j.hash) end
                    else fail(j,"create refused") end
                end
            elseif j.request or self.scanAt>j.submittedScan then
                local found=nil;j.matches=0
                if j.request then
                    local candidates=tracker:results(j,self.peds)
                    if not candidates then fail(j,"tracked creation failed");return end
                    local h=candidates[1]
                    if not valid(h) then return end
                    if j.before[h] or records[h] or self.spawned[h] then fail(j,"tracked result already owned");return end
                    local p=pos(h)
                    if p and dist(p,j.point)<5^2 and model(h)==j.hash and cleanPed(h,false,j.street,true) and outdoor(h) then found=h end
                else
                    for _,h in ipairs(self.peds) do
                        if not j.before[h] and not records[h] and not self.spawned[h] and model(h)==j.hash then
                            j.matches=j.matches+1
                            local p=pos(h)
                            if p and dist(p,j.point)<5^2 and cleanPed(h,false,j.street,true) and outdoor(h) then
                                if found then fail(j,"ambiguous actor result");return end
                                found=h
                            end
                        end
                    end
                end
                if found then
                    -- New VISE-created actors can be mission-marked by the
                    -- creator. Release only the exact new actor matched to the
                    -- clear spawn point; never release an existing mission ped.
                    if flag("ENTITY::IS_ENTITY_A_MISSION_ENTITY","h->b",found) then
                        local b=buffer.create(16);buffer.writestring(b,0,found)
                        call("ENTITY::SET_PED_AS_NO_LONGER_NEEDED","buf->",b)
                        if not cleanPed(found,false,j.street) then return end
                    end
                    releaseModel(j);self.job=nil;self.next=clock+1.1
                    if n>=self.maxSpawned or count+unregistered+(reserved or 0)>=limit then return end
                    self.spawned[found]={hash=j.hash,street=j.street==true,hunt=j.hunt}
                    if j.hunt and self.onHuntSpawn and not self.onHuntSpawn(found,j.hunt) then self.spawned[found]=nil;return end
                    self.count=n+1
                    -- VISE created peds may arrive hidden. Only touch the newly
                    -- confirmed actor, already validated as non-mission and human.
                    call("ENTITY::SET_ENTITY_VISIBLE","h,b->",found,true)
                    call("ENTITY::SET_ENTITY_ALPHA","h,i32,b->",found,255,false)
                    call("ENTITY::PLACE_ENTITY_ON_GROUND_PROPERLY","h,b->b",found,false)
                    log("Outbreak horde: "..(j.street and "Street Thrash" or "reinforcement").." confirmed "..j.hash)
                end
            end
            return
        end
        if otherJob or clock<self.next or clock-self.scanAt>1.5 or clock-self.vehicleAt>2 or n>=self.maxSpawned
            or count+unregistered+(reserved or 0)>=limit or (not hunt and not streetNeed and (not settings.outbreakHordes or near+unregistered>=target)) then return end
        if not tracker:available() then return end
        self.next=clock+3;self.serial=(self.serial+37)%10000
        local point=spawnPoint(pp,self.vehicles,minimum)
        if not point or (not hunt and self.blocked and self.blocked(point)) or (hunt and dist(point,hunt.site)>hunt.radius^2) then return end
        local h,street=chooseModel(records,settings,streetNeed or hunt~=nil,not hunt and ((not settings.outbreakHordes and near+unregistered>=math.min(target,settings.outbreakMinimum or 5)) or near+unregistered>=target),streetCount<3)
        if not h then self.next=clock+15;return end
        if not call("STREAMING::REQUEST_MODEL","u64->",h) then self.failed[h]=clock+60;return end
        local before={}
        for _,ped in ipairs(self.peds) do before[ped]=true end
        self.job={hash=h,point=point,before=before,street=street,hunt=hunt,stage="load",deadline=clock+(street and 15 or 7)}
        if street then log("Outbreak Street Thrash: requested model "..h) end
    end
    return r
end
return M

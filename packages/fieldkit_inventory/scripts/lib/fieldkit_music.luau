-- No mixer/global volume changes. Station hash is a tuning proxy, not measured sound.
local M={}
function M.new(host,call)
    local r={clock=0,due=0,nextScan=0,vehicles={},received=-10,blocked=false,status="Waiting for gameplay",code=0}
    local function valid(h) return type(h)=="string" and host.native.handle_valid(h) end
    local function pos(h)
        if not valid(h) then return nil end
        local ok,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
        if ok and type(x)=="number" and type(y)=="number" and type(z)=="number" and math.abs(x)<100000 and math.abs(y)<100000 and math.abs(z)<100000 then return {x=x,y=y,z=z} end
    end
    local function near(p,q,rad)
        return p and q and (p.x-q.x)^2+(p.y-q.y)^2+(p.z-q.z)^2<=rad*rad
    end
    local function station(v)
        if not valid(v) then return nil end
        local ok,id=call("AUDIO::_GET_ENTITY_RADIO_STATION","h->u32",v)
        if ok and type(id)=="number" and id>=0 and id<4294967295 then return id end
    end
    local function tuned(id,c)
        return id~=nil and id~=0 and id~=0x077E9145 and id~=c.musicOffHash
    end
    -- VISE 1.2 SDK verifies the local radio state separately from the
    -- remembered station. A tuned but switched-off radio must not pause us.
    local function audibleLocal(car,c)
        if not car then return false end
        if host.native.resolve then
            local found,hash=pcall(host.native.resolve,"AUDIO::_GET_LOCAL_PLAYER_RADIO_IS_ON")
            if found and hash and hash~=0 then
                local ok,on=call("AUDIO::_GET_LOCAL_PLAYER_RADIO_IS_ON","->b")
                if ok and type(on)=="boolean" then return on end
            end
        end
        return tuned(station(car),c)
    end
    local function vehicle(ped)
        local ok,v=call("PED::GET_VEHICLE_PED_IS_USING","h,b->h",ped,false)
        if ok and valid(v) then return v end
    end
    function r:receive(ped,list)
        self.vehicles=list;self.received=self.clock;self.ped=ped
    end
    function r:zone(c,ped)
        local p=pos(ped)
        if not p then return "Return to a valid gameplay location" end
        for i,q in ipairs(c.musicZones) do
            if near(p,q,c.musicRadius) then table.remove(c.musicZones,i);return "Music zone removed" end
        end
        if #c.musicZones>=32 then return "32 zones saved. Remove a zone first." end
        table.insert(c.musicZones,p);return "Music zone saved"
    end
    function r:calibrate(c,ped)
        local id=station(vehicle(ped))
        if id==nil then return "Use while seated with radio OFF" end
        c.musicOffHash=id;return "Radio OFF station saved"
    end
    local function emit(name,data)
        if host.events and host.events.emit then pcall(host.events.emit,name,{data=data}) end
    end
    function r:send(c,state)
        local packet=string.format("%d,%d,%d,%d,%d,%d",state,c.musicSlot,c.musicLoop and 1 or 0,c.musicVolume,c.musicIn,c.musicOut)
        if packet~=self.last or self.clock>=(self.heartbeat or 0) then
            emit("fieldkit.music",packet);self.last=packet;self.heartbeat=self.clock+1
        end
    end
    function r:stop(c)
        if self.last then self:send(c,0) end
        self.last=nil;self.blocked=false;self.started=false;self.clearAt=nil;self.code=0;self.status="Off"
    end
    function r:update(c,dt,ped,active)
        self.clock=self.clock+dt
        if not c.enabled or not c.musicEnabled then self:stop(c);return end
        if self.clock<self.due then return end
        self.due=self.clock+.2
        if not active or not valid(ped) then
            if self.started then self:send(c,2) end
            self.status="Waiting for gameplay";return
        end
        local car=vehicle(ped)
        local radio=c.musicRadio and audibleLocal(car,c)
        local ambient=false
        if c.musicAmbient then
            local p=pos(ped)
            for _,q in ipairs(c.musicZones) do
                if near(p,q,c.musicRadius+(self.zoneActive and 2 or 0)) then ambient=true;break end
            end
            self.zoneActive=ambient
            if self.clock>=self.nextScan then
                self.nextScan=self.clock+.75
                if host.events and host.events.emit then pcall(host.events.emit,"fieldkit.response.scan") end
            end
            if p and self.ped==ped and self.clock-self.received<1.65 and not ambient then
                for i=1,math.min(#self.vehicles,12) do
                    local h=self.vehicles[i]
                    if h~=car and near(p,pos(h),self.carActive and 8 or 6) and tuned(station(h),c) then ambient=true;break end
                end
                self.carActive=ambient
            end
        end
        if radio or ambient then
            self.clearAt=nil;self.blocked=true
        elseif self.blocked then
            self.clearAt=self.clearAt or self.clock
            if self.clock-self.clearAt>=c.musicDelay/10 then self.blocked=false;self.clearAt=nil end
        end
        self.started=true
        self:send(c,self.blocked and 2 or 1)
        self.status=radio and "Vehicle station" or ambient and "Nearby music zone / station" or self.blocked and "Resume delay" or
            self.code==-c.musicSlot and "MP3 unavailable - check vise.log" or self.code==300+c.musicSlot and "Finished" or self.code==100+c.musicSlot and "Playing" or "Waiting for music bridge"
    end
    if host.events and host.events.on then
        host.events.on("fieldkit.music.status",function(msg)
            if type(msg)=="table" and type(msg.state)=="number" then r.code=msg.state end
        end)
    end
    return r
end
return M

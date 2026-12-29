-- FieldKit Lab: clothing-specific upgrades, native 1.0.2.1 effects.
-- Kinematic noclip: native locks acquired once, released on exit.
local P={}
P.slots={{kind="feet",label="Shoes"},{kind="legs",label="Pants"},{kind="top",label="Shirt"},{kind="outer",label="Jacket"},{kind="hands",label="Gloves"},{kind="armor",label="Body Armor"},{kind="helmet",label="Helmet"}}
P.jump={0,8,12,17}
P.punch={1,2,5,10}
function P.upgrade(pack,item)
    if not pack or not item or item.type~="clothing" then return nil end
    local u=pack.upgrades[item.kit]
    if u and u.kind==item.kind then return u end
    return nil
end
function P.armorBonus(level)
    level=math.clamp(level or 0,0,10000)
    return {level=level,maxHealth=level*0.0001,resist=level*0.00005,xp=level*0.0002}
end
function P.armorStats(pack,worn)
    local result=P.armorBonus(0);result.helmetLevel=0;result.vestLevel=0
    local seen={}
    for _,item in ipairs(worn or {}) do
        if (item.kind=="armor" or item.kind=="helmet") and not seen[item.kind] then
            seen[item.kind]=true;local u=P.upgrade(pack,item)
            if u then
                local a=P.armorBonus(u.level)
                result.level+=a.level;result.maxHealth+=a.maxHealth;result.xp+=a.xp
                result.resist=1-(1-result.resist)*(1-a.resist)
                if item.kind=="helmet" then result.helmetLevel=u.level else result.vestLevel=u.level end
            end
        end
    end
    return result
end
function P.describe(kind,level,flight)
    if kind=="feet" then
        return (level>0 and ("Jump "..P.jump[level+1].." m/s") or "Normal jump")..(flight and " | FLIGHT ON" or "")
    elseif kind=="armor" or kind=="helmet" then local a=P.armorBonus(level);return string.format("HP +%.2f%% | ARM +%.3f%% | XP +%.2f%%",a.maxHealth*100,a.resist*100,a.xp*100)
    elseif kind=="hands" then return "Punch x"..P.punch[level+1]
    else return "+"..(level*5).."% damage resistance" end
end
function P.stats(pack,worn)
    local stats={jump=0,armor=0,punch=1,flight=false,any=false}
    local seen={}
    for _,item in ipairs(worn) do
        local u=P.upgrade(pack,item)
        if u and not seen[item.kind] then
            seen[item.kind]=true; stats.any=true
            if item.kind=="feet" then stats.jump=P.jump[u.level+1]; stats.flight=u.flight
            elseif item.kind=="hands" then stats.punch=P.punch[u.level+1]
            elseif item.kind=="armor" or item.kind=="helmet" then stats.bodyArmor=1-(1-(stats.bodyArmor or 0))*(1-P.armorBonus(u.level).resist)
            else stats.armor+=u.level*0.05 end
        end
    end
    stats.armor=math.min(0.45,stats.armor)
    return stats
end
function P.new(host,notify)
    local self={ped=nil,armor=nil,punch=nil,basePunch=nil,flight=false,landing=false,lift=0,cooldown=0,prevZ=0,failedNames={}}
    local function c(name,sig,...)
        if not host.native.available() then return false end
        local ok,a,b,d=pcall(host.native.call,name,sig,...)
        if not ok and not self.failedNames[name] then
            self.failedNames[name]=true
            if host.log then host.log("FieldKit Lab: "..name.." unavailable: "..tostring(a)) end
        end
        return ok,a,b,d
    end
    local function valid(a) return type(a)=="number" and a==a and math.abs(a)<100000 end
    -- Only applies velocity while a fresh wall contact exists. No collision,
    -- gravity, ragdoll, animation or freeze flags to restore on unload.
    function self:pace(ped,dt,enabled,bonus,swimBonus)
        if self.swimmer and (not enabled or self.swimmer~=ped or not swimBonus or swimBonus<=0) then c("PED::_CLEAR_PED_MOVE_RATE_OVERRIDE","h->",self.swimmer);self.swimmer=nil end
        if enabled and (swimBonus or 0)>0 then local ok,v=c("PED::IS_PED_SWIMMING","h->b",ped);if ok and v then if self.runner then c("PED::_CLEAR_PED_MOVE_RATE_OVERRIDE","h->",self.runner);self.runner=nil end;if c("PED::SET_PED_MOVE_RATE_OVERRIDE","h,f32->",ped,1+swimBonus) then self.swimmer=ped end;return elseif self.swimmer then c("PED::_CLEAR_PED_MOVE_RATE_OVERRIDE","h->",self.swimmer);self.swimmer=nil end end
        if self.runner and (not enabled or self.runner~=ped or bonus==0) then
            c("PED::_CLEAR_PED_MOVE_RATE_OVERRIDE","h->",self.runner);self.runner=nil
        end
        self.paceBonus=enabled and math.clamp(bonus or 0,-.55,.7) or 0
        if not enabled then self.sample=nil;return end
        self.timer=(self.timer or 0)+dt
        if self.timer<.12 and bonus==0 then return end
        local ok,x,y,z=c("ENTITY::GET_ENTITY_VELOCITY","h,i32->v3",ped,-1)
        local moving=ok and valid(x) and valid(y) and valid(z) and x*x+y*y>(bonus<0 and .5 or 8) and math.abs(z)<1.3
        if moving then
            for _,k in ipairs({"PED::IS_PED_SWIMMING","PED::IS_PED_RAGDOLL","PED::IS_PED_CLIMBING"}) do
                local a,b=c(k,"h->b",ped)
                if not a or b~=false then moving=false;break end
            end
        end
        if self.timer>=.12 then
            local span=self.timer;self.timer=0
            local last=self.sample;self.sample=nil
            if moving then
                local a,n=c("PED::_GET_PED_STAMINA","h->f32",ped)
                if a and valid(n) then
                    if last and last.ped==ped and span<.4 then
                        local rate=(last.n-n)/span
                        if rate>.05 and rate<30 then self.runCost=rate;self.costPed=ped end
                    end
                    self.sample={ped=ped,n=n}
                end
            end
        end
        if moving and bonus~=0 then
            if c("PED::SET_PED_MOVE_RATE_OVERRIDE","h,f32->",ped,1+math.clamp(bonus,-.55,.7)) then self.runner=ped end
        elseif self.runner then c("PED::_CLEAR_PED_MOVE_RATE_OVERRIDE","h->",self.runner);self.runner=nil end
    end
    local function consume(q,ped,dt)
        local _,infinite=c("PED::GET_PED_CONFIG_FLAG","h,i32->b",ped,540)
        local _,factor=c("PED::_GET_STAMINA_DEPLETION_MULTIPLIER","h->f32",ped)
        if infinite==true or factor==0 then q.cap=nil;return true end
        local ok,n=c("PED::_GET_PED_STAMINA","h->f32",ped)
        if not ok or not valid(n) or n<=.01 then return false end
        local rate=self.costPed==ped and self.runCost or 5*(valid(factor) and factor or 1)
        local target=math.max(0,math.min(n,q.cap or n)-math.clamp(dt or .016,0,.15)*rate)
        local a,v=c("PED::CHANGE_PED_STAMINA","h,f32->b",ped,target-n)
        q.cap=target
        return a and v~=false and target>0
    end
    function self:stopGrip()
        if self.gripPed then
            if host.native.handle_valid and not host.native.handle_valid(self.gripPed) then self.gripPed=nil
            elseif c("ENTITY::SET_ENTITY_HAS_GRAVITY","h,b->",self.gripPed,true) then self.gripPed=nil end
        end
        self.wall=nil
    end
    local function gripStep(self,ped,now,move,right,cost,dt)
        local q=self.wall
        self.wall=nil
        if not ped or not valid(move) then return end
        if not q or q.ped~=ped or now<q.tick or now-q.tick>.6 then
            q={ped=ped,tick=now,nextProbe=now}
        end
        q.tick=now
        local ok,x,y,z=c("ENTITY::GET_ENTITY_COORDS","h,b->v3",ped,true)
        local got,_,__,yaw=c("CAMERA::GET_GAMEPLAY_CAM_ROT","i32->v3",2)
        if not ok or not got or not valid(yaw) or not valid(x) or not valid(y) or not valid(z) then return end
        local dx,dy=-math.sin(yaw),math.cos(yaw)
        if q.crest then
            if move<.2 or now-q.sent>.5 or dx*q.dx+dy*q.dy<.85 then return end
            local hit=buffer.create(4)
            local ok,state=c("SHAPETEST::GET_SHAPE_TEST_RESULT","i32,buf,buf,buf,buf,b->u32",q.crest,hit,buffer.create(16),buffer.create(16),buffer.create(16),false)
            if not ok or (state~=1 and state~=2) then return end
            if state==2 then
                if buffer.readi32(hit,0)~=0 then return end
                q.launch=true
            end
        elseif q.id then
            local hit,pos,n,h=buffer.create(4),buffer.create(16),buffer.create(16),buffer.create(16)
            local yes,state=c("SHAPETEST::GET_SHAPE_TEST_RESULT","i32,buf,buf,buf,buf,b->u32",q.id,hit,pos,n,h,false)
            if not yes or now-q.sent>.5 or (state~=1 and state~=2) then return end
            if state==2 then
                q.id=nil
                q.untilAt=nil
                if buffer.readi32(hit,0)~=0 then
                    local nx,ny,nz=buffer.readf32(n,0),buffer.readf32(n,4),buffer.readf32(n,8)
                    local px,py=buffer.readf32(pos,0),buffer.readf32(pos,4)
                    if not valid(nx) or not valid(ny) or not valid(nz) or not valid(px) or not valid(py)
                        or math.abs(nz)>.85 or nx*dx+ny*dy>-.12 then return end
                    local obj=buffer.readstring(h,0,16)
                    if host.native.handle_valid(obj) then
                        for _,kind in ipairs({"ENTITY::IS_ENTITY_A_PED"}) do
                            local a,b=c(kind,"h->b",obj)
                            if not a or b~=false then return end
                        end
                    end
                    q.x,q.y,q.nx,q.ny,q.untilAt=px,py,nx,ny,now+.45
                    q.base=q.base or z
                elseif q.attached and move>.2 and z-q.base>.12 and dx*q.nx+dy*q.ny<-.75 and (x-q.x)^2+(y-q.y)^2<1 then
                    local clear,id=c("SHAPETEST::START_SHAPE_TEST_CAPSULE","v3,v3,f32,i32,h,i32->i32",x,y,z+.38,x+dx*1.15,y+dy*1.15,z+.65,.32,511,ped,7)
                    if not clear or type(id)~="number" or id<=0 then return end
                    q.crest,q.sent,q.dx,q.dy=id,now,dx,dy
                end
            end
        end
        if not q.crest and not q.id and now>=q.nextProbe then
            local height=z+(q.attached and .10 or .35)
            local yes,id=c("SHAPETEST::START_SHAPE_TEST_CAPSULE","v3,v3,f32,i32,h,i32->i32",x,y,height,x+dx*1.15,y+dy*1.15,height,.32,511,ped,7)
            if not yes or type(id)~="number" or id<=0 then return end
            q.id,q.sent,q.nextProbe=id,now,now+.055
        end
        if q.crest or (q.untilAt and now<=q.untilAt) then
            if (x-q.x)^2+(y-q.y)^2>1.75 or q.nx*dx+q.ny*dy>-.2 then return end
            for _,flag in ipairs({"IS_PED_SWIMMING","IS_PED_RAGDOLL"}) do
                local a,b=c("PED::"..flag,"h->b",ped)
                if not a or b~=false then return end
            end
            if (move>.2 or q.launch) and cost then
                if not consume(q,ped,dt) then return end
            else q.cap=nil end
            if q.launch then
                c("ENTITY::SET_ENTITY_COORDS_NO_OFFSET","h,v3,b,b,b,f32->",ped,x+q.dx*.65,y+q.dy*.65,z+.38,false,false,false,0.0)
                c("ENTITY::SET_ENTITY_VELOCITY","h,v3->",ped,q.dx*2,q.dy*2,2.0)
                return
            end
            local speed=math.abs(move)<.2 and 0 or math.clamp(move,-1,1)*2.35*(1+(self.artifactClimb or 0))
            local side=math.abs(right or 0)>.2 and right*1.65 or 0
            local gap=(x-q.x)*q.nx+(y-q.y)*q.ny
            local push=math.clamp((.48-gap)*5,-1.65,1.2)
            local step=math.clamp(dt or .016,0,.075)
            -- Normal locomotion cancels upward velocity. Move incrementally parallel to the verified wall instead.
            local nx=x+(q.nx*push-q.ny*side)*step
            local ny=y+(q.ny*push+q.nx*side)*step
            if not c("ENTITY::SET_ENTITY_COORDS_NO_OFFSET","h,v3,b,b,b,f32->",ped,nx,ny,z+speed*step,false,false,false,0.0) then return end
            c("ENTITY::SET_ENTITY_VELOCITY","h,v3->",ped,q.nx*push-q.ny*side,q.ny*push+q.nx*side,speed)
            if not q.attached then notify("Wall grip  /  Forward up   Back down   Release to let go") end
            q.attached=true
        else q.attached=false;q.base=nil end
        self.wall=q
    end
    function self:grip(ped,now,move,right,cost,dt)
        if self.gripPed and self.gripPed~=ped then self:stopGrip() end
        gripStep(self,ped,now,move,right,cost,dt)
        if self.wall and self.wall.attached then
            if not self.gripPed and c("ENTITY::SET_ENTITY_HAS_GRAVITY","h,b->",ped,false) then self.gripPed=ped end
        elseif self.gripPed then
            -- Keep a pending probe but restore gravity while contact is lost.
            local q=self.wall;self:stopGrip();self.wall=q
        end
    end
    local function velocity(x,y,z)
        if not valid(x) or not valid(y) or not valid(z) then return false end
        return c("ENTITY::SET_ENTITY_VELOCITY","h,v3->",self.ped,x,y,z)
    end
    local function rawMove(x,y,z)
        if not valid(x) or not valid(y) or not valid(z) then return false end
        if not c("ENTITY::SET_ENTITY_COORDS_NO_OFFSET","h,v3,b,b,b,f32->",self.ped,x,y,z,false,false,false,0.0) then return false end
        self.x,self.y,self.z=x,y,z
        return true
    end
    -- Game-tested ABI from matching VISE 1.0.2.1 reference. Luau's buf
    -- marshaller creates 16-byte-aligned native scratch and copies back.
    -- Capsule through the path, not just a ray to the destination: frozen
    -- coordinate transport would otherwise pass through thin walls.
    local function pollSweep()
        local q=self.sweep
        if not q then return true end
        local hit,point,normal,entity=buffer.create(4),buffer.create(16),buffer.create(16),buffer.create(16)
        local ok,result=c("SHAPETEST::GET_SHAPE_TEST_RESULT","i32,buf,buf,buf,buf,b->u32",q.id,hit,point,normal,entity,false)
        if ok and result==1 and (q.age or 0)<0.5 then return true end
        self.sweep=nil
        if not ok or result~=2 then
            self.fx,self.fy,self.fz=0,0,0
            if not self.blocked then notify("Flight collision check unavailable - hovering") end
            self.blocked=true; return true
        end
        if buffer.readi32(hit,0)~=0 then
            self.fx,self.fy,self.fz=0,0,0
            if not self.blocked then notify("Flight impact - steer away") end
            self.blocked=true
            return true
        end
        self.blocked=false
        return rawMove(q.x,q.y,q.z)
    end
    local function moveTo(x,y,z)
        if not valid(x) or not valid(y) or not valid(z) then return false end
        if self.sweep then return true end
        if math.abs(x-self.x)+math.abs(y-self.y)+math.abs(z-self.z)<0.0001 then return true end
        local ok,id=c("SHAPETEST::START_SHAPE_TEST_CAPSULE","v3,v3,f32,i32,h,i32->i32",self.x,self.y,self.z+0.65,x,y,z+0.65,0.5,511,self.ped,7)
        if not ok or type(id)~="number" or id<=0 then
            self.fx,self.fy,self.fz=0,0,0
            if not self.blocked then notify("Flight collision sweep refused - hovering") end
            self.blocked=true; return true
        end
        self.sweep={id=id,x=x,y=y,z=z,age=0}
        return pollSweep()
    end
    function self:stopFlight()
        if self.flight and self.ped then
            if not host.native.available() then return false end
            -- Release even if one call fails; retry failed lock release next tick.
            if self.lockC and c("ENTITY::SET_ENTITY_COLLISION","h,b,b,b->",self.ped,not self.oldCollision,false,false) then self.lockC=false end
            if self.lockG and c("ENTITY::SET_ENTITY_HAS_GRAVITY","h,b->",self.ped,true) then self.lockG=false end
            if self.lockR and c("PED::SET_PED_CAN_RAGDOLL","h,b->",self.ped,true) then self.lockR=false end
            if self.lockF and c("ENTITY::FREEZE_ENTITY_POSITION","h,b->",self.ped,false) then self.lockF=false end
            if self.lockC or self.lockG or self.lockR or self.lockF then return false end
        end
        self.flight=false; self.landing=false; self.lift=0; self.fx=0; self.fy=0; self.fz=0; self.sweep=nil; self.blocked=false
        return true
    end
    function self:reset(keepPace)
        if not keepPace and self.swimmer then c("PED::_CLEAR_PED_MOVE_RATE_OVERRIDE","h->",self.swimmer);self.swimmer=nil end
        if not keepPace then self:stopGrip() end
        if not keepPace and self.runner then self:pace(nil,0,false,0) end
        if not self.ped then return end
        if host.native.available() and host.native.handle_valid and not host.native.handle_valid(self.ped) then
            self.ped=nil; self.flight=false; self.landing=false; self.armor=nil; self.punch=nil; self.basePunch=nil; return
        end
        self:stopFlight()
        if self.armor~=nil and c("PED::_SET_TOTAL_PED_DAMAGE_MODIFIER","h,f32->",self.ped,1.0) then self.armor=nil end
        if self.punch~=nil and c("PED::_SET_DAMAGE_MODIFIER_FOR_DAMAGE_TYPE","h,i32,f32->",self.ped,2,self.basePunch or 1.0) then
            self.punch=nil; self.basePunch=nil
        end
        if not self.flight and self.armor==nil and self.punch==nil then self.ped=nil end
        self.prevZ=0; self.cooldown=0;self.jumpLatch=nil
    end
    function self:update(ped,stats,dt,input,unarmed)
        if self.ped and self.ped~=ped then self:reset(); if self.ped then return end end
        if not ped or not stats.any then self:reset(); return end
        self.ped=ped
        self.cooldown=math.max(0,self.cooldown-dt)
        -- Verified incoming-only scaler. Restore default on removal; game armor
        -- zones stay native. Do not use simultaneously with other defense mods.
        local armor=1-stats.armor
        if stats.armor>0 and self.armor~=armor then
            if c("PED::_SET_TOTAL_PED_DAMAGE_MODIFIER","h,f32->",ped,armor) then self.armor=armor end
        elseif stats.armor==0 and self.armor~=nil then
            if c("PED::_SET_TOTAL_PED_DAMAGE_MODIFIER","h,f32->",ped,1.0) then self.armor=nil end
        end
        -- Type 2 is melee; only enable while the active weapon is unarmed.
        local punch=unarmed and stats.punch or 1
        if punch~=1 then
            if self.basePunch==nil then
                local ok,b=c("PED::_GET_DAMAGE_MODIFIER_FOR_DAMAGE_TYPE","h,i32->f32",ped,2)
                if ok and valid(b) and b>=0 and b<=20 then self.basePunch=b end
            end
            if self.basePunch~=nil then
                local target=math.min(20,self.basePunch*punch)
                if self.punch~=target and c("PED::_SET_DAMAGE_MODIFIER_FOR_DAMAGE_TYPE","h,i32,f32->",ped,2,target) then self.punch=target end
            end
        elseif self.punch~=nil then
            if c("PED::_SET_DAMAGE_MODIFIER_FOR_DAMAGE_TYPE","h,i32,f32->",ped,2,self.basePunch or 1.0) then
                self.punch=nil; self.basePunch=nil
            end
        else self.basePunch=nil end
        self.flightEligible=stats.flight==true;self.jumpTarget=stats.jump
        if not stats.flight and self.flight then self:stopFlight(); return end
        if input.allowMove and input.toggleFlight and not stats.flight then notify("Flight needs enabled upgrade on equipped shoes") end
        if input.allowMove and input.toggleFlight and stats.flight then
            if self.gripPed then self:stopGrip() end
            if self.flight and self.landing then
                self.landing=false; notify("Landing cancelled - hovering")
            elseif self.flight then
                self.landing=true; self.fx=0; self.fy=0; self.fz=0; self.sweep=nil; notify("Landing - toggle flight to cancel")
            else
                local of,foot=c("PED::IS_PED_ON_FOOT","h->b",ped)
                local os,swim=c("PED::IS_PED_SWIMMING","h->b",ped)
                local orag,rag=c("PED::IS_PED_RAGDOLL","h->b",ped)
                local op,x,y,z=c("ENTITY::GET_ENTITY_COORDS","h,b->v3",ped,true)
                local oc,disabled=c("ENTITY::GET_ENTITY_COLLISION_DISABLED","h->b",ped)
                if of and foot==true and os and swim==false and orag and rag==false and op and valid(x) and valid(y) and valid(z) and oc and type(disabled)=="boolean" then
                    self.oldCollision=disabled; self.flight=true; self.landing=false
                    self.x,self.y,self.z=x,y,z; self.fx,self.fy,self.fz=0,0,0; self.lift=0.6; self.stream=0
                    local a=c("PED::SET_PED_CAN_RAGDOLL","h,b->",ped,false)
                    local b=c("ENTITY::SET_ENTITY_HAS_GRAVITY","h,b->",ped,false)
                    local d=c("ENTITY::SET_ENTITY_COLLISION","h,b,b,b->",ped,true,false,false)
                    local f=c("ENTITY::FREEZE_ENTITY_POSITION","h,b->",ped,true)
                    self.lockR,self.lockG,self.lockC,self.lockF=a,b,d,f
                    if a and b and d and f and velocity(0,0,0) then notify("Drone flight - collision enabled, release to hover")
                    else self:stopFlight(); notify("Flight locks unavailable") end
                else notify("Flight requires standing on foot") end
            end
        end
        if self.flight then
            dt=math.clamp(dt,0,0.08)
            if self.sweep then self.sweep.age+=dt end
            if not pollSweep() then self:stopFlight(); return end
            self.stream+=dt
            if self.stream>=0.2 then self.stream=0; c("STREAMING::REQUEST_COLLISION_AT_COORD","v3->",self.x,self.y,self.z) end
            if not input.allowMove then self.fx,self.fy,self.fz=0,0,0; return end
            if self.landing then
                local outZ,outN=buffer.create(4),buffer.create(16)
                local ok,hit=c("MISC::GET_GROUND_Z_AND_NORMAL_FOR_3D_COORD","v3,buf,buf->b",self.x,self.y,self.z+0.5,outZ,outN)
                local height=ok and hit==true and self.z-buffer.readf32(outZ,0) or nil
                if not valid(height) or height<0 then self.landing=false; notify("Ground unavailable - hovering"); return end
                if height<=1.4 then
                    self:stopFlight(); notify("Flight ended")
                elseif not moveTo(self.x,self.y,self.z-math.min(6*dt,height-1.2)) then self:stopFlight() end
                return
            end
            local ok,pitch,_,yaw=c("CAMERA::GET_GAMEPLAY_CAM_ROT","i32->v3",2)
            if not ok or not valid(pitch) or not valid(yaw) then return end
            local speed=input.boost and 65 or 24
            local forward,right,up=input.forward,input.right,input.up
            local x=-math.sin(yaw)*math.cos(pitch)*forward+math.cos(yaw)*right
            local y=math.cos(yaw)*math.cos(pitch)*forward+math.sin(yaw)*right
            local z=math.sin(pitch)*forward+up
            local len=math.max(1,math.sqrt(x*x+y*y+z*z))
            local blend=1-math.exp(-7*dt)
            self.fx+=(x*speed/len-self.fx)*blend; self.fy+=(y*speed/len-self.fy)*blend
            local targetZ=z*speed/len
            if self.lift>0 then self.lift=math.max(0,self.lift-dt); targetZ=math.max(4,targetZ) end
            self.fz+=(targetZ-self.fz)*blend
            if math.abs(self.fx)<0.03 then self.fx=0 end
            if math.abs(self.fy)<0.03 then self.fy=0 end
            if math.abs(self.fz)<0.03 then self.fz=0 end
            local nz=self.z+self.fz*dt
            local oh,height=c("ENTITY::GET_ENTITY_HEIGHT_ABOVE_GROUND","h->f32",ped)
            if oh and valid(height) and self.fz<0 and height>=0 and height<1.2-self.fz*dt then nz=self.z; self.fz=0 end
            if not moveTo(self.x+self.fx*dt,self.y+self.fy*dt,nz) then self:stopFlight() end
            return
        end
        if not input.allowMove then self.prevZ=0; return end
        if stats.jump<=0 then self.prevZ=0;self.jumpLatch=nil; return end
        local ok,vx,vy,vz=c("ENTITY::GET_ENTITY_VELOCITY","h,i32->v3",ped,-1)
        local oj,jumping=c("PED::IS_PED_JUMPING","h->b",ped)
        local of,falling=c("PED::IS_PED_FALLING","h->b",ped)
        if oj and jumping==false and of and falling==false then self.jumpLatch=nil end
        if ok and valid(vx) and valid(vy) and valid(vz) and oj and jumping==true and not self.jumpLatch and vz>=0 then
            local a,foot=c("PED::IS_PED_ON_FOOT","h->b",ped)
            local b,swim=c("PED::IS_PED_SWIMMING","h->b",ped)
            local d,rag=c("PED::IS_PED_RAGDOLL","h->b",ped)
            if a and foot==true and b and swim==false and d and rag==false then
                -- Use the native jump transition, independent of remapped flight controls.
                if velocity(math.clamp(vx,-22,22),math.clamp(vy,-22,22),math.max(vz,stats.jump)) then self.jumpLatch=true end
            end
        end
        if ok and valid(vz) then self.prevZ=vz end
    end
    return self
end
function P.drawList(X,txt,rect,palette,trim,packReady,pack,Backpack,wardrobeSupported,weaponsReady,picker,target,x,y,w,rowH,maxRows,compact)
	local rows,first,index=X.workshopWindow(picker,maxRows,target)
	if #rows==0 then
		local msg=picker.kind and (wardrobeSupported and "No owned garments in category" or "Wardrobe scan unavailable") or (weaponsReady and "No owned firearms" or "Scanning owned firearms...")
		txt(x+w/2,y+28,msg,compact and 13 or 16,palette.muted,true,1)
		return 0,1
	end
	for i=first,math.min(#rows,first+maxRows-1) do
		local gun=rows[i];local yy=y+(i-first)*rowH
		local active=target and (target.kit or target.hash)==(gun.kit or gun.hash)
		local focus=picker.selecting and index==i
		local status,rarity,color
		if picker.kind then
			local u=packReady and P.upgrade(pack,gun)
			status=X.garmentWorn(gun) and "WORN" or "OWNED"
			rarity=u and ("LV "..u.level..(u.flight and " +FLIGHT" or "")) or "STOCK"
			color=u and palette.accent or palette.muted
			if gun.kind=="armor" or gun.kind=="helmet" then rarity,color=Backpack.armorRarity(u and u.level or 0);status=status.." LV "..(u and u.level or 0) end
		else status,rarity,color=X.workshopWeaponLine(gun) end
		local art=compact and 40 or 45
		rect(x,yy,w,rowH-4,focus and palette.selected or active and palette.dark or palette.card,4)
		if focus or active then rect(x,yy,3,rowH-4,focus and palette.accent or color,2) end
		X.thumbnail(gun,x+9,yy+4,art,palette.accent)
		txt(x+art+18,yy+6,trim(gun.label,compact and 28 or 29),compact and 13 or 15,palette.text,true)
		txt(x+art+18,yy+29,status..(active and "  /  TARGET" or ""),compact and 10 or 12,palette.muted,true)
		txt(x+w-10,yy+29,rarity,compact and 10 or 11,color,true,2)
	end
	return #rows,index
end
return P

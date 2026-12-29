-- FieldKit Lab game-only combat effects. No raw pointers, replacement projectiles or memory patches.
local C={}
C.damage={1,2,3,5}
C.blast={0,1.25,1.75,2.5}
C.radius={0,3,5,7} -- secondary game-blast offset, not native radius
C.rocketHash=0x1FEF3CBD
function C.weaponStat(pref,item)
    if not pref or not item or item.type~="weapon" then return nil end
    local gun=item.kind=="long" or item.kind=="side"
    if not gun and item.kind~="throw" and item.kind~="melee" then return nil end
    local rocket=gun and pref.rocket or 0
    local exp=gun and pref.explosive
    if exp or pref.damage>0 or rocket>0 or (gun and (pref.lightning or pref.fire)) then return {explosive=exp,level=pref.damage,rocket=rocket,lightning=gun and pref.lightning,fire=gun and pref.fire} end
end
-- Additional ascension effects are innate while wielding the matching ascended weapon.
C.epic={
 Angelic={{"Halo","15% incoming resistance"},{"Sanctuary","5% max health"},{"Radiance","20% reduced shot spread"},{"Pilgrim","15% quieter movement"},{"Zephyr","10% running speed"},{"Divine insight","10% combat XP"},{"Mercy","Heal 2 HP on confirmed ray hit"},{"Beacon","Longer elemental range"},{"Judgment","Extra knockback on lightning"},{"Purity","10% infection resistance"}},
 Demonic={{"Abyssal blade","15% weapon damage"},{"Blood armor","12% incoming resistance"},{"Hellwalker","8% running speed"},{"Blood pact","10% combat XP"},{"Infernal reach","Longer elemental range"},{"Hellfire","Stronger incendiary blast"},{"Cataclysm","Stronger explosive impact"},{"Soul siphon","Heal 3 HP on confirmed ray hit"},{"Dread","Extra impact knockback"},{"Rage","15% stronger melee"}}
}
function C.extra(path)
 if path=="Angelic" then return {resist=.15,maxHealth=.05,accuracy=.20,noise=.15,speed=.10,xp=.10,infection=.10,range=40,heal=2}
 elseif path=="Demonic" then return {damage=.15,resist=.12,speed=.08,xp=.10,range=40,heal=3,melee=.15} end
 return {}
end
function C.multiplier(prefs)
    return (prefs.ascension or 1)*(1+(C.extra(prefs.path).damage or 0))*C.damage[prefs.damage+1]*(1+(prefs.damageRank or 0)*0.05)*(1+math.min(.35,prefs.talentDamage or 0))*(1+math.min(.25,prefs.petDamage or 0)*(prefs.artifactPet or 1))*(1+math.min(1.5,prefs.equipmentDamage or 0))*(1+(prefs.artifactDamage or 0))
end
function C.new(host,notify)
    local s={ped=nil,expId=nil,damageHash=nil,damageLevel=nil,baseTime=nil,baseAlpha=nil,ignore=false,
        wantSlow=false,wantGhost=false,suspended=false,slowActive=false,ghostActive=false,explosiveActive=false,
        elementCooldown=0,elementWindow=0,impact=nil,elementWeapon=nil,elementActive=false,refresh=0,rocket=nil,batch=nil,known=nil,rocketReady=false,recentShot=0,cooldown=0,failed={}}
    local function c(name,sig,...)
        if not host.native.available() then return false end
        local ok,a,b,d=pcall(host.native.call,name,sig,...)
        if not ok and not s.failed[name] then
            s.failed[name]=true
            if host.log then host.log("FieldKit Combat: "..name.." unavailable: "..tostring(a)) end
        end
        return ok,a,b,d
    end
    local function valid(n) return type(n)=="number" and n==n and math.abs(n)<100000 end
    local function handle(h) return type(h)=="string" and host.native.handle_valid(h) end
    local function exists(h)
        if not handle(h) then return false end
        local ok,yes=c("ENTITY::DOES_ENTITY_EXIST","h->b",h)
        return ok and yes==true
    end
    local function coords(h)
        local ok,x,y,z=c("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
        if ok and valid(x) and valid(y) and valid(z) then return {x=x,y=y,z=z} end
    end
    local function forgetRocket()
        s.rocket=nil; s.batch=nil; s.known=nil; s.rocketReady=false; s.recentShot=0
    end
    local function restoreWeapon()
        if s.damageHash and s.ped then
            if host.native.available() and not handle(s.ped) then
                s.damageHash=nil; s.damageLevel=nil
            elseif c("PED::_SET_DAMAGE_MODIFIER_FOR_WEAPON","h,u32,f32->",s.ped,s.damageHash,1.0) then
                s.damageHash=nil; s.damageLevel=nil
            end
        end
    end
    local function restoreExp()
        if s.expId~=nil and c("PLAYER::_SET_EXPLOSIVE_AMMO_CHEAT","u32,b->",s.expId,false) then
            s.expId=nil; s.explosiveActive=false
        end
    end
    local function restoreSlow()
        if s.baseTime~=nil and c("MISC::SET_TIME_SCALE","f32->",s.baseTime) then
            s.baseTime=nil; s.slowActive=false
        end
    end
    local function restoreGhost()
        if s.ped and host.native.available() and not handle(s.ped) then
            s.baseAlpha=nil; s.ignore=false; s.ghostActive=false; return
        end
        if s.ped and s.baseAlpha~=nil and c("ENTITY::SET_ENTITY_ALPHA","h,i32,b->",s.ped,s.baseAlpha,false) then
            s.baseAlpha=nil; s.ghostActive=false
        end
        if s.ped and s.ignore and c("PLAYER::SET_EVERYONE_IGNORE_PLAYER","h,b->",s.ped,false) then s.ignore=false end
    end
    function s:reset(clearIntent)
        restoreExp(); restoreWeapon(); restoreSlow(); restoreGhost(); forgetRocket()
        self.elementWindow=0; self.elementWeapon=nil; self.elementActive=false; self.impact=nil; self.probe=nil; self.lastAmmo=nil; self.explosiveActive=false
        if clearIntent then self.wantSlow=false; self.wantGhost=false end
        if self.expId==nil and self.damageHash==nil and self.baseTime==nil and self.baseAlpha==nil and not self.ignore then self.ped=nil end
        self.refresh=0
    end
    function s:emergency()
        self.suspended=true; self:reset(true); notify("Combat powers stopped")
    end
    function s:toggleGhost()
        self.wantGhost=not self.wantGhost
        if not self.wantGhost then restoreGhost() end
        notify(self.wantGhost and "Invisibility armed" or "Invisibility off")
    end
    -- 1.0.2.1 impact-coordinate native is not a safe Luau Vec3* ABI.
    -- Cast from the current camera per shot; actual hit result, never an arbitrary far point.
    local function impact(ped,prefs,pos,target,fx,fy,fz)
        local pp=coords(ped)
        if not pp or (pp.x-pos.x)^2+(pp.y-pos.y)^2+(pp.z-pos.z)^2<2.25 then return end
        local entity=target and target~=ped and exists(target)
        if prefs.explosive then
            c("FIRE::ADD_EXPLOSION","v3,i32,f32,b,b,f32->",pos.x,pos.y,pos.z,0,1+prefs.rocket*1.5+(prefs.path=="Demonic" and .5 or 0),true,false,0.3)
            if entity then
                local ov,vehicle=c("ENTITY::IS_ENTITY_A_VEHICLE","h->b",target)
                if ov and vehicle==true then c("VEHICLE::SET_VEHICLE_ENGINE_HEALTH","h,f32->",target,-4000.0); c("VEHICLE::EXPLODE_VEHICLE","h,b,b,h->",target,true,false,ped) end
            end
            for i=1,prefs.rocket do
                local a=2*math.pi*i/math.max(1,prefs.rocket)
                c("FIRE::ADD_EXPLOSION","v3,i32,f32,b,b,f32->",pos.x+math.cos(a)*prefs.rocket*2,pos.y+math.sin(a)*prefs.rocket*2,pos.z,0,1.25,true,false,0.1)
            end
        elseif prefs.rocket>0 and s.elementWeapon==C.rocketHash then
            c("FIRE::ADD_EXPLOSION","v3,i32,f32,b,b,f32->",pos.x,pos.y,pos.z,0,1+prefs.rocket,true,false,0.2)
        end
        if prefs.lightning then
            c("MISC::_FORCE_LIGHTNING_STRIKE_AT_COORDS","v3->",pos.x,pos.y,pos.z)
            c("MISC::FORCE_LIGHTNING_FLASH","->")
            c("FIRE::ADD_EXPLOSION","v3,i32,f32,b,b,f32->",pos.x,pos.y,pos.z,0,0.35,true,false,0.05)
            if entity then c("ENTITY::SET_ENTITY_VELOCITY","h,v3->",target,fx*4,fy*4,5) end
        end
        if prefs.fire then
            c("FIRE::START_SCRIPT_FIRE","v3,f32,u64,f32,i32->i32",pos.x,pos.y,pos.z,25.0,"0x0000000000000000",1.0,0)
            c("FIRE::ADD_EXPLOSION","v3,i32,f32,b,b,f32->",pos.x,pos.y,pos.z,2,prefs.path=="Demonic" and 1.4 or 1.0,true,false,0)
            if entity then c("FIRE::START_ENTITY_FIRE","h,f32,i32,i32->",target,0.0,0,0) end
        end
        if prefs.force and entity then c("ENTITY::SET_ENTITY_VELOCITY","h,v3->",target,fx*36,fy*36,math.max(9,fz*36)) end
        if entity and prefs.path then
            local a,human=c("PED::IS_PED_HUMAN","h->b",target)
            if a and human==true then
                local ok,hp=c("ENTITY::GET_ENTITY_HEALTH","h->i32",ped)
                local b,m=c("ENTITY::GET_ENTITY_MAX_HEALTH","h,b->i32",ped,false)
        if not b or type(m)~="number" or m<=0 then b,m=c("PED::GET_PED_MAX_HEALTH","h->i32",ped) end
                if ok and b and valid(hp) and valid(m) and hp>0 and hp<m then
                    c("ENTITY::SET_ENTITY_HEALTH","h,i32,u64,u64,b,b->",ped,math.min(m,hp+(C.extra(prefs.path).heal or 0)),"0x0000000000000000","0x0000000000000000",false,false)
                end
                if prefs.path=="Demonic" or prefs.lightning then c("ENTITY::SET_ENTITY_VELOCITY","h,v3->",target,fx*9,fy*9,6) end
            end
        end
    end
    local function elemental(ped,prefs,held,dt,gun)
        s.elementActive=not s.suspended and gun and (prefs.explosive or prefs.lightning or prefs.fire or prefs.force or prefs.rocket>0) or false
        s.explosiveActive=s.elementActive and prefs.explosive or false
        if not s.elementActive then s.probe=nil; s.elementWeapon=nil; s.lastAmmo=nil; return end
        s.elementCooldown=math.max(0,s.elementCooldown-dt)
        if s.elementWeapon~=held then s.probe=nil; s.lastAmmo=nil; s.elementWeapon=held end
        if s.probe then
            local q=s.probe; q.age+=dt
            local hit,point,normal,ent=buffer.create(4),buffer.create(16),buffer.create(16),buffer.create(16)
            local ok,result=c("SHAPETEST::GET_SHAPE_TEST_RESULT","i32,buf,buf,buf,buf,b->u32",q.id,hit,point,normal,ent,false)
            if ok and result==2 then
                s.probe=nil
                if buffer.readi32(hit,0)~=0 then
                    local x,y,z=buffer.readf32(point,0),buffer.readf32(point,4),buffer.readf32(point,8)
                    if valid(x) and valid(y) and valid(z) then impact(ped,prefs,{x=x,y=y,z=z},buffer.readstring(ent,0,16),q.fx,q.fy,q.fz) end
                end
            elseif not ok or result~=1 or q.age>0.6 then s.probe=nil end
        end
        local os,shot=c("PED::IS_PED_SHOOTING","h->b",ped)
        local ot,ammoType=c("WEAPON::GET_PED_AMMO_TYPE_FROM_WEAPON","h,u32->u32",ped,held)
        if ot and type(ammoType)=="number" and ammoType~=0 then
            local oa,n=c("WEAPON::GET_PED_AMMO_BY_TYPE","h,u32->i32",ped,ammoType)
            if oa and type(n)=="number" then shot=shot==true or (s.lastAmmo~=nil and n<s.lastAmmo); s.lastAmmo=n end
        end
        if shot~=true or s.probe or s.elementCooldown>0 then return end
        s.elementCooldown=0.22
        local oc,x,y,z=c("CAMERA::GET_GAMEPLAY_CAM_COORD","->v3")
        local orot,pitch,_,yaw=c("CAMERA::GET_GAMEPLAY_CAM_ROT","i32->v3",2)
        if not oc or not orot or not valid(x) or not valid(y) or not valid(z) or not valid(pitch) or not valid(yaw) then return end
        local fx,fy,fz=-math.sin(yaw)*math.cos(pitch),math.cos(yaw)*math.cos(pitch),math.sin(pitch)
        -- A precisely targeted entity is preferred if available.
        local oi,id=c("PLAYER::PLAYER_ID","->u64"); id=tonumber(id)
        if oi and id and id>=0 and id<=255 then
            local out=buffer.create(16)
            local ok,has=c("PLAYER::GET_ENTITY_PLAYER_IS_FREE_AIMING_AT","i32,buf->b",id,out)
            if ok and has==true then
                local h=buffer.readstring(out,0,16)
                if h~=ped and exists(h) then local pos=coords(h); if pos then impact(ped,prefs,pos,h,fx,fy,fz); return end end
            end
        end
        local range=math.min(450,180+(prefs.rangeRank or 0)*8+(C.extra(prefs.path).range or 0))
        local ok,id2=c("SHAPETEST::START_SHAPE_TEST_CAPSULE","v3,v3,f32,i32,h,i32->i32",x,y,z,x+fx*range,y+fy*range,z+fz*range,0.08,511,ped,7)
        if ok and type(id2)=="number" and id2>0 then s.probe={id=id2,age=0,fx=fx,fy=fy,fz=fz} end
    end
    function s:update(ped,prefs,held,dt,gameplay,gun)
        if self.ped and self.ped~=ped then self:reset(true); if self.ped then return end end
        if not gameplay or not ped or not prefs then self:reset(false); return end
        self.ped=ped
        self.refresh+=dt
        local reapply=self.refresh>=0.5
        if reapply then self.refresh=0 end
        restoreExp()
        local damage=self.suspended and 0 or (C.multiplier(prefs)-1)
        if self.damageHash and (held~=self.damageHash or damage~=self.damageLevel) then restoreWeapon() end
        if damage>0 and held and held~=0 and not self.damageHash then
            if c("PED::_SET_DAMAGE_MODIFIER_FOR_WEAPON","h,u32,f32->",ped,held,1+damage) then
                self.damageHash=held; self.damageLevel=damage
            end
        end
        restoreSlow(); self.wantSlow=false
        if self.wantGhost then
            if self.baseAlpha==nil then
                local ok,a=c("ENTITY::GET_ENTITY_ALPHA","h->i32",ped)
                if ok and valid(a) and a>=0 and a<=255 then
                    self.baseAlpha=math.floor(a)
                    if c("ENTITY::SET_ENTITY_ALPHA","h,i32,b->",ped,0,false) then self.ghostActive=true
                    else restoreGhost(); self.wantGhost=false; notify("Visibility native unavailable") end
                else self.wantGhost=false; notify("Visibility read unavailable") end
            elseif reapply then c("ENTITY::SET_ENTITY_ALPHA","h,i32,b->",ped,0,false) end
            if self.wantGhost and self.ghostActive and (not self.ignore or reapply) then
                if c("PLAYER::SET_EVERYONE_IGNORE_PLAYER","h,b->",ped,true) then self.ignore=true end
            end
        else restoreGhost() end
        elemental(ped,prefs,held,dt,gun)
    end
    return s
end
-- Use only verified health, fire and recent damage calls. Render flames separately.
function C.aura(s,call,ped,path,dt,seen,infected,hostile)
    if s.path~=path or s.ped~=ped then
        s.path=path;s.ped=ped;s.hp=nil;s.burning=false;s.age=0;s.pulse=0;s.clock=0;s.screen=nil
    end
    if not path then return end
    s.clock=s.clock+dt;s.pulse=s.pulse+dt;s.age=s.age+dt
    local angel=path=="Angelic"
    if s.age<(angel and .5 or .08) then return end
    s.age=0
    local function hpOf(h)
        local ok,hp=call("ENTITY::GET_ENTITY_HEALTH","h->i32",h)
        if ok and type(hp)=="number" and hp>0 then return hp end
    end
    local function set(h,hp)
        call("ENTITY::SET_ENTITY_HEALTH","h,i32,u64,u64,b,b->",h,hp,"0x0000000000000000","0x0000000000000000",false,false)
    end
    local hp=hpOf(ped)
    if not hp then s.hp=nil;return end
    if angel then
        local ok,m=call("ENTITY::GET_ENTITY_MAX_HEALTH","h,b->i32",ped,false)
        if not ok or type(m)~="number" or m<=0 then ok,m=call("PED::GET_PED_MAX_HEALTH","h->i32",ped) end
        if ok and type(m)=="number" and m>hp then set(ped,math.min(m,hp+3)) end
        return
    end
    local _,fire=call("FIRE::IS_ENTITY_ON_FIRE","h->b",ped)
    if fire==true then call("FIRE::STOP_ENTITY_FIRE","h,b,b->",ped,false,false) end
    if s.hp and hp<s.hp then
        local ok,h=call("ENTITY::GET_LAST_ENTITY_TO_DAMAGE_ENTITY","h->h",ped)
        if ok and h and h~=ped and hostile(h) then
            local other=hpOf(h)
            if other then set(h,math.max(0,other-math.ceil((s.hp-hp)*.5))) end
        end
        if fire==true then
            local yes,m=call("ENTITY::GET_ENTITY_MAX_HEALTH","h,b->i32",ped,false)
        if not yes or type(m)~="number" or m<=0 then yes,m=call("PED::GET_PED_MAX_HEALTH","h->i32",ped) end
            if yes and type(m)=="number" and m>hp then hp=math.min(m,s.hp);set(ped,hp) end
        end
    end
    s.hp=hp
    local ok,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",ped,true)
    s.screen=nil
    if not ok or type(x)~="number" or type(y)~="number" or type(z)~="number" then return end
    s.bx=s.bx or buffer.create(4);s.by=s.by or buffer.create(4)
    local yes,visible=call("GRAPHICS::GET_SCREEN_COORD_FROM_WORLD_COORD","v3,buf,buf->b",x,y,z+.15,s.bx,s.by)
    if yes and visible==true then s.screen={buffer.readf32(s.bx,0),buffer.readf32(s.by,0)} end
    if s.pulse<1 then return end
    s.pulse=0
    local budget=48
    local function ignite(h)
        if h==ped or budget<=0 then return end
        budget=budget-1
        local good,a,b,c=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true)
        if good and type(a)=="number" and type(b)=="number" and type(c)=="number" and (x-a)^2+(y-b)^2+(z-c)^2<=16 and hostile(h) and hpOf(h) then
            call("FIRE::START_ENTITY_FIRE","h,f32,i32,i32->",h,0.0,0,0)
        end
    end
    for h,r in pairs(infected) do if r.role=="zombie" then ignite(h) end end
    for h,r in pairs(seen) do if not r.dead and not infected[h] then ignite(h) end end
end
function C.flames(s,rect,w,h)
    if not s.screen or s.path~="Demonic" then return end
    local x,y=s.screen[1]*w,s.screen[2]*h
    for i=0,15 do
        local t=(s.clock*1.4+i*.381)%1
        local px=x+math.cos(i*2.4+t)*36
        local py=y+55-t*121
        rect(px,py,7,21,{1,.13,.04,.62*(1-t)},4)
        rect(px+2,py+8,3,12,{1,.74,.23,.87*(1-t)},2)
    end
end
return C

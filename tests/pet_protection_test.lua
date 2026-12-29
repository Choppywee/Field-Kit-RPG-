package.preload.fieldkit_toggle_ui=function()return dofile("scripts/lib/fieldkit_toggle_ui.luau")end
package.path="scripts/lib/?.luau;"..package.path
package.preload["fieldkit_fracture_config"]=function() return dofile("scripts/lib/fieldkit_fracture_config.luau") end
-- Native-free tests exercise the actual pet manager's protection + ownership.
local P=dofile("scripts/lib/fieldkit_pets.luau")
local Settings=dofile("scripts/lib/fieldkit_settings.luau")
table.find=table.find or function(t,v) for i,x in ipairs(t) do if x==v then return i end end end
math.clamp=math.clamp or function(x,a,b)return math.min(b,math.max(a,x))end
math.round=math.round or function(x)return math.floor(x+.5)end
local cfg=Settings.defaults({bindKeys={trade="P"},bindPads={trade="RB+DPAD_DOWN"},petInvincible=false})
assert(cfg.bindKeys.partyMenu=="NONE" and cfg.bindPads.partyMenu=="NONE" and not cfg.petInvincible)
assert(cfg.bindKeys.trade=="P" and cfg.bindPads.trade=="RB+DPAD_DOWN")
assert(not Settings.setBind(cfg,"partyMenu","controller","A"))
assert(not Settings.setBind(cfg,"partyMenu","controller","RB"))
assert(Settings.setBind(cfg,"partyMenu","controller","LB+X"))
local a,b,c,d=string.rep("a",16),string.rep("b",16),string.rep("c",16),string.rep("d",16)
local entities={
    [a]={damage=true,mission=true},
    [b]={damage=false,mission=true},
    [c]={damage=true,mission=false},
    [d]={damage=true,mission=true,human=true},
}
local log,mutations={},{}
local refuseRead,refuseWrite=false,false
local host={native={handle_valid=function(h)return entities[h]~=nil end}}
buffer={create=function()return {}end,writestring=function(t,_,h)t.h=h end}
local Store={new=function()return {members={}} end,hash=function(h)return h end}
local function native(n,s,h,v)
    local e=entities[h]
    if n=="ENTITY::SET_PED_AS_NO_LONGER_NEEDED" then e=entities[h.h];if e then e.mission=false end;return true end
    if not e then return false end
    if n=="ENTITY::DOES_ENTITY_EXIST" or n=="ENTITY::IS_ENTITY_A_PED" then return true,true end
    if n=="ENTITY::GET_ENTITY_MODEL" then return true,"0x1234567890123456" end
    if n=="PED::IS_PED_HUMAN" then return true,e.human==true end
    if n=="PED::IS_PED_A_PLAYER" or n=="ENTITY::IS_ENTITY_DEAD" then return true,false end
    if n=="ENTITY::GET_IS_ANIMAL" then return true,not e.human end
    if n=="ENTITY::IS_ENTITY_A_MISSION_ENTITY" then return true,e.mission end
    if n=="ENTITY::GET_ENTITY_CAN_BE_DAMAGED" then if refuseRead then return false end;return true,e.damage end
    if n=="ENTITY::SET_ENTITY_CAN_BE_DAMAGED" then
        assert(h==a or h==b,"never modify ambient or human actors")
        mutations[#mutations+1]={h,v}
        if not refuseWrite then e.damage=v end
        return true
    end
    error(n)
end
local p=P.new(host,native,function()end,function(s)log[#log+1]=s end,Store,{rows={}},{},{})
for i,h in ipairs({a,b,c,d}) do p.actors[i]={h=h,model="0x1234567890123456"};p.order[i]=i;p.byHandle[h]=i end
refuseRead=true;p:setInvincible(true);assert(#mutations==0 and p:protectionCount()==0)
refuseRead=false;p:setInvincible(true);assert(entities[a].damage==false and entities[b].damage==false and p:protectionCount()==2)
assert(entities[c].damage and entities[d].damage and #mutations==1)
refuseWrite=true;p:setInvincible(false);assert(entities[a].damage==false and p.actors[1].damageOriginal==true and p:protectionCount()==0)
refuseWrite=false;p:setInvincible(false);assert(entities[a].damage==true and entities[b].damage==false and p.actors[1].damageOriginal==nil)
p:setInvincible(true);assert(entities[a].damage==false)
-- Release all on suspend; only restore the actor whose flag we changed.
p:suspend();assert(entities[a].damage and not entities[b].damage and entities[c].damage and entities[d].damage and #p.order==0)
print("PASS pet ownership guards, native refusal, original immunity, restore retry, suspend and bind migration")

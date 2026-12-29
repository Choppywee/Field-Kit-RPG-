package.path="scripts/lib/?.luau;"..package.path
-- Lua 5.3: use a mechanically converted party module as arg[1].
local S=dofile("scripts/lib/fieldkit_party_store.luau")
local P=dofile(arg[1] or "scripts/lib/fieldkit_party.luau")
local function handle(n)return string.rep(string.char(n),16) end
local player,civ,infected=handle(1),handle(2),handle(3)
local ped={
 [player]={x=0,model="0x0000000000000001",hp=200,max=200,acc=10},
 [civ]={x=5,model="0x0000000000000002",hp=100,max=100,acc=20},
 [infected]={x=6,model="0x0000000000000003",hp=100,max=100,acc=0}}
local data,commands={},{}
buffer={create=function()return {}end,writestring=function(b,o,h)b.h=h end}
local host={native={handle_valid=function(h)return ped[h]~=nil end},events={emit=function()end},
gameui={save_get=function(k)return 1,data[k],"ok" end,save_set=function(k,g,b)data[k]=b;return true end}}
local function call(n,s,h,a,b)
 commands[n]=(commands[n] or 0)+1
 local p=ped[h]
 if n=="ENTITY::GET_ENTITY_COORDS" then return true,p.x,0,0
 elseif n=="ENTITY::GET_ENTITY_MODEL" then return true,p.model
 elseif n=="ENTITY::GET_ENTITY_CAN_BE_DAMAGED" then return true,p.damage~=false
 elseif n=="ENTITY::SET_ENTITY_CAN_BE_DAMAGED" then p.damage=a;return true
 elseif n=="ENTITY::GET_ENTITY_HEALTH" then return true,p.hp
 elseif n=="ENTITY::GET_ENTITY_MAX_HEALTH" then return true,p.max
 elseif n=="ENTITY::SET_ENTITY_MAX_HEALTH" then p.max=a;return true
 elseif n=="ENTITY::SET_ENTITY_HEALTH" then p.hp=a;return true
 elseif n=="PED::GET_PED_ACCURACY" then return true,p.acc
 elseif n=="PED::SET_PED_ACCURACY" then p.acc=a;return true
 elseif n=="ENTITY::IS_ENTITY_A_MISSION_ENTITY" then return true,p.claim==true
 elseif n=="ENTITY::SET_ENTITY_AS_MISSION_ENTITY" then if not p.refuse then p.claim=true end;return true
 elseif n=="ENTITY::SET_PED_AS_NO_LONGER_NEEDED" then ped[h.h].claim=false;return true
 elseif n=="ENTITY::IS_ENTITY_DEAD" then return true,p.hp<=0
 elseif n=="ENTITY::IS_ENTITY_A_PED" or n=="PED::IS_PED_HUMAN" then return true,true
 elseif n=="PED::IS_PED_A_PLAYER" then return true,h==player
 elseif n=="PED::IS_PED_IN_GROUP" or n=="PED::IS_PED_IN_ANY_VEHICLE" or n=="PED::_IS_PED_A_COP" or n=="INTERIOR::IS_VALID_INTERIOR" or n=="WEAPON::IS_PED_ARMED" then return true,false
 elseif n=="INTERIOR::GET_INTERIOR_FROM_ENTITY" then return true,0
 elseif n=="TASK::TASK_FOLLOW_TO_OFFSET_OF_ENTITY" or n=="TASK::TASK_COMBAT_PED" or n=="TASK::CLEAR_PED_TASKS" or n=="PED::SET_PED_MOVE_RATE_OVERRIDE" or n=="PED::_CLEAR_PED_MOVE_RATE_OVERRIDE" then return true
 end
 return false
end
local balance=1000000
local fight=false
local r=P.new(host,call,function()end,function()end,S,{
eligible=function(h)return h~=infected end,deployEligible=function(h)return h~=infected end,detach=function(h)return h~=infected end,
debit=function(n)if balance<n then return nil end;balance=balance-n;return n end,refund=function(n)balance=balance+n;return true end,
paymentLabel=function()return "WALLET" end,threat=function()if fight then return infected end end})
local function tick(dt,game,menu)
 r:tick(dt,player,123,"story",1,true,true,game,true,menu)
end
tick(.1,false,true);r:receive(player,{civ,infected})
local c=r:collect();assert(#c==1 and c[1].h==civ)
r:hire(infected);assert(balance==1000000 and r.store.hired==0)
ped[civ].refuse=true;r:hire(civ);assert(r.pending and balance==1000000)
tick(3.1,false,false);assert(not r.pending and balance==1000000)
ped[civ].refuse=false;r:receive(player,{civ,infected});r:hire(civ)
assert(r.store.count==1 and r:isMember(civ) and ped[civ].claim and balance==990000)
tick(1,true,false);assert(commands["TASK::TASK_FOLLOW_TO_OFFSET_OF_ENTITY"]>0)
r:setInvincible(true);assert(ped[civ].damage==false and ped[infected].damage==nil)
r:setInvincible(false);assert(ped[civ].damage==true)
r:setInvincible(true);assert(ped[civ].damage==false)
for i=1,5 do r:upgrade(1) end
assert(r.store.members[1].level==6 and balance==982500)
fight=true;tick(2,true,false);assert(ped[civ].max==105 and ped[civ].acc==21 and commands["TASK::TASK_COMBAT_PED"]>0)
r:dismiss(1);assert(not r:isMember(civ) and not ped[civ].claim and ped[civ].max==100 and ped[civ].acc==20 and r.store:price()==20000 and ped[civ].damage==true)
r:receive(player,{civ,infected});r:hire(civ);assert(r.store.count==1)
r:setInvincible(false);ped[civ].hp=0;tick(.5,true,false)
assert(r.store.members[2].state=="F" and not r:isMember(civ))
print("PASS 1.8 companion damage ownership: toggle, readback, unrelated actors and restoration on dismissal")
print("Party runtime: healthy-only hire, ownership confirmation, pricing, follow/combat, upgrade, dismiss and fallen assertions passed")

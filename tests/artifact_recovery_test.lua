-- Exercise the actual module with the documented VISE Unix-time interface.
-- No standard Lua OS library is present, as in VISE's sandbox.
os=nil
local A=dofile("scripts/lib/fieldkit_artifacts.luau")
local base=1800000000
local start="FKART1\nO 1 1\nO 15 1\nE 1 1\nE 2 15\n"
local function fixture(blob)
 local f={now=base,hp=30,max=200,saved=blob or start,writes=0,attempts=0,notices={}}
 f.host={time={now=function()return f.now end},storage={
  get=function()return f.saved end,
  set=function(_,s)
   f.writes=f.writes+1
   if f.refuse or f.failWrite==f.writes then return false end
   f.saved=s;return true
  end}}
 local function call(name,sig,h,v)
  if name=="ENTITY::GET_ENTITY_COORDS" then return true,10,10,10 end
  if name=="ENTITY::GET_ENTITY_HEALTH" then if f.badRead and f.attempts>0 then return false end;return true,f.hp end
  if name=="PED::GET_PED_MAX_HEALTH" then return true,f.max end
  if name=="ENTITY::SET_ENTITY_HEALTH" then
   f.attempts=f.attempts+1
   if f.nativeRefuse then return false end
   if not f.silentRefuse then f.hp=f.partial or v end
   return true
  end
  return false
 end
 function f:reload(char)
  self.r=A.new(self.host,function(msg)self.notices[#self.notices+1]=msg end,call);self.r:bind(char or 1,true)
 end
 function f:tick(dt,allowed)
  self.r:tick(dt or .34,"p",allowed~=false,{},false)
 end
 f:reload(1);return f
end
local f=fixture()
assert(f.r:recoveryStatus(A.catalog[1])=="RECOVERY READY")
f.hp=31;f:tick();assert(f.hp==31 and f.writes==0,"Heart threshold")
f.hp=30;f:tick();assert(f.hp==200 and f.r.state.cool[1]==base+300 and f.attempts==1)
assert(f.saved:find("T 1 1800000300",1,true) and f.notices[#f.notices]=="Heart of Lazarus emergency recovery activated")
assert(f.r:recoveryStatus(A.catalog[1])=="RECOVERY COOLDOWN  5:00")
f:reload(1);f.hp=20;f.now=base+299;f:tick();assert(f.hp==20 and f.attempts==1,"restart respects existing deadline")
assert(f.r:equip(15));f.r:bind(1,true);f:tick();assert(f.hp==20,"switching recovery artifacts cannot bypass shared character cooldown")
f.now=base+300;f.hp=51;f:tick();assert(f.hp==51,"Phoenix threshold")
f.hp=50;f:tick();assert(f.hp==200 and f.r.state.cool[1]==base+420)
f.r:bind(2,true);f.hp=50;f:tick();assert(f.hp==200 and f.r.state.cool[2]==base+420,"separate character cooldown")
f:reload(2);f.hp=50;f.now=base+419;f:tick();assert(f.hp==50)
f.now=base+420;f:tick();assert(f.hp==200,"exact expiry")
-- A previously saved absolute T timestamp remains valid without migration.
local old=fixture(start.."T 1 "..(base+45).."\n")
old:tick();assert(old.hp==30 and old.r.state.cool[1]==base+45)
old.now=base+45;old:tick();assert(old.hp==200)
-- Safe refusal if no supported time source or invalid clock data.
for _,bad in ipairs({false,"bad",0,-1,math.huge,0/0,4102444501}) do
 local clock=fixture();clock.now=bad;clock:tick()
 assert(clock.hp==30 and clock.writes==0 and clock.r:recoveryStatus(A.catalog[1])=="RECOVERY CLOCK UNAVAILABLE")
end
local missing=fixture();missing.host.time=nil;missing:tick();assert(missing.writes==0 and missing.hp==30)
local throws=fixture();throws.host.time.now=function()error("clock unavailable")end;throws:tick();assert(throws.writes==0 and throws.hp==30)
-- Temporary clock/storage failure must not consume cooldown; retry is bounded.
local retry=fixture();retry.refuse=true;retry:tick();assert(retry.writes==1 and retry.attempts==0 and retry.r.state.cool[1]==nil)
retry.refuse=false;retry:tick();assert(retry.hp==30 and retry.writes==1);retry:tick(2.1);assert(retry.hp==200 and retry.r.state.cool[1]==base+300)
-- Explicit and silent native failure with verified unchanged health roll back.
for _,kind in ipairs({"nativeRefuse","silentRefuse"}) do
 local bad=fixture();bad[kind]=true;bad:tick();assert(bad.attempts==1 and bad.writes==2 and bad.hp==30 and bad.r.state.cool[1]==nil)
 assert(bad.saved==start and bad.notices[#bad.notices]:find("cooldown restored",1,true))
 bad[kind]=false;bad:tick(2.1);assert(bad.hp==200 and bad.r.state.cool[1]==base+300)
end
-- Uncertain/partial outcomes and rollback refusal are conservative.
local uncertain=fixture();uncertain.badRead=true;uncertain:tick();assert(uncertain.hp==200 and uncertain.r.state.cool[1]==base+300 and uncertain.notices[#uncertain.notices]:find("unconfirmed",1,true))
local partial=fixture();partial.partial=60;partial:tick();assert(partial.hp==60 and partial.r.state.cool[1]==base+300)
local rollback=fixture();rollback.failWrite=2;rollback.silentRefuse=true;rollback:tick();assert(rollback.hp==30 and rollback.r.state.cool[1]==base+300)
rollback:reload(1);rollback.silentRefuse=false;rollback:tick();assert(rollback.hp==30 and rollback.attempts==1)
-- Never attempt to resurrect or activate outside permitted gameplay.
local safe=fixture();safe.hp=0;safe:tick();assert(safe.attempts==0);safe.hp=30;safe:tick(.34,false);assert(safe.attempts==0)
safe.r:bind(1,false);safe:tick();assert(safe.attempts==0)
print("PASS emergency artifact healing without os: VISE Unix clock, exact thresholds, both cooldowns, character isolation, legacy deadline, restart, unequip bypass prevention, clock/save/native refusals, verified success, conservative rollback, disabled/dead guard")

package.preload.fieldkit_toggle_ui=function()return dofile("scripts/lib/fieldkit_toggle_ui.luau")end
package.preload["fieldkit_bodycam"]=function() return dofile("scripts/lib/fieldkit_bodycam.luau") end
package.preload["fieldkit_fracture_config"]=function() return dofile("scripts/lib/fieldkit_fracture_config.luau") end
package.preload["fieldkit_camera"]=function() return dofile("scripts/lib/fieldkit_camera.luau") end
math.round=math.round or function(n)return math.floor(n+.5)end
math.clamp=math.clamp or function(n,a,b)return math.max(a,math.min(n,b))end
table.find=table.find or function(t,v)for i,k in ipairs(t) do if v==k then return i end end end
local S=dofile("scripts/lib/fieldkit_settings.luau")
local M=dofile("scripts/lib/fieldkit_music.luau")
local c=S.defaults()
local event,status
local host={native={handle_valid=function(h)return h=="p" or h=="car" or h=="near" end},events={on=function(_,f)status=f end,emit=function(name,p)
 if name=="fieldkit.music" then event=p.data end end}}
local car,station,near,x=nil,0,0,0
local radioOn
local function call(n,s,h)
 if n=="PED::GET_VEHICLE_PED_IS_USING" then return true,car end
 if n=="AUDIO::_GET_LOCAL_PLAYER_RADIO_IS_ON" then return true,radioOn end
 if n=="AUDIO::_GET_ENTITY_RADIO_STATION" then return true,h=="car" and station or near end
 if n=="ENTITY::GET_ENTITY_COORDS" then return true,h=="near" and 3 or x,1,2 end
 error(n)
end
local m=M.new(host,call)
local function run(n)for i=1,n do m:receive("p",{"near"});m:update(c,.25,"p",true) end end
m:update(c,.25,"p",false);assert(not event)
run(1);assert(event=="1,1,1,40,20,15")
car="car";run(2);assert(event:sub(1,1)=="1")
station=2;run(1);assert(event:sub(1,1)=="2")
near=3;station=0;run(10);assert(m.blocked)
x=16;run(3);assert(m.blocked)
x=3;run(1);x=17;run(4);assert(m.blocked)
run(1);assert(not m.blocked and event:sub(1,1)=="1")
station=17;m:calibrate(c,"p");run(1);assert(not m.blocked)
m:zone(c,"p");run(2);assert(m.blocked)
station=99;x=45;run(6);assert(m.blocked)
car=nil;run(6);assert(not m.blocked)
c.musicVolume=60;c.musicSlot=20;c.musicLoop=false
c=S.defaults(c);assert(c.musicVolume==60 and #c.musicZones==1 and c.musicOffHash==17)
run(2);assert(event=="1,20,0,60,20,15")
status({state=-20});run(1);assert(m.status:match("unavailable"))
-- Confirm real local radio state wins over remembered station on VISE 1.2.
host.native.resolve=function()return true end
car="car";station=99;radioOn=false;run(8);assert(not m.blocked,"tuned but off")
station=0;radioOn=true;run(1);assert(m.blocked,"local actual radio on")
radioOn=nil;station=0x077E9145;run(8);assert(not m.blocked,"verified OFF hash / fallback")
c.enabled=false;run(1);assert(event:sub(1,1)=="0")
print("PASS music start, radio off/on, simultaneous sources, hysteresis, zone persistence, file error, stop")

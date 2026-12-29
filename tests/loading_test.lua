local L=dofile("scripts/lib/fieldkit_loading.luau")
local t,active,initial,available,drawOK=0,false,false,true,true
local draws,rects,texts={},{},{}
local w,h=1920,1080
local calls=0
local ui={available=function()return true end,viewport_size=function()return w,h end,
draw_image=function(...) draws[#draws+1]={...};return drawOK end,
draw_rect=function(...)rects[#rects+1]={...}end,
draw_text_px=function(...)texts[#texts+1]={...}end}
local function native(name,sig)
    assert(sig=="->b")
    calls=calls+1
    if not available then return false,nil end
    if name=="DLC::GET_IS_LOADING_SCREEN_ACTIVE" then return true,active end
    assert(name=="DLC::GET_IS_INITIAL_LOADING_SCREEN_ACTIVE")
    return true,initial
end
local m=L.new(native,ui,function()end,function()return t end)
m:tick(true); assert(not m:render(true) and #draws==0)
active=true;t=.2;m:tick(true);assert(m:render(true))
local first=draws[#draws][1];assert(first:match("loading/%d%d.jpg"))
for i=1,100 do m:tick(true) end;assert(calls==4,"poll rate bounded")
t=8.3;m:tick(true);assert(m:render(true));assert(draws[#draws][1]~=first)
w,h=3440,1440;assert(m:render(true));local d=draws[#draws]
assert(d[2]==440 and d[3]==0 and d[4]==2560 and d[5]==1440)
drawOK=false;local n=#rects;assert(not m:render(true) and #rects==n,"missing image preserves stock")
drawOK=true;t=10;assert(not m:render(true),"stale native state must expire")
active=false;initial=true;m:tick(true);assert(m:render(true),"initial screen supported")
m:tick(false);assert(not m:render(true))
t=10.2;m:tick(true);assert(not m:render(false))
available=false;t=10.4;m:tick(true);assert(not m:render(true))
assert(not L.new(native,ui,nil,nil):render(true))
print("PASS loading screen: positive flags, bounded polling, rotation, aspect, fallback, stale state, toggle")

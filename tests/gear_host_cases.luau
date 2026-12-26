(function()
charId=0x072B3FF4;worn={};wardrobe={}
local old=native.call
local zones,night,changes={},false,0
local function total()local n=0;for _,v in pairs(zones) do n=n+v end;return n end
native.call=function(name,sig,...)
    if name=="GRAPHICS::SET_NIGHTVISION" then night=(...);changes=changes+1;return end
    if name=="GRAPHICS::GET_USINGNIGHTVISION" then return night end
    if name=="PED::_GET_PED_TOTAL_ARMOUR" then return total() end
    if name=="PED::_FORCE_SET_PED_ARMOUR_ON_BODY_PART" then
        local ped,v,i,damage=...
        expect(i>=0 and i<=5 and not damage,"zone arguments")
        zones[i]=v;return
    end
    return old(name,sig,...)
end
local function wait(n)for i=1,n do step() end end
wait(25);rowByName["Enable FieldKit inventory"](true);wait(45)
wallet=60000
step("B");step("RMB");expect(has("Rename"),"weapon context")
step("ENTER");step(65);step(66);step(67);step("ENTER");expect(has("ABC"),"rename live")
step("Q");expect(has("Loadout") and has("NVG / SHOP"),"Loadout page")
step("Q");expect(has("NEARBY"),"Nearby")
step("TAB")
local function order(q)
    step("/");for i=1,#q do step(q:byte(i)) end;step("ENTER")
    expect(has("Permanent FieldKit gear"),"shop row "..q.." "..table.concat(drawn," / "):sub(1,380))
    step("ENTER");step("ENTER");wait(6)
    step("E");step("Q")
end
order("NVG");expect(wallet==47500,"NVG order once")
allowLoad=false;order("HELMET");expect(wallet==47500,"rejected stream not charged")
allowLoad=true;order("HELMET");expect(wallet==44000,"helmet purchase")
order("ARMOR");expect(wallet==35500,"vest purchase")
local save=stored.gear108_072B3FF4
expect(save.owned.nvg and next(save.names) and applyCount==0,"entitlements without outfit changes")
print("PASS Midnight navigation, rename, NVG and native gear shop, refused streaming")
step("ESCAPE");step();step("B");step("Q");step("RIGHT");step("RIGHT");step("ENTER");wait(3)
expect(night and has("NVG ON"),"native night vision on")
step("ENTER");expect(not night and changes==2,"night vision restored")
step("RIGHT");step("ENTER");expect(has("ARMOR"),"browse armor")
step("ENTER");wait(12)
expect(total()>99 and applyCount==1,"native armor equipped and protected")
zones={};wait(4);expect(total()>99,"restore depleted armor")
step("ENTER");wait(12);zones={};wait(5);expect(total()==0,"no armor restoration after removal")
print("PASS Loadout switch, native green vision on/off, six-zone armor restoration and removal")
local fakeStore={}
local fail=false
local g=mod("fieldkit_gear").new({storage={get=function(k)return fakeStore[k]end,set=function(k,v)if fail then return false end;fakeStore[k]=v;return true end}},function()return false end,function()end,cat,M)
g:bind(1);local row=g:goods({},M.new(),function()return nil end)[1]
local cash=20000
local x={debit=function(n)cash=cash-n;return n end,refund=function(n)cash=cash+n;return true end}
fail=true;expect(not g:buy(row,x) and cash==20000,"refund")
fail=false;expect(g:buy(row,x) and not g:buy(row,x) and cash==7500,"once")
g:bind(2);expect(not g.owned.nvg,"separate character")
g:bind(1);g:toggle();g:tick(.2,P,{clothing=true},M.new(),true);expect(g.tint,"green filter fallback")
g:off();expect(not g.tint,"filter cleanup")
print("PASS character persistence, storage rollback, duplicate prevention and green filter fallback")
end)()

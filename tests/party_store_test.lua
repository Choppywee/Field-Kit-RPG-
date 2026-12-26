-- Run from package root with texlua tests/party_store_test.lua
local S=dofile("scripts/lib/fieldkit_party_store.luau")
local data={}
local gen=1
local failKey
local host={gameui={save_get=function(k)return gen,data[k],"ok" end,
save_set=function(k,g,b)if g~=gen or k==failKey then return false end;assert(#b<=4096);data[k]=b;return true end}}
local r=S.new(host)
r:bind(123,"story",gen,true)
assert(r.ready and r:price()==10000)
for i=1,140 do
    assert(r:price()==i*10000)
    local m=assert(r:add("0xABCD",i%2==0))
    assert(m.id==i)
end
assert(r.pageCount==3 and r.count==140 and #r:roster()==140)
for i=2,100 do assert(r:change(1,"upgrade").level==i) end
assert(not r:change(1,"upgrade"))
local h,a,v=S.bonuses(100)
assert(math.abs(h-.99)<.001 and a==19 and math.abs(v-.297)<.001)
assert(r:change(2,"fallen").state=="F")
assert(r:change(3,"dismiss").state=="D" and r.count==139)
assert(r:price()==1410000)
local saved=S.new(host)
for i=1,3 do saved:bind(123,"story",gen,true) end
assert(saved.ready and saved.hired==140 and saved.members[1].level==100 and saved.members[2].state=="F" and saved.members[3].state=="D")
saved:bind(456,"story",gen,true)
assert(saved.ready and saved.count==0 and saved:price()==10000)
for i=1,64 do assert(saved:add("ABCD",false)) end
failKey=saved.key
assert(not saved:add("ABCD",false));assert(saved.hired==64)
local check=S.new(host);check:bind(456,"story",gen,true)
assert(check.ready and check.hired==64)
failKey=nil
assert(check:add("ABCD",false).id==65)
local page=check.key..".000002";data[page]="corrupt"
local bad=S.new(host);bad:bind(456,"story",gen,true);bad:bind(456,"story",gen,true)
assert(not bad.ready and bad.bad and not bad:add("ABCD",false))
gen=2
assert(not r:verify())
print("Party store: 140 hires, three pages, cap, fees, dismiss, fallen, reload, isolation and write-failure assertions passed")

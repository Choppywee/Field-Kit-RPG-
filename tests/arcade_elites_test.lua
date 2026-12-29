-- Load the actual native-independent classification from the controller.
local f=assert(io.open("scripts/lib/fieldkit_outbreak.luau","rb"))
local code=f:read("*a");f:close()
local prefix=assert(code:match("^(.-)function O%.new%("))
prefix=prefix:gsub('local Allies=require%("fieldkit_outbreak_allies"%)','')
local O=assert(load(prefix.."\nreturn O"))()
local ordinary,arcade={normal=0,elite=0,boss=0},{normal=0,elite=0,boss=0}
for bucket=0,99 do
    local roll=bucket*100+63
    local n=O.variant(roll,false,true,true) or "normal"
    local a=O.variant(roll,true,true,true) or "normal"
    ordinary[n]=ordinary[n]+1;arcade[a]=arcade[a]+1
    assert(O.variant(roll,true,true,false)==nil,"arcade elites OFF")
    assert(O.variant(roll,true,false,true)==nil,"global elites OFF")
    assert(O.variant(roll,false,false,true)==nil,"global elites OFF")
    assert(O.variant(roll,false,true,false)==O.variant(roll,false,true,true),"ordinary elite mix unchanged")
end
assert(ordinary.normal==88 and ordinary.elite==10 and ordinary.boss==2)
assert(arcade.normal==0 and arcade.elite==98 and arcade.boss==2)
print("PASS elite variants: ambient 88/10/2, arcade 0/98/2, independent and global switches")

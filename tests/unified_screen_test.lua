-- Native-free state model tests.
local S=dofile("scripts/lib/fieldkit_screen.luau")
local s=S.new()
local c={enabled=true,shop=true,showInventory=true,showCharacter=true,pets=true,garage=true,showLab=true}
assert(s:open("character",false,c))
local ids={"medical","talents","inventory","shop","finance","party","pets","garage","codex","weaponupgrades","clothingupgrades","hideout","building","factions","intel","research","implants","settings","character"}
for _,id in ipairs(ids) do
    assert(s:next(1,c)==id)
    assert(s:open(id,false,c))
    local a,b,d,e=s:flags()
    assert((a and 1 or 0)+(b and 1 or 0)+(d and 1 or 0)==1 and not e)
end
assert(s:next(-1,c)=="settings")
local target,direct=s:request(c,{inventory=true,previous=true},false)
assert(target=="inventory" and direct)
assert(not s:request(c,{inventory=true},true))
assert(s:open("settings",true,c))
assert(not s:open("inventory",false,c) and not s:next(1,c))
assert(not s:request(c,{inventory=true,next=true},false))
assert(s:close()==true)
c.shop=false;c.showCharacter=false;c.pets=false;c.garage=false;c.showLab=false;assert(s:open("inventory",false,c));assert(s:next(1,c)=="finance")
c.showInventory=false;assert(s:open("settings",false,c));assert(s:next(1,c)=="finance")
c.enabled=false;assert(not s:open("party",false,c) and s:open("settings",false,c))
s:close();local a,b,d,e=s:flags();assert(not a and not b and not d and not e)
print("PASS unified screen state: sixteen tabs, bidirectional routing, mutually exclusive flags, modal protection, disabled tabs, native pause lock and cleanup")

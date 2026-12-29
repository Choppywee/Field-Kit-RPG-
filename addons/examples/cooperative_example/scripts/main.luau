-- Explicitly installed example. No native calls, tick loops or world effects.
-- A developer would replace this flag with their own optional feature gate.
local enabled=vise.storage.get("enabled")==true
require("@/fieldkit_addon_client").connect(vise,{id="cooperative_example",name="Cooperative FieldKit Example",version="1.0.0"},function()return enabled end,function(v)
 local ok,result=pcall(vise.storage.set,"enabled",v)
 if not ok or result~=true then return false end
 enabled=v;return true
end)

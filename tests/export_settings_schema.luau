local S=require("../scripts/lib/fieldkit_settings")
local cfg=S.defaults()
-- Native snapshot order: all settings groups, then keyboard and controller.
-- The fifth group is displayed as page 7 to preserve old page navigation.
for i,group in ipairs(S.groups) do
    local page=i==5 and 7 or i
    for _,r in ipairs(group) do
        if S.nativeExcluded[r[1]] then continue end
        local n=cfg[r[1]]
        if r[4] then
            local factor=(r[1]=="xpRate" or r[1]=="outbreakXP") and 100 or 1
            print(table.concat({"ROW",page,r[1],r[2],r[3],(r[1]=="xpRate" or r[1]=="outbreakXP") and 1 or 2,r[4]*factor,r[5]*factor,r[6]*factor,n*factor},"\t"))
        else print(table.concat({"ROW",page,r[1],r[2],r[3],0,0,1,1,n and 1 or 0},"\t")) end
    end
end
for i=5,6 do
    for _,a in ipairs(S.actions) do
        local choices=i==5 and S.keyOptions or S.padOptions
        local val=i==5 and cfg.bindKeys[a[1]] or cfg.bindPads[a[1]]
        print(table.concat({"ROW",i,a[1],a[2],a[5],i==5 and 3 or 4,1,#choices,1,table.find(choices,val)},"\t"))
    end
end
for _,v in ipairs(S.keyOptions) do print("KEY\t"..v) end
for _,v in ipairs(S.padOptions) do print("PAD\t"..v) end

do
 local R=mod("fieldkit_research");local B=mod("fieldkit_backpack")
 local p=assert(B.decode(B.encode(B.new())))
 local names={}
 for _,b in ipairs(R.branches) do for _,n in ipairs(b[5]) do expect(not names[n],"unique project");names[n]=true end end
 expect(#R.branches==10 and #R.costs==5,"50 projects")
 for _,s in ipairs(R.samples) do
  expect(B.byId[s.id].lootOnly and B.byId[s.id].sell==0 and p.supplies[s.id]==0,"loot-only sample migration")
  p.supplies[s.id]=0
 end
 expect(not R.advance(p,B,1),"materials required")
 expect(not R.roll("normal",function()return 46 end) and R.roll("normal",function()return 45 end)[1]==1,"normal chance boundary")
 expect(not R.roll("fast",function()return 61 end) and R.roll("fast",function()return 60 end)[1]==1,"fast chance boundary")
 expect(R.roll("elite",function()return 100 end)[2]==1 and R.roll("boss",function()return 100 end)[3]==1 and R.roll("hunt",function()return 100 end)[3]==2,"elite and boss drops")
 local pos={x=12,y=15,z=4}
 local dropped=assert(R.ground(p,B,pos,{5,3,1}))
 expect(#p.ground==0 and #dropped.ground==3,"atomic physical-position registration")
 dropped=assert(B.decode(B.encode(dropped)))
 for _,s in ipairs(R.samples) do
  local key;for _,g in ipairs(dropped.ground) do if g.id==s.id then key=g.key end end
  expect(not B.pickup(dropped,key,40,40,4),"out of reach")
  dropped=assert(B.pickup(dropped,key,12,15,4))
 end
 expect(dropped.supplies.lazarus_tissue==5 and dropped.supplies.lazarus_mutation==3 and dropped.supplies.lazarus_core==1 and #dropped.ground==0,"all material pickups use authoritative backpack")
 local n=assert(R.advance(dropped,B,1))
 expect(n.supplies.lazarus_tissue==2 and R.rank(n,1)==1 and R.rank(dropped,1)==0,"material deduction is isolated")
 expect(not R.advance(n,B,1),"no repeated free upgrade")
 for i=1,10 do
  for j=R.rank(n,i)+1,5 do
   for k,s in ipairs(R.samples) do n.supplies[s.id]=R.costs[j][k] end
   n=assert(R.advance(n,B,i))
   expect(R.rank(n,i)==j,"every progression rank")
   for _,s in ipairs(R.samples) do expect(n.supplies[s.id]==0,"exact sample debit") end
  end
  expect(not R.advance(n,B,i),"max rank")
 end
 n=assert(B.decode(B.encode(n)))
 local m=R.modifiers(n)
 expect(m.regen==.01 and m.melee==.4 and m.xp==.4 and m.fracture==.5 and m.bleed==.5 and m.infection==.3 and m.run==.2 and m.maxHealth==.5 and m.staminaUse==.3 and m.damage==.4,"ten live modifier totals")
 expect(not B.decode(B.encode(n).."\nLR,1,5") and not B.decode(B.encode(B.new()).."\nLR,11,1") and not B.decode(B.encode(B.new()).."\nLR,1,6"),"corrupt/duplicate ranks rejected")
 local old=p;local allowed=false;local writes=0;local dropCount=0
 local base={regen=.05,run=.45}
 local x={outbreak={},artifacts={drop=function()dropCount=dropCount+1 end,bind=function()return base end},weaponLoot={tag=function()end},builder={api={commit=function(v)if allowed then old=v;writes=writes+1;return true end end}},bind=function(k)return k=="confirm" end}
 local r=R.new(x,B,{backpack=true,artifactDrops=true},function()return old end,function(v)if allowed then old=v;writes=writes+1;return true end end,function()end)
 old.supplies.lazarus_tissue=3
 r:input(x);expect(R.rank(old,1)==0 and old.supplies.lazarus_tissue==3 and writes==0,"save refused without material loss")
 allowed=true;r:input(x);expect(R.rank(old,1)==1 and old.supplies.lazarus_tissue==0,"confirmed research")
 x.outbreak.onArtifactDeath(pos,"boss","corpse");expect(dropCount==1 and #old.ground==3,"actual death hook retains artifacts and registers samples")
 old=n;local merged=r:bind(1,true)
 expect(math.abs(merged.regen-.06)<.000001 and math.abs(merged.run-.65)<.000001 and x.artifacts.mods==merged and base.run==.45,"research composes without mutating artifact")
 expect(r:bind(1,true)==merged and r:bind(1,false)==base,"cached modifiers and disabled guard")
 old=p;expect(r:bind(2,true)==base,"character isolation")
 local M=mod("fieldkit_medical")
 local injured=M.damage(B.new(),B,.13,6,true,true,.5)
 expect(not injured.injuries[6].fracture,"research raises fracture threshold")
 print("PASS LAZARUS: 50 ranks, material drops, pickup, bounded costs, all modifiers, rollback, persistence, isolation, artifact composition and fracture resistance")
end
do
 local R=mod("fieldkit_research")
 unloadfn("removed")
 local k=string.format("fieldkit.pack.%08X",charId)
 local p=B.new();p.supplies.lazarus_tissue=3
 storyBlobs[k]=B.encode(p)
 stored.settings_v1.enabled=true;stored.settings_v1.backpack=true;stored.settings_v1.showCharacter=true
 reload();for j=1,55 do step() end
 local x;for j=1,80 do local name,value=debug.getupvalue(tickfn,j);if name=="X" then x=value;break end;if not name then break end end
 expect(x and x.research,"actual research module registered")
 step("C");step(nil,"LB");for j=1,4 do step() end;step(nil,"LB");step(nil,"LB")
 tab("FIELDKIT / LAZARUS RESEARCH")
 step("ENTER")
 local saved=assert(B.decode(storyBlobs[k]))
 expect(R.rank(saved,1)==1 and saved.supplies.lazarus_tissue==0,"actual Research tab commits rank and samples")
 step("ESCAPE");for j=1,5 do step() end
 expect(x.am.regen==.002,"actual main tick composes research regeneration")
 x.outbreak.onArtifactDeath({x=101,y=102,z=3},"boss","research-corpse")
 saved=assert(B.decode(storyBlobs[k]))
 local found=0;for _,g in ipairs(saved.ground) do if B.byId[g.id].research then found=found+1 end end
 expect(found==3,"actual death callback saved three boss materials")
 unloadfn("removed");reload();for j=1,55 do step() end
 saved=assert(B.decode(storyBlobs[k]));expect(R.rank(saved,1)==1 and #saved.ground==3,"actual reload retains research and uncollected samples")
 print("PASS LAZARUS main UI: controller routing, confirmed unlock, active modifier, boss drop integration and reload")
end

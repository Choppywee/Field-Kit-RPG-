do
 local I=mod("fieldkit_implants");local p=B.new()
 expect(#I.slots==8 and #I.tiers==5 and I.cap==1000,"40 implant models")
 local seen={}
 for s=1,#I.slots do for t=1,#I.tiers do
  local row=I.offer(s,t);expect(not seen[row.hash] and row.price>0,"unique catalog");seen[row.hash]=true
  local n,cost=I.purchase(p,B,s,t);expect(n and cost==row.price and I.level(n,s,t)==1 and I.level(p,s,t)==0,"isolated purchase")
  p=n;expect(not I.purchase(p,B,s,t),"duplicate prevented")
  while I.level(p,s,t)<1000 do local next,c=I.upgrade(p,B,s,t,100);expect(next and c>0,"bounded upgrade");p=next end
  expect(not I.upgrade(p,B,s,t,1),"level cap")
 end end
 for s=1,#I.slots do p=assert(I.equip(p,B,s,5)) end
 local m=I.mods(p)
 expect(m.xp==2 and m.damage==1.5 and m.maxHealth==2 and m.regen==.025 and m.maxStamina==1.5 and m.staminaUse==.75 and m.resist==.45 and m.melee==2 and m.run==.65 and m.infection==.55 and m.bleed==.55 and m.fracture==.5,"actual legendary maximum modifiers")
 local combined={run=.45,staminaUse=.3,bleed=.5};I.merge(combined,m);expect(combined.run==.7 and combined.staminaUse==1 and combined.bleed==.85,"bounded composition")
 p=assert(B.decode(B.encode(p)));expect(I.level(p,8,1)==1000 and I.active(p,8)==5 and I.level(p,8,5)==1000,"all models persist")
 local n=assert(I.equip(p,B,8,0));expect(I.active(n,8)==0 and I.level(n,8,5)==1000 and not I.mods(n).infection,"disable retains ownership")
 n=assert(I.equip(n,B,8,1));expect(I.active(n,8)==1 and I.mods(n).infection<I.mods(p).infection,"tier switch one active")
 expect(not B.decode(B.encode(B.new()).."\nIA,1,5") and not B.decode(B.encode(p).."\nIM,1,1,1001"),"invalid ledger rejected")
 expect(I.signature(p,false)=="" and I.signature(p,true)~="","global enable scope")
 print("PASS implants: 40 distinct models, all purchase and upgrades through 1000, tier exclusivity, disabled retention, exact max modifiers, caps and save validation")
end
do
 local I=mod("fieldkit_implants")
 unloadfn("removed")
 local key=string.format("fieldkit.pack.%08X",charId);local p=B.new();p.research={[9]=1}
 storyBlobs[key]=B.encode(p)
 stored.settings_v1.enabled=true;stored.settings_v1.shop=true;stored.settings_v1.backpack=true;stored.settings_v1.implants=true;stored.settings_v1.payBuckMe=true
 bank=10000000;reload();for j=1,60 do step() end
 local x;for j=1,80 do local name,value=debug.getupvalue(tickfn,j);if name=="X" then x=value;break end;if not name then break end end
 local function saved()return assert(B.decode(storyBlobs[key])) end
 step("C");step(nil,"LB");for j=1,4 do step() end;step(nil,"LB")
 tab("FIELDKIT / LAZARUS IMPLANTS")
 x.implants.slot=7;x.implants.tier=5;step()
 local funds=bank
 step("ENTER");expect(bank==funds and I.level(saved(),7,5)==0,"purchase confirmation")
 step("ENTER");expect(bank==funds-I.price(7,5) and I.active(saved(),7)==5,"actual implant UI buy")
 x.implants.amount=100;funds=bank;local cost,project=I.quote(saved(),7,5,100)
 step("RMB");step("RMB");expect(bank==funds-cost and I.level(saved(),7,5)==project,"actual implant upgrade and payment")
 step("ESCAPE");for j=1,20 do step() end
 expect(math.abs(x.am.run-I.stats(7,5,project).run)<.00001 and x.am.staminaUse==.06,"actual merged research and implant bonus")
 step(inventoryKey);step("TAB");tab("FIELDKIT / SHOP");step("ENTER")
 x.store.section=1;x.store.filter=12;x.store:refresh()
 local idx;for j,row in ipairs(x.store.rows) do if row.type=="implant" and row.slot==1 and row.tier==1 then idx=j;break end end
 expect(idx,"implant shop category populated");x.store.index=idx;funds=bank
 step("ENTER");step("ENTER");expect(I.level(saved(),1,1)==1 and bank==funds-I.price(1,1),"actual shared shop buy")
 step("ESCAPE");if has("VENDORS / SELECT A SPECIALIST") then step("ESCAPE") end;unloadfn("removed");reload();for j=1,55 do step() end
 expect(I.level(saved(),7,5)==project and I.active(saved(),7)==5 and I.active(saved(),1)==1,"implant reboot persistence")
 print("PASS actual implant UI and Shop: purchase confirmation, BuckMe payment, upgrades, research integration, shop filter and restart")
end
do
 -- Reproduce the reported exact path: Legendary cardiac implant + spending a
 -- character point. A native maximum-health write can also reset current HP.
 local I,P=mod("fieldkit_implants"),mod("fieldkit_progress")
 unloadfn("removed")
 local key=string.format("fieldkit.pack.%08X",charId)
 local p=B.new();p=assert(I.purchase(p,B,3,5));p=assert(I.equip(p,B,3,5))
 storyBlobs[key]=B.encode(p)
 stored.settings_v1.enabled=true;stored.settings_v1.implants=true;stored.settings_v1.rpgEffects=true;stored.settings_v1.xp=true
 local old=native.call
 maxHpLive=100;hp=100
 native.call=function(name,sig,...)
  if name=="PED::SET_PED_MAX_HEALTH" then local _,v=...;maxHpLive=v;hp=math.min(hp,100);return end
  return old(name,sig,...)
 end
 reload();for j=1,60 do step() end
 local x;for j=1,80 do local name,value=debug.getupvalue(tickfn,j);if name=="X" then x=value;break end;if not name then break end end
 expect(x and x.am.maxHealth and maxHpLive>100 and hp==maxHpLive,"legendary heart full-health preservation")
 local progress=P.copy(x.progress.data);progress.xp=P.threshold[20];expect(x.progress:save(progress),"seed spendable points")
 step("C");expect(x.screen.tab=="character","character screen open")
 local full=maxHpLive;x.characterIndex=1
 local rank=x.progress.data.attrs[1];local page=x.stats.page
 step(nil,"DPAD_RIGHT");expect(x.stats.page==page%5+1 and x.progress.data.attrs[1]==rank,"D-pad detail tabs do not spend points")
 step(nil,"DPAD_LEFT");expect(x.stats.page==page and x.progress.data.attrs[1]==rank,"D-pad previous detail page")
 step("ENTER");expect(x.stats.focus=="attributes","confirm moves focus to attributes")
 step("RIGHT");for j=1,6 do step() end
 expect(x.screen.tab=="character" and maxHpLive==full and hp==full,"unrelated stat leaves heart bonus intact and menu open")
 x.characterIndex=4;step("RIGHT");for j=1,6 do step() end
 expect(x.screen.tab=="character" and maxHpLive>=full and hp==maxHpLive,"health rank write preserves full health and menu")
 hp=hp-7;step();expect(not x.screen.tab,"real damage still closes menu")
 native.call=old;unloadfn("removed");reload();for j=1,30 do step() end
 print("PASS legendary cardiac implant + live Character stat purchase: correct aggregate maximum, native HP reset recovery, genuine damage still closes UI")
end

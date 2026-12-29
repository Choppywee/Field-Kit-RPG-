do
 local T,M,P=mod("fieldkit_trauma"),mod("fieldkit_medical"),mod("fieldkit_weapon_purchase")
 local p=B.new();p.supplies.blood_pack=1;p.supplies.surgical_kit=1;p.supplies.prosthetic_kit=1;p.supplies.lazarus_serum=1;p.supplies.lazarus_matrix=6
 p=M.damage(p,B,.4,6,true,true);T.hit(p,.2,1,false);T.hit(p,.2,2,true)
 local n,drain,changed=T.pulse(p,B,true);expect(changed and n.medical.blood<1000 and n.medRegions[6].infection>0,"blood and wound progression")
 n.medical.blood=200;n=assert(T.treat(n,B,M,1,"blood_pack"));expect(n.medical.blood==500 and n.medical.skill==1,"transfusion exact one item")
 n=assert(T.treat(n,B,M,2,"surgical_kit"));expect(n.medical.organ==0,"organ surgery")
 n=assert(T.treat(n,B,M,6,"prosthetic_kit"));expect(n.injuries[6].hp==0 and n.medRegions[6].prosthetic and M.penalties(n,true)<M.penalties(n,false),"prosthetic partial functional recovery")
 n=assert(T.treat(n,B,M,6,"lazarus_serum"));expect(n.injuries[6].hp==65 and not n.medRegions[6].prosthetic and n.medRegions[6].infection==0,"regeneration")
 for i=1,5 do n=assert(T.treat(n,B,M,6,"lazarus_matrix")) end
 expect(not T.treat(n,B,M,6,"lazarus_matrix") and n.medRegions[6].rank==5,"bounded reinforcement")
 n=assert(B.decode(B.encode(n)));expect(n.medRegions[6].rank==5 and n.medical.skill==9,"save restore")
 expect(not B.decode(B.encode(n).."\nMX,1001,0,0,0") and not B.decode(B.encode(n).."\nMY,7,0,0,0,6"),"malformed trauma refused")
 local drugs=0
 for _,d in ipairs(B.supplies) do if d.kind=="drug" or d.channel and d.kind=="medical" then expect(T.classify(d)~=nil,"drug mapping "..d.id);drugs=drugs+1 end end
 expect(drugs>=65,"all medical/recreational drugs mapped")
 local severe=B.new();severe.medical={blood=250,skill=12,concussion=50,organ=80};severe.medRegions={[2]={burn=60,infection=70,rank=2,prosthetic=false}}
 local before=T.penalty(severe,{},true);local after=T.penalty(severe,{Guard={d=B.byId.morphine}},true)
 expect(after<before,"timed pain relief")
 expect(T.consume(severe,B.byId.amoxicillin,M) and severe.medRegions[2].infection==45,"infection item")
 local drops=assert(T.loot(B.new(),B,{x=11,y=12,z=13},"hunt",nil,nil,function()return 100 end))
 expect(#drops.ground==2 and drops.ground[1].id=="lazarus_serum","verified hunt medical samples")
 print("PASS expanded medicine: blood, local infection, organ damage, burn, concussion, prosthetic, regeneration, progression, all drug mappings and rare rewards")
 local hp,cap,vel,stamina=200,200,0,5
 local money,saveOK,healthOK=1000,true,true
 local data=B.new();local hero=string.rep("P",16);local source=nil
 local x={outbreak={exposure=0,treat=function(self)self.exposure=0 end},effects={active={}},debit=function(price)if money<price then return end;money=money-price;return {price=price,label="test"} end,refund=function(r)money=money+r.price;return true end,paymentLabel=function()return "Wallet" end}
 local cfg={trauma=true,traumaExpanded=true,traumaBleeding=true,traumaFractures=true,traumaPenalties=true}
 local api={B=B,get=function()return data end,commit=function(v)if not saveOK then return false end;data=v;return true end}
 local function native(name,sig,...)
  if name=="ENTITY::GET_ENTITY_HEALTH" then return true,hp elseif name=="ENTITY::GET_ENTITY_MAX_HEALTH" then return true,cap
  elseif name=="ENTITY::SET_ENTITY_HEALTH" then if healthOK then local _,v=...;hp=v end;return true
  elseif name=="ENTITY::GET_ENTITY_VELOCITY" then return true,vel,0,0 elseif name=="PED::_GET_PED_STAMINA" then return true,stamina
  elseif name=="ENTITY::GET_LAST_ENTITY_TO_DAMAGE_ENTITY" then return true,source elseif name=="FIRE::IS_ENTITY_ON_FIRE" then return true,false end
  return false
 end
 local med=M.new(native,function()end,api,cfg,x)
 med:tick(.25,hero,true);vel=5
 for i=1,20 do hp=hp-1;med:tick(.25,hero,true) end
 expect(not next(data.injuries or {}) and hp==180,"exertion does not manufacture trauma or bleed")
 med:strain(hero,180,178);hp=178;med:tick(.25,hero,true);expect(not next(data.injuries or {}),"survival strain not converted into wound")
 source=string.rep("E",16);hp=hp-4;med:tick(.25,hero,true);expect(next(data.injuries),"fresh hostile damage while running still counted")
 data=M.damage(data,B,.4,6,true,true);data.medical={blood=100,skill=77,concussion=70,organ=90};data.medRegions={[6]={burn=20,infection=80,prosthetic=false,rank=3}}
 x.outbreak.exposure=45;med:tick(.25,hero,false)
 med:apply("paid_heal",1,false);expect(money==1000,"requires confirmation")
 saveOK=false;local old=hp;med:apply("paid_heal",1,false);expect(money==1000 and hp==old and data.medical.blood==100,"failed save refunds and rolls HP back")
 saveOK=true;healthOK=false;med:apply("paid_heal",1,false);med:apply("paid_heal",1,false);expect(money==1000 and data.medical.blood==100,"native refusal refunds")
 healthOK=true;med:apply("paid_heal",1,false);med:apply("paid_heal",1,false)
 expect(money==500 and hp==200 and data.medical.blood==1000 and data.medical.skill==77 and data.medRegions[6].rank==3 and data.medRegions[6].infection==0 and data.injuries[6].hp==65 and x.outbreak.exposure==0,"paid full recovery preserves permanent progression")
 med:paid();med:paid();expect(money==500,"healthy no charge")
 local colors={}
 local pal={background={.1,.1,.1,1},panel={.2,.2,.2,1},accent={.2,.9,.3,1},text={1,1,1,1},muted={.5,.5,.5,1},selected={.3,.3,.3,1},card={.1,.2,.2,1},dark={.1,.1,.1,1},warning={1,.7,.1,1}}
 for _,enabled in ipairs({true,false}) do
  cfg.traumaExpanded=enabled
  local pink=false
  med:draw(function(x,y,w,h,c)if x==1144 and y==741 and w==330 and h==39 and c[1]>c[3] and c[3]>c[2] then pink=true end end,function()end,pal,{},1,0,0)
  expect(pink,"always-visible pink paid recovery bottom-right")
 end
 cfg.traumaExpanded=true
 print("PASS paid recovery pink card visible with expanded medical on and off")
 print("PASS running/strain guard and paid recovery: no false wounds, genuine moving hit, payment confirmation, refusal, rollback, full restoration and preservation")
 local w,has,grant,delivered,mode=2000,false,1,0,0
 local buy=P.new({owned=function()return has end,valid=function()return true end,debit=function(price)if w<price then return end;w=w-price;return {price=price} end,refund=function(r)w=w+r.price;return true end,give=function()mode=mode+1;return true,grant end,notice=function()end,log=function()end,delivered=function()delivered=delivered+1 end})
 local item={hash=123,price=650,label="test"}
 buy:begin(item,hero,"A");buy:begin(item,hero,"A");expect(w==1350 and mode==1,"pending blocks duplicate")
 has=true;buy:tick(.1,hero,"A");expect(w==1350 and delivered==1 and not buy.job,"verified purchase")
 has=false;grant=0;buy:begin(item,hero,"A");expect(w==1350 and not buy.job,"explicit native failure refunded")
 grant=1;buy:begin(item,hero,"A");for i=1,40 do buy:tick(.25,hero,"B") end;expect(w==700 and not buy.job,"no cross-character refund or lock")
 for i=1,40 do buy:tick(.25,hero,"A") end
 expect(w==1350 and not buy.job,"verified non-delivery timeout refunded")
 has=nil;buy:begin(item,hero,"A");expect(w==1350,"uncertain ownership no purchase")
 print("PASS weapon shop transaction: exact debit, duplicate guard, readback, explicit refusal, delayed timeout refund and character isolation")
end
do
 unloadfn("removed")
 local key=string.format("fieldkit.pack.%08X",charId)
 local data=B.new()
 for _,id in ipairs({"amoxicillin","antiseptic_wipes","burn_dressing","acetaminophen","blood_pack","saline_pouch","prosthetic_kit","lazarus_serum","lazarus_matrix","antidote"}) do data.supplies[id]=1 end
 data.supplies.surgical_kit=2
 data.medical={blood=350,skill=4,concussion=10,organ=20}
 data.medRegions={[6]={burn=30,infection=65,prosthetic=false,rank=2},[3]={burn=65,infection=50,prosthetic=false,rank=0}}
 data.injuries={[6]={hp=0,bleed=0,fracture=true}}
 storyBlobs[key]=B.encode(data)
 stored.settings_v1.enabled=true;stored.settings_v1.shop=true;stored.settings_v1.trauma=true;stored.settings_v1.traumaExpanded=true;stored.settings_v1.backpack=true;stored.settings_v1.payBuckMe=true;stored.settings_v1.weapons=true
 owned={[W]=true};storedWeapons={};equipped=W;bank=100000;hp=170;vx=0;vy=0;vz=0
 reload();for j=1,60 do step() end
 local x;for j=1,80 do local name,value=debug.getupvalue(tickfn,j);if name=="X" then x=value;break end;if not name then break end end
 expect(x and x.gunBuy,"new purchase module loaded")
 step(inventoryKey);step("TAB");tab("FIELDKIT / SHOP");step("ENTER")
 x.store.section=1;x.store.filter=2;x.store:refresh()
 local idx;for i,r in ipairs(x.store.rows) do if r.type=="gunshop" and (r.kind=="side" or r.kind=="long") then idx=i;break end end
 expect(idx,"buyable weapon in shop");x.store.index=idx
 local row=x.store.rows[idx];local funds=bank;extra.shopGrant="deliver";extra.shopGrants=0
 step("ENTER");step("ENTER");for i=1,5 do step() end
 expect(owned[row.hash] and extra.shopGrants==1 and bank==funds-row.price and not x.gunBuy.job,"real shop confirmation -> native weapon ownership and exact BuckMe debit")
 x.store:refresh();idx=nil;for i,r in ipairs(x.store.rows) do if r.type=="gunshop" and r.hash~=row.hash then idx=i;break end end
 expect(idx,"second weapon");x.store.index=idx;funds=bank;extra.shopGrant="refuse"
 step("ENTER");step("ENTER");expect(bank==funds and not x.gunBuy.job,"real shop refusal refunded")
 extra.shopGrant=nil
 step("ESCAPE");step("ESCAPE");for i=1,5 do step() end
 step("C");step("TAB");tab("FIELDKIT / MEDICAL")
 local function saved()return assert(B.decode(storyBlobs[key])) end
 local infection=saved().medRegions[6].infection;x.builder.api.use("amoxicillin",false)
 expect(saved().supplies.amoxicillin==0 and saved().medRegions[6].infection==infection-25,"real inventory drug updates trauma "..tostring(saved().supplies.amoxicillin).." infection="..tostring(saved().medRegions[6].infection).." "..table.concat(log," | "):sub(-1300))
 expect(#x.med:options()==16,"expanded medical has all sixteen actions")
 local beforeNav=bank;local action=x.med.action
 for _,v in ipairs({{"DPAD_RIGHT",2},{"DPAD_DOWN",6},{"DPAD_RIGHT",7},{"DPAD_DOWN",11},{"DPAD_UP",7},{"DPAD_LEFT",6},{"DPAD_UP",2}}) do
  step(nil,v[1]);expect(x.med.action==v[2] and x.med.focus=="treatment","four-way movement "..v[1])
 end
 step(nil,"DPAD_UP");expect(x.med.focus=="region","top enters region selection")
 local beforeRegion=x.med.index;step(nil,"DPAD_DOWN");expect(x.med.index==beforeRegion+1,"region navigation")
 step(nil,"DPAD_RIGHT");expect(x.med.focus=="treatment" and x.med.action==2 and bank==beforeNav and not x.med.confirm,"safe return to treatment grid")
 local medmod=mod("fieldkit_medical");local basic={"bandage","tourniquet","splint","medkit","paid_heal"}
 expect(medmod.treatmentMove(basic,1,0,1)==5 and medmod.treatmentMove(basic,5,0,-1)==4,"sparse basic grid reaches paid and nearest treatment")
 print("PASS 1.5.4 Medical four-direction selection, separate body region focus, sparse grid and no navigation purchase")
 for _,label in ipairs({"Bandage","Tourniquet","Splint","Heal All / First Aid","Blood transfusion","Burn care","Wound infection","Pain relief","Concussion care","Organ surgery","Prosthetic","LAZARUS regeneration","LAZARUS reinforcement","Outbreak infection","Blood reserve / saline","HEAL ALL / PAID","$500"}) do expect(has(label),"action visible without scrolling: "..label) end
 local function choose(id,region)
  for j,k in ipairs(x.med:options()) do if k==id then x.med.action=j;break end end
  x.med.index=region or x.med.index;step();step("ENTER")
 end
 choose("burn_care",1);expect(saved().supplies.burn_dressing==1,"wrong region preserves burn dressing")
 local pre=saved();choose("burn_care",6)
 expect(saved().supplies.burn_dressing==0 and saved().medRegions[6].burn==math.max(0,pre.medRegions[6].burn-30) and saved().medRegions[3].burn==pre.medRegions[3].burn,"burn care targets selected region and not worst")
 pre=saved();choose("infection_care",6)
 expect(saved().supplies.antiseptic_wipes==0 and saved().medRegions[6].infection==math.max(0,pre.medRegions[6].infection-25) and saved().medRegions[3].infection==pre.medRegions[3].infection,"wound care targets selected region")
 choose("pain_care",6);expect(saved().supplies.acetaminophen==0 and x.effects.active.Guard.d.id=="acetaminophen","pain care starts existing timed effect")
 choose("concussion_care",7);expect(saved().medical.concussion==0 and saved().supplies.surgical_kit==1,"concussion directs head care")
 choose("organ_care",7);expect(saved().medical.organ==0 and saved().supplies.surgical_kit==0,"organ surgery uses shared kit")
 pre=saved();choose("blood_pack",1);expect(saved().medical.blood>pre.medical.blood and saved().supplies.blood_pack==0,"transfusion")
 pre=saved();choose("saline_care",1);expect(saved().medical.blood>pre.medical.blood and saved().supplies.saline_pouch==0,"saline")
 choose("prosthetic_kit",6);expect(saved().medRegions[6].prosthetic and saved().supplies.prosthetic_kit==0,"prosthetic")
 choose("lazarus_serum",6);expect(saved().injuries[6].hp==65 and not saved().medRegions[6].prosthetic and saved().supplies.lazarus_serum==0,"regeneration")
 choose("lazarus_matrix",3);expect(saved().medRegions[3].rank==1 and saved().supplies.lazarus_matrix==0,"reinforcement")
 -- Direct paid button shortcut; color and all actions are checked in module draw.
 step("RMB");expect(x.med.action==#x.med:options() and has("FULL RECOVERY"),"paid recovery shortcut")
 funds=bank;step("ENTER");expect(bank==funds,"paid recovery confirmation");step("ENTER")
 local p=saved();expect(bank==funds-500 and p.medical.blood==1000 and p.medRegions[6].rank==2 and p.medRegions[6].burn==0 and p.medRegions[3].rank==1,"actual Medical paid recovery")
 print("PASS complete Medical treatment grid: all 16 labels visible, exact regional treatment, no unnecessary consumption, timed pain relief, surgical/blood/prosthetic/regeneration/upgrade actions, paid shortcut and confirmation")
 step("ESCAPE");unloadfn("removed");reload();for i=1,55 do step() end
 expect(saved().medical.blood==1000 and saved().medRegions[6].rank==2 and owned[row.hash],"reload preserves healing, reinforcement and native ownership")
 print("PASS actual Shop and Medical UI: native delivery, payment refusal, inventory drug, paid recovery and save reload")
end

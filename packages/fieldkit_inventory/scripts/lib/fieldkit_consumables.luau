-- Fictional RPG effects only. Price, mass, HP %, food, drink, channel, %, seconds, drawback %.
local C={items={},pools={food={},drink={},medical={}}}
local function group(category,kind,rows)
 for _,v in ipairs(rows) do
  local d={id=v[1]:lower():gsub(" ","_"),label=v[1],kind=kind,category=category,price=v[2],weight=v[3],heal=v[4]/100,food=v[5],drink=v[6],channel=v[7],power=v[8],duration=v[9],penalty=v[10] or 0,max=10,cooldown=math.ceil(v[9]/4),rarity=v[2]>=30 and "Rare" or v[2]>=12 and "Uncommon" or "Common",sell=v[11] and math.max(1,math.floor(v[2]*.4)) or nil,art=v[11] or kind=="food" and "s_ration" or kind=="drink" and "s_water" or "s_pills"}
  d.summary="HP +"..v[4].."%   Food +"..d.food.."   Water +"..d.drink
  d.detail=d.channel.." +"..d.power.."% / "..d.duration.."s   CD "..d.cooldown.."s"
  table.insert(C.items,d);table.insert(C.pools[kind],d.id)
 end
end
group("Medical Supplies","medical",{
 {"Acetaminophen",7,25,6,0,0,"Guard",3,30},{"Ibuprofen",10,25,4,0,0,"Guard",6,55},{"Naproxen",14,25,3,0,0,"Guard",5,110},{"Aspirin",6,25,5,0,0,"Guard",2,45}})
group("Pharmaceuticals","medical",{
 {"Amoxicillin",24,35,6,0,0,"Infection shield",17,75},{"Doxycycline",28,35,3,0,0,"Infection shield",25,100},{"Azithromycin",32,35,8,0,0,"Infection shield",21,90},
 {"Prednisone",16,30,6,0,0,"Guard",8,70},{"Lidocaine",19,40,3,0,0,"Guard",11,40},{"Morphine",35,50,12,0,0,"Guard",19,50,14},
 {"Diazepam",12,20,4,0,0,"Guard",7,80,4},{"Alprazolam",14,20,3,0,0,"Guard",9,65,5},{"Lorazepam",15,20,5,0,0,"Guard",10,55,6},{"Clonazepam",21,20,3,0,0,"Guard",8,140,7},
 {"Melatonin",8,20,4,0,0,"Satiety",20,100},{"Zolpidem",12,20,8,0,0,"Satiety",35,90,8}})
group("Stimulants","medical",{
 {"Caffeine Tablets",6,20,1,0,0,"Melee",6,50},{"Adderall",19,20,2,0,0,"Melee",14,75,4},{"Modafinil",22,20,1,0,0,"Melee",9,170,3},{"Methylphenidate",16,20,2,0,0,"Melee",13,65,3},{"Nicotine Gum",5,25,1,0,0,"Melee",4,65},
 {"Guarana",8,20,2,0,0,"Melee",7,95},{"Theobromine",7,20,1,0,0,"Melee",5,120}})
group("Supplements","medical",{{"Testosterone",30,40,3,0,0,"Melee",17,100},{"Oxandrolone",26,35,4,0,0,"Melee",12,130},{"Creatine",12,100,2,0,0,"Melee",10,85}})
group("Recreational Drugs","medical",{{"Ketamine",23,25,3,0,0,"Guard",15,60,16},{"Psilocybin",11,20,1,0,0,"Guard",12,45,18},{"MDMA",16,25,2,0,0,"Melee",21,50,10},{"Kava",9,40,2,0,0,"Guard",6,100,5}})
group("Survival Rations","food",{
 {"Protein Bar",4,85,4,14,0,"Melee",4,50},{"Beef Jerky",5,110,3,19,0,"Satiety",16,85},{"Canned Tuna",6,180,7,23,0,"Guard",3,60},{"Canned Chicken",7,240,8,28,0,"Melee",5,75},{"Canned Beans",5,280,5,24,0,"Satiety",30,140},{"Canned Soup",6,340,5,19,12,"Hydration",14,90},{"Military MRE",14,610,11,55,5,"Satiety",36,180},{"Peanut Butter",6,200,5,33,0,"Satiety",23,110},{"Trail Mix",4,90,4,15,0,"Melee",5,55}})
group("Food","food",{
 {"Granola Bar",3,60,3,11,0,"Satiety",9,45},{"Chocolate Bar",3,70,2,9,0,"Melee",8,30},{"Cheeseburger",9,340,8,41,0,"Satiety",22,100},{"Pizza",8,230,6,32,0,"Guard",4,80},{"Breakfast Sandwich",7,220,6,26,0,"Melee",7,65},{"Steak Dinner",18,520,14,48,0,"Melee",10,110},{"Instant Noodles",3,160,3,18,0,"Satiety",12,75},{"Fresh Apple",2,130,3,9,7,"Hydration",8,60},{"Banana",2,120,3,11,0,"Melee",3,60},{"Greek Yogurt",5,170,6,16,4,"Guard",4,55},{"Hard Boiled Eggs",4,130,4,17,0,"Satiety",18,105}})
group("Beverages","drink",{
 {"Coconut Water",4,440,4,0,37,"Hydration",19,90},{"Electrolyte Drink",5,500,3,0,45,"Hydration",28,100},{"Black Coffee",4,260,2,0,12,"Melee",7,80},{"Espresso",3,65,1,0,4,"Melee",11,35},{"Energy Drink",6,340,3,0,16,"Melee",10,90},{"Protein Shake",8,400,8,18,18,"Melee",8,95},{"Orange Juice",4,310,4,3,24,"Guard",3,45},{"Whole Milk",4,320,5,10,21,"Satiety",12,90},{"Green Tea",3,250,3,0,19,"Hydration",12,110},{"Cola",3,360,2,0,17,"Melee",5,40}})
group("Food","food",{
 {"Chicken Burrito",7,240,4,25,0,"Satiety",9,68,0,"fk_chicken_burrito"},
 {"Tuna Melt",8,243,5,26,0,"Guard",10,71,0,"fk_tuna_melt"},
 {"Turkey Wrap",9,246,6,27,0,"Melee",11,74,0,"fk_turkey_wrap"},
 {"Tomato Bisque",10,249,7,28,0,"Satiety",12,77,0,"fk_tomato_bisque"},
 {"Lentil Stew",11,252,8,29,0,"Guard",13,80,0,"fk_lentil_stew"},
 {"Pork Tacos",12,255,9,30,0,"Melee",14,83,0,"fk_pork_tacos"},
 {"Grilled Salmon",13,258,4,31,0,"Satiety",15,86,0,"fk_grilled_salmon"},
 {"Rice Bowl",14,261,5,32,0,"Guard",16,89,0,"fk_rice_bowl"},
 {"Clam Chowder",15,264,6,33,0,"Melee",17,92,0,"fk_clam_chowder"},
 {"Mac and Cheese",16,267,7,34,0,"Satiety",18,95,0,"fk_mac_and_cheese"},
 {"Beef Chili",17,270,8,35,0,"Guard",19,98,0,"fk_beef_chili"},
 {"Club Sandwich",18,273,9,36,0,"Melee",9,101,0,"fk_club_sandwich"},
 {"Vegetable Curry",7,276,4,37,0,"Satiety",10,104,0,"fk_vegetable_curry"},
 {"Chicken Pot Pie",8,279,5,38,0,"Guard",11,107,0,"fk_chicken_pot_pie"},
 {"Fried Rice",9,282,6,39,0,"Melee",12,110,0,"fk_fried_rice"},
 {"Baked Potato",10,285,7,40,0,"Satiety",13,113,0,"fk_baked_potato"},
 {"Fish Tacos",11,288,8,41,0,"Guard",14,116,0,"fk_fish_tacos"},
 {"Cornbread",12,291,9,42,0,"Melee",15,119,0,"fk_cornbread"},
 {"Meatball Sub",13,294,4,43,0,"Satiety",16,122,0,"fk_meatball_sub"},
 {"Omelet",14,297,5,25,0,"Guard",17,125,0,"fk_omelet"},
 {"Pasta Primavera",15,300,6,26,0,"Melee",18,128,0,"fk_pasta_primavera"},
 {"Chicken Salad",16,303,7,27,0,"Satiety",19,131,0,"fk_chicken_salad"},
 {"Dumplings",17,306,8,28,0,"Guard",9,134,0,"fk_dumplings"},
 {"Pulled Pork",18,309,9,29,0,"Melee",10,137,0,"fk_pulled_pork"},
 {"Shrimp Gumbo",7,312,4,30,0,"Satiety",11,140,0,"fk_shrimp_gumbo"},
})
group("Beverages","drink",{
 {"Lemonade",3,300,2,0,22,"Hydration",8,48,0,"fk_lemonade"},
 {"Pineapple Juice",4,303,3,0,23,"Melee",9,51,0,"fk_pineapple_juice"},
 {"Cherry Soda",5,306,4,0,24,"Guard",10,54,0,"fk_cherry_soda"},
 {"Iced Latte",6,309,2,0,25,"Hydration",11,57,0,"fk_iced_latte"},
 {"Peach Tea",7,312,3,0,26,"Melee",12,60,0,"fk_peach_tea"},
 {"Sparkling Water",8,315,4,0,27,"Guard",13,63,0,"fk_sparkling_water"},
 {"Ginger Ale",3,318,2,0,28,"Hydration",14,66,0,"fk_ginger_ale"},
 {"Grapefruit Juice",4,321,3,0,29,"Melee",15,69,0,"fk_grapefruit_juice"},
 {"Root Beer",5,324,4,0,30,"Guard",16,72,0,"fk_root_beer"},
 {"Coconut Milk",6,327,2,0,31,"Hydration",17,75,0,"fk_coconut_milk"},
 {"Cold Brew",7,330,3,0,32,"Melee",18,78,0,"fk_cold_brew"},
 {"Hibiscus Tea",8,333,4,0,33,"Guard",8,81,0,"fk_hibiscus_tea"},
 {"Lime Soda",3,336,2,0,34,"Hydration",9,84,0,"fk_lime_soda"},
 {"Mango Smoothie",4,339,3,0,35,"Melee",10,87,0,"fk_mango_smoothie"},
 {"Berry Shake",5,342,4,0,36,"Guard",11,90,0,"fk_berry_shake"},
 {"Apple Juice",6,345,2,0,37,"Hydration",12,93,0,"fk_apple_juice"},
 {"Oat Milk",7,348,3,0,38,"Melee",13,96,0,"fk_oat_milk"},
 {"Grape Soda",8,351,4,0,22,"Guard",14,99,0,"fk_grape_soda"},
 {"Mint Tea",3,354,2,0,23,"Hydration",15,102,0,"fk_mint_tea"},
 {"Tomato Juice",4,357,3,0,24,"Melee",16,105,0,"fk_tomato_juice"},
})
group("Recreational Drugs","medical",{
 {"LSD",14,15,1,0,0,"Melee",16,35,8,"fk_lsd"},
 {"Mescaline",15,18,2,0,0,"Guard",17,38,9,"fk_mescaline"},
 {"Salvia",16,21,1,0,0,"Melee",18,41,10,"fk_salvia"},
 {"Hashish",17,24,2,0,0,"Guard",19,44,11,"fk_hashish"},
 {"Opium",18,27,1,0,0,"Melee",20,47,12,"fk_opium"},
 {"Kratom",19,30,2,0,0,"Guard",21,50,13,"fk_kratom"},
 {"Nitrous Oxide",20,33,1,0,0,"Melee",22,53,14,"fk_nitrous_oxide"},
 {"DMT",21,36,2,0,0,"Guard",23,56,15,"fk_dmt"},
 {"DXM",22,39,1,0,0,"Melee",24,59,16,"fk_dxm"},
 {"MDA",23,42,2,0,0,"Guard",25,62,17,"fk_mda"},
 {"PCP",24,45,1,0,0,"Melee",26,65,18,"fk_pcp"},
 {"GHB",25,48,2,0,0,"Guard",16,68,8,"fk_ghb"},
 {"Peyote",26,51,1,0,0,"Melee",17,71,9,"fk_peyote"},
 {"Khat",27,54,2,0,0,"Guard",18,74,10,"fk_khat"},
 {"Mephedrone",28,57,1,0,0,"Melee",19,77,11,"fk_mephedrone"},
 {"Codeine",29,60,2,0,0,"Guard",20,80,12,"fk_codeine"},
 {"THC Gummies",30,63,1,0,0,"Melee",21,83,13,"fk_thc_gummies"},
 {"THC Wax",31,66,2,0,0,"Guard",22,86,14,"fk_thc_wax"},
 {"Spice",32,69,1,0,0,"Melee",23,89,15,"fk_spice"},
 {"Amanita",33,72,2,0,0,"Guard",24,92,16,"fk_amanita"},
})
group("Medical Supplies","medical",{
 {"Burn Dressing",13,65,7,0,0,"Guard",10,55,0,"fk_burn_dressing"},
 {"Trauma Seal",14,68,8,0,0,"Infection shield",11,58,0,"fk_trauma_seal"},
 {"Gauze Roll",15,71,9,0,0,"Guard",12,61,0,"fk_gauze_roll"},
 {"Splint",16,74,10,0,0,"Infection shield",13,64,0,"fk_splint"},
 {"Field Sutures",17,77,11,0,0,"Guard",14,67,0,"fk_field_sutures"},
 {"Cooling Patch",18,80,12,0,0,"Infection shield",15,70,0,"fk_cooling_patch"},
 {"Antiseptic Wipes",19,83,13,0,0,"Guard",16,73,0,"fk_antiseptic_wipes"},
 {"Compression Wrap",20,86,14,0,0,"Infection shield",17,76,0,"fk_compression_wrap"},
 {"Eye Wash",21,89,15,0,0,"Guard",18,79,0,"fk_eye_wash"},
 {"Wound Gel",22,92,16,0,0,"Infection shield",19,82,0,"fk_wound_gel"},
 {"Emergency Blanket",23,95,7,0,0,"Guard",20,85,0,"fk_emergency_blanket"},
 {"Rescue Inhaler",24,98,8,0,0,"Infection shield",10,88,0,"fk_rescue_inhaler"},
 {"Ice Pack",25,101,9,0,0,"Guard",11,91,0,"fk_ice_pack"},
 {"Trauma Kit",26,104,10,0,0,"Infection shield",12,94,0,"fk_trauma_kit"},
 {"Saline Pouch",27,107,11,0,0,"Guard",13,97,0,"fk_saline_pouch"},
})
group("Supplements","medical",{
 {"Whey Isolate",10,35,2,0,0,"Speed",11,92,0,"fk_whey_isolate"},
 {"BCAA Blend",11,38,3,0,0,"Guard",12,95,0,"fk_bcaa_blend"},
 {"Zinc",12,41,4,0,0,"Hydration",13,98,0,"fk_zinc"},
 {"Magnesium",13,44,5,0,0,"Melee",14,101,0,"fk_magnesium"},
 {"Vitamin C",14,47,2,0,0,"Guard",15,104,0,"fk_vitamin_c"},
 {"Iron Tablets",15,50,3,0,0,"Hydration",16,107,0,"fk_iron_tablets"},
 {"Fish Oil",16,53,4,0,0,"Melee",17,110,0,"fk_fish_oil"},
 {"Beta Alanine",17,56,5,0,0,"Guard",18,113,0,"fk_beta_alanine"},
 {"Collagen",18,59,2,0,0,"Hydration",19,116,0,"fk_collagen"},
 {"Electrolyte Gel",19,62,3,0,0,"Speed",20,119,0,"fk_electrolyte_gel"},
})
group("Snacks","food",{
 {"Salted Pretzels",3,60,2,9,0,"Melee",5,30,0,"fk_salted_pretzels"},
 {"Fruit Leather",4,63,3,10,0,"Satiety",6,33,0,"fk_fruit_leather"},
 {"Roasted Almonds",5,66,4,11,0,"Melee",7,36,0,"fk_roasted_almonds"},
 {"Cheese Crackers",6,69,2,12,0,"Satiety",8,39,0,"fk_cheese_crackers"},
 {"Honey Cake",7,72,3,13,0,"Melee",9,42,0,"fk_honey_cake"},
 {"Dried Mango",3,75,4,14,0,"Satiety",10,45,0,"fk_dried_mango"},
 {"Rice Cakes",4,78,2,15,0,"Melee",11,48,0,"fk_rice_cakes"},
 {"Corn Chips",5,81,3,16,0,"Satiety",12,51,0,"fk_corn_chips"},
 {"Oat Cookies",6,84,4,17,0,"Speed",13,54,0,"fk_oat_cookies"},
 {"Sunflower Seeds",7,87,2,18,0,"Satiety",14,57,0,"fk_sunflower_seeds"},
})
function C.new()
 local e={active={},wait={},time=0}
 function e:tick(dt,clear)
  self.time=self.time+dt
  if clear then self.flash=nil;self.active={};self.wait={} end
  for k,v in pairs(self.active) do if v.finish<=self.time then self.active[k]=nil end end
  for k,v in pairs(self.wait) do if v<=self.time then self.wait[k]=nil end end
 end
 function e:bonus(k)
  local v=self.active[k];return v and v.d.power/100 or 0
 end
 function e:record(p,d,B,clock)
  if not clock or not clock.now then return end
  local now=clock.now()
  p.buffExpiry={}
  for channel,v in pairs(self.active) do
   if channel~=d.channel then p.buffExpiry[v.d.id]=now+math.ceil(v.finish-self.time) end
  end
  p.buffExpiry[d.id]=now+d.duration
 end
 function e:restore(p,B,clock)
  self:tick(0,true)
  if not clock or not clock.now then return end
  local now=clock.now()
  for id,expires in pairs(p.buffExpiry or {}) do
   local d=B.byId[id];local left=expires-now
   if d and d.channel and left>0 and left<=d.duration then
    self.active[d.channel]={finish=self.time+left,d=d}
    if left>d.duration-d.cooldown then self.wait[id]=self.time+left-d.duration+d.cooldown end
   end
  end
 end
 function e:start(d)
  self.flash=(d.category=="Recreational Drugs" or d.kind=="drug") and self.time+1.4 or nil
  self.active[d.channel]={finish=self.time+d.duration,d=d}
  self.wait[d.id]=self.time+d.cooldown
 end
 function e:update(dt,out,reset,c)
  self:tick(dt,reset)
  self.melee=self:bonus("Melee");out.satiety=self:bonus("Satiety");out.shield=self:bonus("Infection shield")
  out.drinkBuff=self:bonus("Hydration")
  if c.sideEffects then
   local guard=self.active.Guard
   if guard then self.melee=self.melee-guard.d.penalty/100 end
   local boost=self.active.Melee
   if boost then out.drinkBuff=out.drinkBuff-boost.d.penalty/100 end
  end
 end
 function e:draw(txt,p,penalties,icon)
  local y=122
  for _,v in pairs(self.active) do
   if icon then icon({id=v.d.id},24,y-3,20,p.accent) end
   txt(49,y,v.d.label.."   "..v.d.channel.." +"..v.d.power.."%   "..math.ceil(v.finish-self.time).."s"..(penalties and v.d.penalty>0 and ((v.d.channel=="Guard" and "  Melee -" or "  Drain +")..v.d.penalty.."%") or ""),13,p.accent,true)
   y=y+19
  end
 end
 return e
end
return C

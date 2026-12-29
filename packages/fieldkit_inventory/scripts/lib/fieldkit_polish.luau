-- Shared presentation only. Every number is read from the existing colony,
-- equipment, expedition or party state; this module does not change saves.
local P={}
local C=require("@/fieldkit_colony")
local roleColors={{.50,.83,.62,1},{.95,.62,.38,1},{.40,.78,.90,1},{.70,.57,.90,1},{.87,.79,.42,1}}
local roleIcons={"pack","shield","medical","recon","transport"}
local facilities={"housing","food","water","heating","medical","radiation","training","shield"}
local effect={
 "Housing determines settlement population capacity.",
 "Powered production adds food every settlement tick.",
 "Powered production adds water every settlement tick.",
 "Powered heating improves happiness.",
 "Powered medical care reduces stress.",
 "Reduces radiation exposure; powered filtration removes radiation.",
 "Training increases settlement attack power.",
 "Fortifications increase settlement defense."
}
local facilityColors={{.59,.79,.56,1},{.86,.72,.40,1},{.38,.74,.90,1},{.95,.58,.35,1},{.50,.85,.81,1},{.74,.83,.40,1},{.76,.60,.89,1},{.52,.67,.93,1}}
local function border(rect,x,y,w,h,c)
 rect(x,y,w,1,c);rect(x,y+h-1,w,1,c);rect(x,y,1,h,c);rect(x+w-1,y,1,h,c)
end
function P.panel(rect,p,x,y,w,h,active,color)
 rect(x,y,w,h,active and p.selected or p.panel,5)
 border(rect,x,y,w,h,active and (color or p.accent) or p.border)
 if color then rect(x,y,3,h,color,1) end
end
function P.icon(image,key,x,y,size)
 if image then image("icon_"..key,x,y,size) end
end
function P.portrait(image,id,seed,x,y,size)
 if image then image(string.format("portrait_%02d",((id*17+(seed or 0)%97*13)%32)+1),x,y,size) end
end
function P.role(role)return roleColors[role] or roleColors[1] end
function P.tabs(rect,txt,p,image,labels,icons,active,x,y,w)
 local cw=w/#labels
 for i,v in ipairs(labels) do
  local xx=x+(i-1)*cw;local selected=i==active
  P.panel(rect,p,xx,y,cw-6,32,selected,selected and p.accent or nil)
  if icons then P.icon(image,icons[i],xx+9,y+6,20) end
  local left=icons and 34 or 8
  txt(xx+left+(cw-left-13)/2,y+8,v,13,selected and p.accent or p.text,true,1,cw-left-17)
 end
end
function P.baseTabs(rect,txt,p,image,page)
 P.tabs(rect,txt,p,image,{"BASE","INDUSTRY","SETTLERS","UPGRADES","TERRITORY","STASH","FARM"},{"housing","power","people","up","map","stash","food"},page,90,817,1420)
end
function P.partyTabs(rect,txt,p,image,page)
 P.tabs(rect,txt,p,image,{"ROSTER","EXPEDITIONS","COMPANIONS"},{"people","recon","shield"},page,112,820,1376)
end
function P.upgradeTabs(rect,txt,p,image,clothing,mode,pack)
 local labels=clothing and {"EQUIPMENT & STORAGE","BACKPACK"} or {"WORKSHOP","GLOBAL WEAPON POWERS"}
 P.tabs(rect,txt,p,image,labels,clothing and {"shirt","pack"} or {"attack","power"},clothing and (pack and 2 or 1) or (mode==4 and 1 or 2),112,815,900)
 P.panel(rect,p,1022,815,466,32,false,nil)
 P.icon(image,"book",1034,821,20)
 txt(1265,823,not clothing and mode~=4 and "Q/E / LT RT" or "DEL / X CODEX",13,p.muted,true,1,400)
end
local function bar(rect,p,x,y,w,ratio,color)
 rect(x,y,w,6,p.dark,2);rect(x,y,w*math.clamp(ratio,0,1),6,color,2)
end
local function mini(rect,txt,p,image,x,y,w,title,val,icon,color,ratio,h)
 h=h or 84
 P.panel(rect,p,x,y,w,h,false,color)
 P.icon(image,icon,x+12,y+12,23)
 txt(x+43,y+12,title,13,p.muted,true,0,w-55)
 txt(x+12,y+40,val,24,p.text,true,0,w-24)
 if ratio then bar(rect,p,x+12,y+h-12,w-24,ratio,color) end
end
function P.summary(rect,txt,p,image,s)
 local a,d=C.strength(s);local capacity=math.min(100,s.levels[1]*10)
 mini(rect,txt,p,image,90,172,225,"SETTLERS",#s.people.." / "..capacity,"people",roleColors[1],#s.people/capacity)
 mini(rect,txt,p,image,325,172,225,"FOOD / WATER",s.food.." / "..s.water,"food",roleColors[5])
 mini(rect,txt,p,image,560,172,225,"HAPPINESS",s.happiness.."%","heart",{.48,.85,.58,1},s.happiness/100)
 mini(rect,txt,p,image,795,172,225,"STRESS / RADIATION",s.stress.."% / "..s.radiation.."%","radiation",{.88,.69,.38,1})
 mini(rect,txt,p,image,1030,172,232,"ATTACK",tostring(a),"attack",roleColors[2])
 mini(rect,txt,p,image,1272,172,238,"DEFENSE",tostring(d),"shield",roleColors[3])
end
local function heading(rect,txt,p,x,y,w,label)
 txt(x+14,y+10,label,17,p.accent,true,0,w-28)
 rect(x+12,y+37,w-24,1,p.border)
end
function P.personRow(rect,txt,p,image,x,y,w,id,seed,name,role,level,status,selected)
 local c=P.role(role)
 P.panel(rect,p,x,y,w,48,selected,c)
 P.portrait(image,id,seed,x+8,y+4,40)
 txt(x+58,y+5,name,16,p.text,true,0,w*.52-65)
 txt(x+w-12,y+5,"LV "..level,14,c,true,2,w*.38)
 txt(x+58,y+26,C.roles[role] or "",12,c,true,0,w*.48-58)
 txt(x+w-12,y+26,status or "",12,p.muted,true,2,w*.46)
end
function P.settlers(rect,txt,p,image,s,index,action,quote,caches,X)
 local green=roleColors[1];local amber=roleColors[5]
 local function binding(id,default)return X and X.bindName and X.bindName(id) or default end
 local confirm=binding("confirm","ENTER / A")
 P.panel(rect,p,90,272,795,496,false,nil);P.panel(rect,p,895,272,615,496,false,nil)
 heading(rect,txt,p,90,272,795,"SETTLERS")
 txt(853,283,"ARMAMENT",13,p.muted,true,2,215)
 local first=math.clamp(index-4,1,math.max(1,#s.people-6))
 for i=first,math.min(first+6,#s.people) do
  local a=s.people[i];local y=314+(i-first)*52;local selected=i==index;local c=P.role(a.role)
  P.panel(rect,p,104,y,767,48,selected,c)
  P.portrait(image,i,s.seed,112,y+4,40)
  txt(162,y+5,a.name or C.personName(i,s.seed),16,p.text,true,0,286)
  txt(162,y+26,C.roles[a.role],12,c,true,0,286)
  txt(510,y+15,"LV "..a.level,13,p.text,true,2,65)
  local wound=C.injured(s,i)
  local deployed=a.left>0 or wound
  local armed=a.armed
  local buttonColor=deployed and p.muted or armed and green or amber
  P.panel(rect,p,529,y+4,331,40,selected and (action or 1)==1 and not deployed and not armed,buttonColor)
  P.icon(image,deployed and "clock" or "attack",541,y+12,23)
  txt(579,y+7,wound and "RECOVERING" or deployed and "ON EXPEDITION" or armed and "ARMED" or "BUY WEAPON",15,buttonColor,true,0,263)
  txt(849,y+23,deployed and ((wound or a.left)*30).."s" or armed and "EQUIPPED" or "$"..C.settlerArmCost,12,p.text,true,2,255)
 end
 local hire=index==#s.people+1
 local full=#s.people>=C.capacity(s)
 P.panel(rect,p,104,678,767,49,hire,full and p.muted or green)
 P.icon(image,"people",117,690,24)
 txt(154,692,"HIRE SETTLER",19,full and p.muted or green,true,0,370)
 txt(850,693,full and "HOUSING FULL" or "$"..C.hirePrice(s),17,p.text,true,2,270)
 txt(108,743,math.min(index,#s.people).." / "..#s.people,13,p.muted,true)
 if hire then
  heading(rect,txt,p,895,272,615,"HIRE SETTLER")
  mini(rect,txt,p,image,910,330,285,"HOUSING",#s.people.." / "..C.capacity(s),"housing",green,nil,79)
  mini(rect,txt,p,image,1205,330,290,"COST","$"..C.hirePrice(s),"people",amber,nil,79)
  local account=X and X.paymentLabel and X.paymentLabel() or "Wallet"
  txt(925,435,account,18,p.text,true,0,555)
  txt(925,475,full and "HOUSING FULL" or "New settler starts at level 1.",16,p.muted,true,0,555)
  P.panel(rect,p,910,518,585,64,not full,full and p.muted or green)
  txt(925,538,full and "Upgrade housing to recruit." or quote and quote.kind=="hire" and quote.index==index and quote.seed==s.seed and quote.price==C.hirePrice(s) and quote.account==account and "CONFIRM PURCHASE" or "HIRE SETTLER",18,full and p.muted or green,true,0,555)
  txt(925,602,confirm,14,p.accent,true)
  txt(90,789,"UP/DOWN SETTLER  |  LEFT/RIGHT ACTION  |  CONFIRM SELECT",14,p.muted,true,0,1420)
  return
 end
 local a=s.people[index];if not a then return end
 local wound=C.injured(s,index)
 local col=P.role(a.role)
 P.portrait(image,index,s.seed,913,290,110)
 txt(1039,298,a.name or C.personName(index,s.seed),25,p.text,true,0,451)
 P.icon(image,roleIcons[a.role],1039,342,25);txt(1073,346,C.roles[a.role],17,col,true,0,416)
 txt(1039,378,"LV "..a.level.." / 1000",15,p.accent,true,0,430)
 bar(rect,p,1039,402,451,a.level/1000,col)
 mini(rect,txt,p,image,910,423,285,"EQUIPMENT",a.armed and "ARMED" or "UNARMED","attack",a.armed and green or amber,nil,79)
 mini(rect,txt,p,image,1205,423,290,"ASSIGNMENT",wound and "RECOVERING" or a.left>0 and "EXPEDITION / "..(a.left*30).."s" or "AT SETTLEMENT","clock",col,nil,79)
 local actions=C.settlerActions(a,wound);local selected=math.clamp(action or 1,1,math.max(1,#actions))
 local step,cost=C.settlerTraining(a)
 local labels={buy="BUY WEAPON",cache="USE AMMO CACHE",role="CHANGE ROLE",train="TRAIN SETTLER"}
 local values={buy="$"..C.settlerArmCost,cache=(caches or 0).." / 1",role=C.roles[a.role],train="+"..step.." / $"..cost}
 local icons={buy="attack",cache="pack",role="people",train="up"}
 if #actions>0 then
  local w=585/#actions
  for i,k in ipairs(actions) do
   local xx=910+(i-1)*w;local color=k=="buy" and amber or k=="cache" and ((caches or 0)>0 and green or p.muted) or col
   P.panel(rect,p,xx,518,w-6,62,i==selected,color)
   P.icon(image,icons[k],xx+9,528,21)
   txt(xx+37,526,labels[k],14,color,true,0,w-47)
   txt(xx+12,551,values[k],14,p.text,true,0,w-24)
  end
  local k=actions[selected]
  local account=X and X.paymentLabel and X.paymentLabel() or "Wallet"
  local pending=quote and quote.kind==k and quote.index==index and quote.seed==s.seed and quote.account==account and (k=="buy" or k=="train" and quote.level==a.level)
  local msg=pending and "Press confirm again to purchase." or k=="buy" and ("Buy a weapon kit with "..account..".") or k=="cache" and ((caches or 0)>0 and "Use one mixed ammo cache." or "No mixed ammo caches in backpack.") or k=="role" and "Confirm to cycle the settler role." or "Training raises the settler level."
  P.panel(rect,p,910,589,585,61,pending,pending and amber or col)
  txt(925,599,msg,16,pending and amber or p.text,true,0,555)
  txt(925,622,confirm,13,p.accent,true,0,164);txt(1102,622,pending and "CONFIRM PURCHASE" or labels[k],13,p.accent,true,0,378)
  txt(925,664,C.farm.load(s,index)>0 and ("Farm plots assigned: "..C.farm.load(s,index)) or "Armed settlers increase attack and defense.",15,p.muted,false,0,555)
 else
  P.panel(rect,p,910,518,585,132,false,p.muted)
  txt(925,537,wound and "RECOVERING" or "ARMAMENT UNAVAILABLE ON EXPEDITION",17,p.muted,true,0,555)
  txt(925,570,wound and ((wound*30).."s") or "Return to settlement before arming.",15,p.text,false,0,555)
 end
 txt(925,701,binding("context","RMB / Y"),14,p.text,true,0,164);txt(1102,701,"RENAME",14,p.text,true,0,378)
 txt(925,726,binding("remove","DELETE / X"),14,p.text,true,0,164);txt(1102,726,"DISPATCH",14,p.text,true,0,378)
 txt(90,789,"UP/DOWN SETTLER  |  LEFT/RIGHT ACTION  |  CONFIRM SELECT",14,p.muted,true,0,1420)
end
function P.facilities(rect,txt,p,image,s,index)
 P.panel(rect,p,90,272,962,496,false,nil);P.panel(rect,p,1062,272,448,496,false,nil)
 heading(rect,txt,p,90,272,962,"UPGRADES")
 for i,a in ipairs(C.facilities) do
  local level=s.levels[i];local y=314+(i-1)*54;local col=facilityColors[i]
  P.panel(rect,p,104,y,934,49,i==index,col)
  P.icon(image,facilities[i],117,y+10,29)
  txt(159,y+6,a[1],17,p.text,true,0,410)
  bar(rect,p,159,y+32,350,level/10,col)
  txt(693,y+9,"LV "..level.." / 10",15,col,true,2,180)
  txt(1020,y+9,level<10 and "$"..a[2]*(level+1)^2 or "MAX",17,p.accent,true,2,280)
 end
 local a=C.facilities[index];if not a then return end
 local level=s.levels[index];local col=facilityColors[index]
 P.icon(image,facilities[index],1080,290,52)
 txt(1144,292,a[1],21,col,true,0,340)
 txt(1144,324,"LV "..level.." / 10",16,p.text,true,0,340)
 bar(rect,p,1080,361,412,level/10,col)
 P.panel(rect,p,1080,385,412,72,false,nil)
 txt(1094,397,effect[index],15,p.text,true,0,384)
 txt(1094,426,level<10 and "NEXT $"..a[2]*(level+1)^2 or "MAX LEVEL",17,p.accent,true,0,384)
 heading(rect,txt,p,1062,473,448,"SETTLEMENT SUPPORT")
 txt(1080,519,"Housing capacity: "..math.min(100,s.levels[1]*10),16,p.text,true,0,412)
 txt(1080,550,"Left: deliver up to 10 rations",15,p.text,true,0,412)
 txt(1080,579,"Right: deliver up to 10 water",15,p.text,true,0,412)
 txt(1080,608,"Context: rename settlement",15,p.text,true,0,412)
 txt(1080,637,"Confirm twice: upgrade",15,p.accent,true,0,412)
 txt(1080,666,"Production uses base power.",14,p.muted,false,0,412)
end
function P.upgradeFooter(X,rect,txt,p,clothing,mode,picker,n)
 local row=X.upgradeRows and X.upgradeRows[X.upgradeIndex]
 local hint=clothing and (picker and picker.selecting and "UP/DOWN BROWSE | ENTER/A SELECT | RMB/Y RETURN" or row and (row.kind=="armor" or row.kind=="helmet") and "LEFT / RIGHT ±1  |  PGUP / PGDN ±50  |  RMB / Y GARMENT" or "UP/DOWN SLOT | LEFT/RIGHT RANK | RMB/Y GARMENT | ENTER/A FLIGHT/PACK") or mode==4 and (X.upgradePicker and X.upgradePicker.selecting and "UP/DOWN BROWSE | ENTER/A SELECT | RMB/Y RETURN  |  Q / E OR LT / RT PERKS" or "UP / DOWN STAT  |  LEFT / RIGHT RANK  |  PGUP / PGDN ±50 LEVEL  |  DEL / X CODEX") or "UP / DOWN SELECT  |  LEFT / RIGHT RANK  |  ENTER / A TOGGLE  |  Q / E OR LT / RT WORKSHOP"
 txt(800,787,hint,15,p.muted,true,1,1356)
 P.upgradeTabs(rect,txt,p,X.polishImage,clothing,mode,clothing and X.upgradeIndex==n)
 txt(800,851,"Q/E / LT RT",12,p.muted,true,1,1356)
end
function P.rowWindow(n,index,limit)
 local first=math.clamp(index-math.floor(limit/2),1,math.max(1,n-limit+1))
 return first,math.min(n,first+limit-1)
end
return P

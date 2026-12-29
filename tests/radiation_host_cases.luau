do
 local R,S,Screen=mod("fieldkit_radiation"),mod("fieldkit_settings"),mod("fieldkit_screen")
 local cfg=S.defaults();expect(cfg.radiation==false and cfg.radDust and cfg.radSevere and cfg.radNpcDamage and cfg.radNpcRadius==55 and cfg.radIntensity==1,"radiation opt-in defaults")
 cfg.radSevere=false
 local p=B.new();local hp=200;local g={equipped={},owned={}};local o={}
 local indoors,env,weather=false,true,false
 local writes,sets,clears,strains,commits=0,0,0,0,0;local save=true
 local function call(name,sig,...)
  if name=="INTERIOR::GET_INTERIOR_FROM_ENTITY" then return env,0
  elseif name=="INTERIOR::IS_VALID_INTERIOR" then return env,indoors
  elseif name=="MISC::_IS_WEATHER_TYPE_OVERRIDDEN" then return true,weather
  elseif name=="MISC::SET_WEATHER_TYPE" then weather=true;sets+=1;return true
  elseif name=="MISC::CLEAR_OVERRIDE_WEATHER" then weather=false;clears+=1;return true
  elseif name=="MISC::CLEAR_WEATHER_TYPE_PERSIST" then return true
  elseif name=="ENTITY::GET_ENTITY_HEALTH" then return true,hp
  elseif name=="ENTITY::GET_ENTITY_MAX_HEALTH" then return true,200
  elseif name=="ENTITY::SET_ENTITY_HEALTH" then local _,target=...;hp=target;writes+=1;return true end
  return false
 end
 local r=R.new({joaat=function(v)expect(v=="fog","supported weather hash");return 123 end},B,call,{get=function()return p end,commit=function(n)if not save then return false end;p=assert(B.decode(B.encode(n)));commits+=1;return true end,gear=function()return g end,outbreak=function()return o end,notice=function()end,strain=function(_,a,b)expect(b<a,"verified strain");strains+=1 end})
 local function tick(n,allowed,gameplay)for j=1,n do r:tick(.25,1,allowed~=false,gameplay~=false,cfg,1) end end
 cfg.enabled=true;cfg.backpack=true;cfg.clothing=true
 tick(20);expect(hp==200 and sets==0 and not r.active,"disabled mode inert")
 cfg.radiation=true;tick(20)
 expect(p.radiation.dose==250 and hp<200 and sets==1 and strains==1 and o.radiationWeather,"outdoor dose, health, atmosphere and strain")
 local m=R.masks[2];g.owned[m.id]=true;g.equipped.facemask=m.id
 local oldHP=hp;tick(20);expect(R.remaining(p,m)==355 and p.radiation.dose==250 and hp==oldHP,"respirator blocks dose/HP; filter drains")
 tick(4);tick(20,true,false);tick(16);expect(R.remaining(p,m)==350,"paused menu freezes but doesn't erase elapsed exposure")
 p.radiation.filters[m.index]=2;tick(20)
 expect(R.remaining(p,m)==0 and p.radiation.dose==400 and hp<oldHP,"partial exhaustion causes partial exposure")
 expect(B.add(p,"supply","rad_filter",1) and B.add(p,"supply","rad_pill",1),"registered supplies")
 local n=assert(R.treat(p,B,"rad_filter",m));expect(R.remaining(n,m)==360 and n.supplies.rad_filter==0 and not R.treat(n,B,"rad_filter",m),"replacement consumes one, no duplicate")
 n=assert(R.treat(n,B,"rad_pill",m));expect(n.radiation.dose==0 and n.supplies.rad_pill==0,"anti-rad removes up to 35 points")
 expect(not B.decode(B.encode(n).."\nRD,1") and not B.decode(B.encode(n).."\nRF,1,9999"),"reject invalid radiation save fields")
 p=n;indoors=true;tick(24);local dose=p.radiation.dose;oldHP=hp;tick(20);expect(p.radiation.dose==dose and hp==oldHP,"verified shelter")
 env=false;tick(24);expect(p.radiation.dose==dose and hp==oldHP,"unknown interior fail closed")
 env=true;indoors=false;g.equipped.facemask=nil;save=false;tick(24);expect(p.radiation.dose==dose and hp==oldHP,"save refusal doesn't damage player")
 tick(1,false);expect(clears==1 and not o.radiationWeather and not r.active,"mission suspend releases own weather")
 weather=true;save=true;tick(20);expect(sets==1,"external weather respected");cfg.radiation=false;tick(1);expect(clears==1,"external weather not cleared")
 local base=B.new();expect(R.state(assert(B.decode(B.encode(base)))).dose==0,"legacy save zero dose")
 print("PASS radiation: opt-in, outdoors/shelter/unknown probes, filter depletion and partial protection, medication, save migration/validation, pause, failure and weather ownership")
 local loaded={5,9};local lookup={hurricane=5,smog=9,thunder=3,fog=4}
 local h={native={resolve=function()return true end},joaat=function(n)return lookup[n] or 100 end}
 local selected,clearN
 local w=R.new(h,B,function(name,sig,value)
  if name=="VISE::_WEATHER_TYPE_COUNT" then expect(sig=="->i32","weather count ABI");return true,#loaded end
  if name=="VISE::_WEATHER_TYPE_AT" then expect(sig=="i32->u32","weather index ABI");return true,loaded[value+1] end
  if name=="MISC::_IS_WEATHER_TYPE_OVERRIDDEN" then return true,false end
  if name=="MISC::SET_WEATHER_TYPE" then selected=value;return true end
  if name=="MISC::CLEAR_OVERRIDE_WEATHER" then clearN=(clearN or 0)+1;return true end
  if name=="MISC::CLEAR_WEATHER_TYPE_PERSIST" then return true end
  return false
 end,{outbreak=function()return {}end,get=function()return B.new()end,gear=function()return {owned={},equipped={}}end})
 local cs=S.defaults();w:weather(cs);expect(selected==5 and w.weatherName=="hurricane","prefer loaded severe weather")
 cs.radSevere=false;w:weather(cs);expect(selected==9 and clearN==1,"live change releases and selects actual loaded haze")
 cs.radDust=false;w:weather(cs);expect(clearN==2,"weather toggle releases")
 loaded={};expect(w:weatherChoice(true)=="thunder" and w:weatherChoice(false)=="fog","binary verified fallback weather hashes")
 w.active=true;cs.radHUD=false;w:hud(function()error("disabled HUD or fake weather overlay")end,function()error("disabled HUD")end,{},cs)
 cs.radHUD=true;local rectangles=0;w:hud(function(x,y,width,height)rectangles+=1;expect(width<400 and height<100,"no fullscreen overlay")end,function()end,{dark={},warning={},muted={}},cs)
 expect(rectangles>=1,"small radiation HUD remains")
 print("PASS VISE 1.2 native loaded-weather selection, severe toggle, binary-verified fallback and no fake fullscreen overlay")
 local colors={}
 for lang=1,9 do
  cfg.language=lang;local entries={};local screen=Screen.new();screen:open("character",false,cfg)
  Screen.header({Screen=Screen,screen=screen},cfg,function(x,y,w,h,c)if y==16 then entries[#entries+1]={x=x,w=w} end end,function(x,y,label,size,c)
   if y==30 then
    local e=entries[#entries];expect(math.abs(x-(e.x+e.w/2))<.01 and S.labelWidth(label,lang,size)<=e.w-7.99,"tab label fits "..label)
    if lang==1 then colors[table.concat(c,",")]=true end
   end
  end,{dark={0,0,0,1},accent={1,1,1,1},selected={.1,.1,.1,1},card={.1,.1,.1,1},text={1,1,1,1},muted={.5,.5,.5,1}})
  expect(#entries==20 and entries[#entries].x+entries[#entries].w<=1438,"20 tabs inside header")
 end
 local count=0;for _ in pairs(colors) do count+=1 end;expect(count>=16,"individual tab colors")
 print("PASS localized header: 20 tabs, nine language width budgets and unique category colors")
end

;(function()
 local B,A,S=mod("fieldkit_backpack"),mod("fieldkit_addons"),mod("fieldkit_settings")
 local registry=mod("fieldkit_addons_registry")
 local state={};local callbacks={};local events={};local refuse=false;local saveFail=false;local closed=false;local p=B.new()
 p.supplies.bandage=8;p.supplies.water=6
 local fakeHost={storage={get=function()return state.saved end,set=function(k,v)if saveFail then return false end;state.saved=v;return true end},events={
 on=function(k,f)callbacks[k]=f;return 1 end,
 emit=function(k,v)events[#events+1]={k,v};return 1 end}}
 local cb={get=function()return p end,eligible=function()return not refuse end,ready=function()return not refuse end,commit=function(n)if saveFail then return false end;p=n;return true end,notice=function()end,close=function()closed=true end}
 local r=A.new(fakeHost,B,cb,registry)
 local listener=table.clone(callbacks)
 local pressed;local X={pauseIndex=1,pauseFirst=1,bind=function(k)return k==pressed end}
 local function hit(k,i)if i then X.pauseIndex=i end;pressed=k;r:input(X,1);pressed=nil end
 local palette={selected={.1,.2,.1,1},card={.1,.1,.1,1},accent={.6,.8,.4,1},muted={.5,.5,.5,1},text={.9,.9,.9,1}}
 local function expectSwitch(i,on,neutral,lang)
  X.pauseIndex=i;X.pauseFirst=1;local labels,knobs={},0
  local rows=r:rows(lang or 1);S.scroll(X,#rows)
  local y=246+(i-X.pauseFirst)*57
  r:draw(X,lang or 1,function(x,yy,t,size,c)if yy>=y and yy<y+51 then labels[t]=c end end,
   function(x,yy,w,h,c)
    if yy==y+19 and w==12 and h==12 then
     knobs+=1
     assert(on~=nil and c==S.Toggle.color(on) and x==(on and 1428 or 1406),"shared toggle knob/position")
    end
   end,palette)
  if on~=nil then assert(knobs==1 and labels[on and "ON" or "OFF"]==S.Toggle.color(on),"shared red/green toggle label")
  else assert(knobs==0 and labels[neutral]==palette.text and not labels.ON and not labels.OFF,"non-toggle status remains neutral") end
 end

 assert(not r.master and #r.localList==1 and not r:active(registry[1]))
 expectSwitch(1,false);expectSwitch(2,false)
 hit("confirm",2);assert(not r:active(registry[1]))
 saveFail=true;hit("confirm",1);assert(not r.master);expectSwitch(1,false);saveFail=false
 hit("confirm",1);assert(r.master);expectSwitch(1,true);expectSwitch(2,false)
 hit("confirm",2);assert(r:active(registry[1]));expectSwitch(2,true)
 for lang=1,9 do expectSwitch(1,true,nil,lang);expectSwitch(2,true,nil,lang) end
 expectSwitch(3,nil,"CRAFT")
 assert(A.new(fakeHost,B,cb,registry):active(registry[1]))
 assert(#r:rows(1)>=5 and r:rows(1)[3].kind=="recipe")
 local before=B.encode(p);hit("confirm",3);assert(B.encode(p)==before and r.quote)
 hit("confirm",3);assert(r.job and B.encode(p)==before);r:execute();assert(p.supplies.bandage==5 and p.supplies.water==5 and p.supplies.medkit==2)
 hit("confirm",3);saveFail=true;local old=B.encode(p);hit("confirm",3);r:execute();assert(B.encode(p)==old);saveFail=false
 hit("confirm",3);r:reset();hit("confirm",3);assert(B.encode(p)==old and r.quote)
 refuse=true;hit("confirm",3);assert(B.encode(p)==old and not r.quote);refuse=false
 hit("confirm",2);assert(not r:active(registry[1]))
 hit("confirm",2);assert(r:active(registry[1]));hit("confirm",1);assert(not r:active(registry[1]))
 local invalid=table.clone(registry[1]);invalid.version="bad";assert(not A.validate(invalid,B))
 assert(A.new(fakeHost,B,cb,{invalid}).rejected==1)
 local rcp=registry[1].recipes[1];local full=B.copy(p);full.supplies.medkit=B.byId.medkit.max;assert(not A.craft(B,full,rcp));assert(full.supplies.bandage==5)
 -- No discovery-driven inventory mutations or unsolicited control.
 local intact=B.encode(p)
 listener["fieldkit.addons.v1.response"]({kind="announce",api=1,token="bad",id="bad",name="Fake",version="1.0.0",enabled=true,capability="toggle"})
 assert(not next(r.remote))
 r:refresh();local token=r.scan
 local function announce(id,name,value)
  listener["fieldkit.addons.v1.response"]({kind="announce",api=1,token=token,id=id,name=name,version="1.0.0",enabled=value,capability="toggle"})
 end
 announce("external.mod","Cooperative Example",false)
 listener["vise.ui_kit.mods"]({kind="add",owner="table: 0xabcdef",name="Example menu"})
 assert(r.remote["external.mod"] and next(r.external))
 local function find(kind)for i,row in ipairs(r:rows(1)) do if row.kind==kind then return i end end end
 expectSwitch(find("remote"),false);expectSwitch(find("external"),nil,"OPEN MENU");expectSwitch(find("refresh"),nil,"REFRESH")
 hit("confirm",find("remote"));assert(r.quote and not r.pending);expectSwitch(find("remote"),nil,"CONFIRM AGAIN")
 hit("confirm",find("remote"));assert(r.pending and not r.remote["external.mod"].enabled);expectSwitch(find("remote"),nil,"AWAITING ACK")
 local q=r.pending
 listener["fieldkit.addons.v1.response"]({api=1,token=token,kind="ack",id=q.id,nonce="wrong",accepted=true,enabled=true});assert(r.pending)
 listener["fieldkit.addons.v1.response"]({api=1,token=token,kind="ack",id=q.id,nonce=q.nonce,accepted=true,enabled=true});assert(not r.pending and r.remote[q.id].enabled)
 expectSwitch(find("remote"),true)
 hit("confirm",find("remote"));hit("confirm",find("remote"));local denied=r.pending
 listener["fieldkit.addons.v1.response"]({api=1,token=token,kind="ack",id=denied.id,nonce=denied.nonce,accepted=false,enabled=true});assert(not r.pending and r.remote[denied.id].enabled);expectSwitch(find("remote"),nil,"CONTROL REFUSED")
 announce("conflict","First",false);announce("conflict","Second",false);assert(r.remote.conflict.conflict);expectSwitch(find("remote"),nil,"ID CONFLICT")
 for i=1,30 do announce("test"..i,"Name",false) end
 local count=0;for _ in pairs(r.remote) do count+=1 end;assert(count==8)
 hit("confirm",find("external"));assert(closed and events[#events][1]=="vise.ui_kit.mods" and events[#events][2].kind=="open")
 assert(B.encode(p)==intact)
 print("PASS 2.0.1 shared add-on toggles: green right/red left, eight locales, persisted state, failed save, pending/confirmation/refusal/conflict and action rows")
 print("PASS 2.0 add-on runtime: default-off, persistence/refusal, exact confirmed recipe, no mutation on failure, bounded discovery, spoof/stale receipt rejection, conflict isolation and external UI handoff")
end)()
;(function()
 local X,cfg
 for i=1,200 do local n,v=debug.getupvalue(tickfn,i);if n=="X" then X=v elseif n=="cfg" then cfg=v end;if not n then break end end
 local B,S=mod("fieldkit_backpack"),mod("fieldkit_settings")
 assert(X.addons and #S.pages==15);cfg.language=1
 assert(X.activateMenu("settings",false));X.pausePage=1;X.pauseIndex=1;for i=1,4 do step() end
 step("Q");step("Q");step();assert(X.pausePage==14 and has("ADD-ONS") and has("Supply Workshop"))
 step("ESCAPE");step();local p=B.copy(X.builder.api.get());p.supplies.bandage=8;p.supplies.water=8;p.supplies.medkit=1;assert(X.builder.api.commit(p))
 assert(X.activateMenu("settings",false));X.pausePage=14;X.pauseIndex=1;X.pauseFirst=1;for i=1,4 do step() end
 step(nil,"A");step();assert(X.addons.master)
 step(nil,"DPAD_DOWN");step();step(nil,"A");step();assert(X.addons:active(X.addons.localList[1]))
 step(nil,"DPAD_DOWN");step();local start=X.builder.api.get().supplies.medkit or 0
 step(nil,"A");step();assert(X.addons.quote and (X.builder.api.get().supplies.medkit or 0)==start)
 step(nil,"A");assert(X.addons.job and (X.builder.api.get().supplies.medkit or 0)==start);step();assert(not X.addons.job and (X.builder.api.get().supplies.medkit or 0)==start+1)
 assert(X.activateMenu("settings",false));X.pausePage=14;X.pauseIndex=3;X.pauseFirst=1;for i=1,4 do step() end
 step(nil,"A");step();assert(X.addons.quote)
 step("ESCAPE");step();assert(not X.addons.quote)
 assert(X.activateMenu("settings",false));X.pausePage=14;X.pauseIndex=1;X.pauseFirst=1;for i=1,4 do step() end
 local samples={"ADD-ONS","Enable local add-ons","Discover participating mods","External VISE menu; settings remain owned by that mod.","Add-on recipe completed","AWAITING ACK"}
 for lang=2,9 do
  for _,raw in ipairs(samples) do
   local t=S.translate(raw,lang);assert(t~=raw or lang==3 and raw=="ADD-ONS")
   if t:find("[\128-\255]") then local count=0;assert(S.drawLocalized({draw_image=function()return false end,draw_rect=function()count+=1 end},lang,0,0,t,14,{1,1,1,1},0));assert(count>0) end
  end
 end
 for lang=1,9 do
  cfg.language=lang
  for _,v in ipairs({{1280,720},{1920,1080},{3440,1440}}) do
   viewportW,viewportH=v[1],v[2];drawOps={};captureDraws=true;step();captureDraws=false
   assert(X.screen.tab=="settings" and X.pausePage==14)
   for _,o in ipairs(drawOps) do if o[1]=="R" then assert(o[2]>=-1 and o[3]>=-1 and o[2]+o[4]<=viewportW+1 and o[3]+o[5]<=viewportH+1,"addon draw out of bounds") end end
  end
 end
 cfg.language=1;viewportW,viewportH=1920,1080
 if CAPTURE_PREVIEW then
  X.addons:refresh()
  local token=X.addons.scan
  eventCallbacks["fieldkit.addons.v1.response"]({kind="announce",api=1,token=token,id="cooperative_example",name="Cooperative FieldKit Example",version="1.0.0",capability="toggle",enabled=false})
  eventCallbacks["vise.ui_kit.mods"]({kind="add",owner="table: 0xabc",name="Example external mod"})
  viewportW,viewportH=1600,900;X.pauseIndex=3;drawOps={};captureDraws=true;step();captureDraws=false
  for _,op in ipairs(drawOps) do local f={};for j,v in ipairs(op) do f[j]=tostring(v):gsub("|","¦"):gsub("\n"," ") end;print("ADDONS_PREVIEW|"..table.concat(f,"|")) end
  cfg.language=9;drawOps={};captureDraws=true;step();captureDraws=false
  local rasters=0
  for _,op in ipairs(drawOps) do
   if op[1]=="I" and op[2]:find("locale_ko_",1,true) then rasters+=1 end
   local f={};for j,v in ipairs(op) do f[j]=tostring(v):gsub("|","¦"):gsub("\n"," ") end;print("KOREAN_PREVIEW|"..table.concat(f,"|"))
  end
  assert(rasters>=20,"Korean raster path in actual Add-ons menu")
  cfg.language=1;viewportW,viewportH=1920,1080
 end
 step("ESCAPE");step()
 print("PASS 2.0 actual Add-ons UI: 14th settings tab, controller activation, exact recipe confirmation, close cancellation, 27 locale/viewport combinations and bitmap fallback")
end)()

;(function()
 local S=mod("fieldkit_settings");local K=mod("fieldkit_ko")
 assert(S.defaults({language=9}).language==9 and S.badge("language",9)=="한국어")
 for i=1,8 do assert(S.defaults({language=i}).language==i) end
 local n=0
 for key,value in pairs(K) do
  assert(S.translate(key,9)==value,key)
  if value:find("[\128-\255]") and not value:find("{%d+}") then
   local count=0
   assert(S.drawLocalized({draw_image=function()return false end,draw_rect=function()count+=1 end},9,0,0,value,16,{1,1,1,1},0),"Korean glyph fallback: "..key)
   assert(count>0)
   local size=S.fitLabel(key,9,18,180);assert(size>0 and S.labelWidth(key,9,size)<=180.001,key)
  end
  n+=1
 end
 assert(n>=1800,n)
 local cases={{"Farm plots assigned: 12","배정된 농장 구획: 12"},{"Farm plot purchased for $450 via BUCK ME","BUCK ME에서 $450에 농장 구획 구매 완료"},{"Breed: 4 food / 2 water","번식: 식량 4 / 물 2"},{"Confirm upgrade Housing","주거 강화 확인"},{"Population 23  |  Defense 42","인구 23 | 방어력 42"}}
 for _,c in ipairs(cases) do assert(S.translate(c[1],9)==c[2],c[1]..": "..S.translate(c[1],9)) end
 assert(S.safeFallback("Settings","설정",9)=="Settings")
 print("PASS 2.1 Korean dictionary: "..n.." entries, dynamic number preservation, glyph-independent rendering, width fitting and nine persisted language IDs")
end)()

;(function()
 local B,C,A,F=mod("fieldkit_backpack"),mod("fieldkit_colony"),mod("fieldkit_addons"),mod("fieldkit_farm")
 local base=mod("fieldkit_addons_registry")[1];local sample=table.clone(base)
 local recipe=table.clone(base.recipes[1]);sample=table.clone(base);sample.recipes={recipe}
 recipe.destination="farm";recipe.inputs={{"water",2}};recipe.output={"farm_water",1}
 assert(A.validate(sample,B))
 local p=B.new();p.colony=C.newColony(100);p.supplies.water=12
 local n=assert(A.craft(B,p,recipe,5));assert(n.supplies.water==2 and F.stock(n.colony).items[3]==5 and p.supplies.water==12 and not p.colony.farmStock)
 assert(not A.craft(B,p,recipe,6));assert(not A.craft(B,B.new(),recipe,1))
 local full=B.copy(p);F.ensure(full.colony).items[3]=100000;assert(not A.craft(B,full,recipe,1) and full.supplies.water==12)
 local bad=table.clone(recipe);bad.output={"food",2};sample.recipes={bad};assert(not A.validate(sample,B) and not A.craft(B,p,bad,1))
 local delivery=table.clone(recipe);delivery.destination="settlement";delivery.output={"water",1};sample.recipes={delivery}
 assert(A.validate(sample,B));n=assert(A.craft(B,p,delivery,2));assert(n.colony.water==32 and n.supplies.water==8 and B.decode(B.encode(n)))
 local old=base.recipes[1];p.supplies.bandage=8;local out=assert(A.craft(B,p,old,2));assert(out.supplies.bandage==2 and (out.supplies.medkit or 0)==(p.supplies.medkit or 0)+2)
 print("PASS 2.2.0 add-on destinations: strict allowlist, batch cap, no missing colony grant, exact all-or-none delivery, full farm refusal, legacy recipe compatibility, persistent stock")
end)()

;(function()
 local X,cfg
 for i=1,200 do local n,v=debug.getupvalue(tickfn,i);if n=="X" then X=v elseif n=="cfg" then cfg=v end;if not n then break end end
 local B=mod("fieldkit_backpack")
 cfg.language=1
 if X.screen.tab then step("ESCAPE");step() end
 local p=B.copy(X.builder.api.get());p.supplies.bandage=8;p.supplies.water=8;p.supplies.medkit=1;assert(X.builder.api.commit(p))
 assert(X.activateMenu("settings",false));X.pausePage=14;X.pauseFirst=1;X.pauseIndex=1;for i=1,4 do step() end
 if not X.addons.master then step(nil,"A");step() end
 X.pauseIndex=2;if not X.addons:active(X.addons.localList[1]) then step(nil,"A");step() end
 X.pauseIndex=3;step(nil,"DPAD_RIGHT");step();assert(X.addons.batch==2 and has("CRAFT x2"))
 step(nil,"A");step();assert(X.addons.quote.batch==2 and X.builder.api.get().supplies.medkit==1)
 step(nil,"A");step();assert(X.builder.api.get().supplies.medkit==3 and X.builder.api.get().supplies.bandage==2)
 print("PASS 2.2.0 actual Add-ons batch controller input and exact confirmed transaction")
end)()

;(function()
 local B,A=mod("fieldkit_backpack"),mod("fieldkit_addons")
 local base=mod("fieldkit_addons_registry")[1]
 local p=B.new();p.supplies.bandage=8;p.supplies.water=8;p.supplies.medkit=1
 local recipe=table.clone(base.recipes[1])
 assert(not A.craft(B,p,recipe,false),"false batch rejected")
 recipe.destination=false;assert(not A.craft(B,p,recipe,1),"false destination rejected")
 local a=table.clone(base);a.name=table.clone(base.name);a.name[1]=string.char(255)
 assert(not A.validate(a,B));a.name=table.clone(base.name);a.name.extra="bad";assert(not A.validate(a,B))
 a=table.clone(base);a.native="no";assert(not A.validate(a,B))
 a=table.clone(base);a.recipes={table.clone(base.recipes[1])};a.recipes[1].native="no";assert(not A.validate(a,B))
 local saved={master=true,enabled={[base.id]=base.fingerprint}};local notice,commits
 local host={storage={get=function()return saved end,set=function()return true end}}
 local cb={get=function()return p end,eligible=function()return true end,ready=function()return true end,commit=function()commits+=1;return true end,notice=function(v)notice=v end,close=function()end}
 local dup=A.new(host,B,cb,{base,base})
 assert(#dup.localList==0 and dup.rejected==2 and next(dup.enabled)==nil)
 local mgr=A.new(host,B,cb,{base})
 assert(#mgr.localList==1 and mgr:active(base))
 -- A data/coder exception during execution must not leak out of the add-on
 -- action, retry or mutate the current character.
 local encode=B.encode;B.encode=function()error("mock encode failure") end
 mgr.job={a=base,pack=p,recipe=base.recipes[1],batch=1};commits=0
 local ok=pcall(function()mgr:execute()end);B.encode=encode
 assert(ok and commits==0 and not mgr.job and notice=="Recipe ingredients or capacity unavailable" and p.supplies.medkit==1)
 print("PASS 2.2.1 malformed add-on fields, invalid UTF-8, sparse metadata, false destination/batch, all duplicate IDs quarantined and injected craft error isolated")
end)()

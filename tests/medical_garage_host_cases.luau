do
    local M=mod("fieldkit_medical")
    local p=B.new()
    local prior=B.encode(p):gsub("\nS,tourniquet,0","");local migrated=assert(B.decode(prior));expect(migrated.supplies.tourniquet==0,"legacy pack without tourniquet loads")
    expect(B.byId.splint and B.byId.tourniquet and B.byId.bandage and B.byId.medkit,"all trauma supplies in shared shop registry")
    p.supplies.tourniquet=2;p.supplies.splint=2;p.supplies.bandage=2;p.supplies.medkit=2
    p=assert(M.damage(p,B,.05,2,true,true));expect(p.injuries[2].hp==68 and p.injuries[2].bleed==1,"scaled torso injury and light bleed")
    p=assert(M.damage(p,B,.35,6,true,true));expect(p.injuries[6].hp==0 and p.injuries[6].bleed==2 and p.injuries[6].fracture,"severe leg loss/bleed/fracture")
    expect(M.penalties(p)>=.35,"lost limb worsens mobility")
    local round=assert(B.decode(B.encode(p)));expect(round.injuries[6].hp==0 and round.injuries[6].fracture,"regional state persists")
    local n,total=M.deteriorate(round,B);expect(total==3 and n.injuries[2].hp==67 and n.injuries[6].hp==0,"all bleeding regions deteriorate")
    expect(not M.treatment(n,B,6,"bandage") and not M.treatment(n,B,6,"splint"),"heavy limb needs tourniquet; lost limb requires heal all")
    n=assert(M.treatment(n,B,6,"tourniquet"));expect(n.supplies.tourniquet==1 and n.injuries[6].bleed==0,"tourniquet consumes one")
    n=assert(M.treatment(n,B,2,"bandage"));expect(n.supplies.bandage==1 and n.injuries[2].bleed==0,"bandage consumes one")
    n=assert(M.treatment(n,B,1,"medkit"));expect(n.supplies.medkit==1 and n.injuries[6].hp==65 and n.injuries[2].hp==80 and n.injuries[6].fracture,"one medical kit heals all regions; fracture remains")
    n=assert(M.treatment(n,B,6,"splint"));expect(n.supplies.splint==1 and not n.injuries[6].fracture and M.penalties(n)==0,"splint removes fracture; full mobility restored")
    expect(not M.treatment(n,B,1,"medkit") and not M.treatment(n,B,6,"splint"),"no duplicate treatment")
    expect(not B.decode(B.encode(n).."\nTR,6,66,0,0"),"invalid injury save refused")
    local cfg=mod("fieldkit_settings").defaults(nil)
    expect(not cfg.trauma and not cfg.traumaHUD and cfg.traumaBleeding and cfg.traumaFractures,"medical and HUD opt-in")
    cfg.trauma=true
    local hp=200;local blocked=false;local writes=0;local num=0
    local ped=string.rep("P",16)
    local api={B=B,get=function() return n end,commit=function(v) if blocked then return false end;n=v;writes=writes+1;return true end}
    local function call(name,sig,...)
      if name=="ENTITY::GET_ENTITY_HEALTH" then return true,hp end
      if name=="ENTITY::GET_ENTITY_MAX_HEALTH" then return true,200 end
      if name=="ENTITY::SET_ENTITY_HEALTH" then local _,v=...;hp=v;num=num+1;return true end
      error("unexpected medical native "..name)
    end
    local med=M.new(call,function()end,api,cfg)
    med:tick(.25,ped,true);hp=170;med:tick(.25,ped,true)
    local wounds=0;for _,v in pairs(n.injuries) do if v.bleed>0 then wounds=wounds+1 end end
    expect(wounds==1,"observed damage creates one randomized wound")
    local before=hp;for i=1,20 do med:tick(.25,ped,true) end
    expect(hp<before and num==1,"bleeding drains native HP exactly once")
    med:tick(.25,ped,true);expect(num==1,"own bleed does not trigger another hit")
    blocked=true;local old=n;med:apply("medkit",1,false);expect(n==old,"healing rollback on refused save")
    blocked=false;med:apply("medkit",1,false);expect(hp==200,"Heal All restores native health")
    cfg.trauma=false;before=hp;for i=1,40 do med:tick(.25,ped,true) end
    expect(hp==before and med.slow==0,"disabled stops bleed and penalty")
    cfg.trauma=true;med:tick(.25,ped,true);local images=0;local status={}
    local ui={draw_image=function(path,x,y,w,h)expect(path=="fieldkit_assets/medical/body.png" and w<=102 and h<=116,"compact original body art");images=images+1;return true end}
    local pal={warning={1,.8,.4,1}}
    med:hud(function()end,function(_,_,v)status[#status+1]=v end,pal,ui,1,0,0);expect(images==0,"HUD off default renders nothing")
    cfg.traumaHUD=true;med:hud(function()end,function(_,_,v)status[#status+1]=v end,pal,ui,1,0,0)
    expect(images==1 and #status>0,"HUD displays realtime wound status")
    print("PASS advanced medical HUD: independent opt-in, compact anatomical art and active status")
    print("PASS advanced medical: random injury, balanced damage, heavy/light bleed, lost limb, fracture, treatments, save validation, DOT, native health, rollback and opt-in")
end
do
    local G=mod("fieldkit_garage");local S=mod("fieldkit_party_store")
    local P,V,Z=string.rep("P",16),string.rep("V",16),string.rep(string.char(0),16)
    local O=string.rep("O",16)
    local p=B.new();local cash=10000;local live=true;local driving=true;local vx=100;local plate="TEST123";local refuse=false;local id=0;local blipLive=false;local currentNative;local locked=2;local occupied=false;local lockRefused=false;local lockWrites=0;local account="Wallet";local duplicateLive=false
    local host={native={handle_valid=function(h)return h==P or h==O or (h==V and live) end,resolve=function(n)return n=="VISE::_GET_VEHICLE_PLATE_TEXT" or n:match("^MAP::")~=nil end}}
    local function call(n,sig,...)
      local a,b,c,d=...
      if n=="ENTITY::GET_ENTITY_MODEL" then return true,"0x0000000000ABCDEF" end
      if n=="ENTITY::DOES_ENTITY_EXIST" or n=="ENTITY::IS_ENTITY_A_VEHICLE" then return true,(a==V and live) or (a==O and duplicateLive) end
      if n=="ENTITY::GET_ENTITY_COORDS" then return true,a==P and 100 or vx,200,10 end
      if n=="PED::GET_VEHICLE_PED_IS_USING" then return true,driving and V or Z end
      if n=="VEHICLE::GET_PED_IN_VEHICLE_SEAT" then return true,occupied and O or driving and P or Z end
      if n=="VEHICLE::GET_VEHICLE_DOOR_LOCK_STATUS" then return true,locked end
      if n=="VEHICLE::SET_VEHICLE_DOORS_LOCKED" then lockWrites+=1;if not lockRefused then locked=b end;return true end
      if n=="PLAYER::GET_PLAYERS_LAST_VEHICLE" then return true,live and V or Z end
      if n=="VEHICLE::IS_THIS_MODEL_A_CAR" then return true,true end
      if n=="VISE::_GET_VEHICLE_PLATE_TEXT" then buffer.writestring(b,0,plate);return true,#plate end
      if n=="MAP::BLIP_ADD_FOR_COORDS" or n=="MAP::BLIP_ADD_FOR_ENTITY" then id=id+1;blipLive=true;currentNative=n;return true,id end
      if n=="MAP::DOES_BLIP_EXIST" then return true,blipLive end
      if n=="MAP::REMOVE_BLIP" then buffer.writei32(a,0,0);blipLive=false;return true end
      if n=="MAP::SET_BLIP_COORDS" or n=="MAP::_BLIP_OVERRIDE_COLOUR" then return true,true end
      if sig=="h->f32" then return true,.9 end
      if sig=="h->i32" then return true,1 end
      if sig=="h->b" then return true,true end
      if sig=="u64->i32" then return true,2026 end
      return true,false
    end
    local function bind(g)
     g.api={B=B,get=function()return p end,account=function()return account end,commitQuiet=function(n)p=n;return true end,purchase=function(n,price)
      if refuse or cash<price then return false end;cash=cash-price;p=n;return true
     end}
    end
    local g=G.new(host,call,function()end,function()end,S);bind(g)
    g:tick(1,P,1,true,true);local r=g.rows[1];expect(r and r.plate==plate,"verified driven vehicle")
    g:action(r.id,"register");expect(not next(p.garage or {}),"registration confirmation")
    g:action(r.id,"register");local key=r.regKey;expect(key and p.garage[key].tier==0 and cash==10000,"free ownership registration")
    g:action(r.id,"standard");refuse=true;g:action(r.id,"standard");expect(cash==10000 and p.garage[key].tier==0,"failed transaction leaves balance and tracker unchanged")
    refuse=false;g:action(r.id,"standard");g:action(r.id,"standard")
    expect(cash==9500 and p.garage[key].tier==1,"standard tracker purchase")
    g:tick(2,P,1,true,true);expect(currentNative=="MAP::BLIP_ADD_FOR_COORDS","standard coordinate tracker")
    g:action(r.id,"advanced");g:action(r.id,"advanced")
    expect(cash==7500 and p.garage[key].tier==2,"advanced pays upgrade difference")
    g:tick(2,P,1,true,true);expect(currentNative=="MAP::BLIP_ADD_FOR_ENTITY","advanced live native marker")
    g:action(r.id,"advanced");expect(cash==7500,"already owned tracker no duplicate debit")
    vx=140;g:tick(12,P,1,true,true);expect(p.garage[key].x==140,"observed position updates")
    live=false;driving=false;g:tick(2,P,1,true,true);expect(currentNative=="MAP::BLIP_ADD_FOR_COORDS","offscreen fallback to last known location")
    p=assert(B.decode(B.encode(p)));g:reset();local g2=G.new(host,call,function()end,function()end,S);bind(g2);g2:tick(2,P,1,true,true)
    expect(#g2.rows==1 and g2.rows[1].expired and g2.rows[1].reg.tier==2,"registered vehicle persists offline")
    live=true;driving=true;g2:tick(2,P,1,true,true);expect(#g2.rows==1 and not g2.rows[1].expired and g2.rows[1].regKey==key,"verified plate/model rebind no duplicate")
    g2:action(g2.rows[1].id,"deregister");g2:action(g2.rows[1].id,"deregister")
    expect(not next(p.garage) and cash==7500,"remove registration without reward")
    print("PASS garage registry: confirmation, tracked ownership, two tiers, affordability/refusal, verified live/last-known markers, save reload, rebind and deregistration")
    -- Key purchase must use fresh identity, explicit current account and a single durable transaction.
    vx=100;r=g2.rows[1];g2:tick(1,P,1,true,true)
    g2:action(r.id,"clone");expect(g2.confirm and cash==7500 and not next(p.garage),"clone quote does not charge")
    account="BUCK ME";g2:action(r.id,"clone");expect(g2.confirm and cash==7500 and not next(p.garage),"account change invalidates quote")
    refuse=true;g2:action(r.id,"clone");refuse=false;expect(cash==7500 and not next(p.garage),"save refusal no charged key")
    g2:action(r.id,"clone");g2:cancel();g2:action(r.id,"clone");expect(cash==7500,"cancel requires new confirmation")
    g2:action(r.id,"clone");expect(cash==6750 and p.garage[key].tier==0 and p.garage[key].cloned==true,"clone registers exactly once")
    g2:action(r.id,"clone");expect(cash==6750,"duplicate key does not charge")
    local blob=B.encode(p);expect(blob:find(",car,K",1,true)~=nil,"cloned key persisted")
    p=assert(B.decode(blob));expect(p.garage[key].cloned==true,"key reload")
    local legacy=assert(B.decode((blob:gsub(",car,K",",car"))));expect(not legacy.garage[key].cloned,"legacy save migration")
    for _,bad in ipairs({",car,Q",",car,K,K",",plane,K",",car,K,0"}) do expect(not B.decode((blob:gsub(",car,K",bad))),"malformed key record rejected") end
    g2:reset();g2=G.new(host,call,function()end,function()end,S);bind(g2);g2:tick(2,P,1,true,true)
    r=g2.rows[1];expect(r.reg and r.reg.cloned and not r.expired,"verified key rebind after reload")
    locked=2;vx=150;g2:action(r.id,"usekey");expect(locked==2 and lockWrites==0,"range guard")
    vx=100;occupied=true;g2:action(r.id,"usekey");expect(locked==2 and lockWrites==0,"other driver guard")
    occupied=false;plate="CHANGED";g2:action(r.id,"usekey");expect(locked==2 and lockWrites==0,"changed plate not unlocked")
    plate="TEST123";duplicateLive=true
    table.insert(g2.rows,{id=999,h=O,model=r.model,plate=plate,kind="car",rank=0})
    g2:action(r.id,"usekey");expect(locked==2 and lockWrites==0,"duplicate observed model/plate refused")
    table.remove(g2.rows);duplicateLive=false
    lockRefused=true;g2:action(r.id,"usekey");expect(locked==2 and lockWrites==1,"native refusal does not invent unlock")
    lockRefused=false;g2:action(r.id,"usekey");expect(locked==1 and lockWrites==2 and cash==6750,"cloned key unlocks matching vehicle with readback")
    g2:action(r.id,"usekey");expect(lockWrites==2,"already unlocked no native repeat")
    live=false;driving=false;g2:tick(2,P,1,true,true)
    g2:action(r.id,"usekey");expect(lockWrites==2,"offline key use refused")
    g2:action(r.id,"revokekey");g2:action(r.id,"revokekey");expect(p.garage[key] and not p.garage[key].cloned and cash==6750,"offline revoke preserves registry and prevents access")
    print("PASS 2.3.0 clone: account-bound two-step payment, refusal/cancellation, idempotence, migration/corruption, reload, range/driver/plate guards, native readback, offline revoke")
    local active
    local fleetHost={native={handle_valid=function(h)return h==P or h==active end,resolve=function()return false end}}
    local function fleetCall(n,sig,...)
     local a=...
     if n=="PED::GET_VEHICLE_PED_IS_USING" or n=="PLAYER::GET_PLAYERS_LAST_VEHICLE" then return true,active end
     if n=="VEHICLE::GET_PED_IN_VEHICLE_SEAT" then return true,P end
     if n=="ENTITY::DOES_ENTITY_EXIST" or n=="ENTITY::IS_ENTITY_A_VEHICLE" then return true,a==active end
     if n=="ENTITY::GET_ENTITY_MODEL" then return true,"0x0000000000ABCDEF" end
     if n=="VEHICLE::IS_THIS_MODEL_A_CAR" then return true,true end
     return false
    end
    local fleet=G.new(fleetHost,fleetCall,function()end,function()end,S)
    for i=1,260 do active=string.format("%016X",i);fleet:tick(1,P,1,true,false);expect(#fleet.rows<=G.maxRows,"bounded session fleet");expect(fleet:row(fleet.current)~=nil,"current vehicle always retained") end
    local handles=0;for _ in pairs(fleet.byHandle) do handles+=1 end
    expect(#fleet.rows==G.maxRows and handles<=G.maxRows,"bounded registry memory")
    print("PASS 2.3.0 fleet churn: 260 vehicle observations, 128 row cap and current identity retained")
    local poolP,poolV,poolOther=string.rep("p",16),string.rep("v",16),string.rep("o",16)
    local saved=B.new();local rk="0x0000000000ABCDEF:54455354313233"
    saved.garage={[rk]={tier=0,x=100,y=100,z=0,kind="car",cloned=true}}
    local supported=true;local count=65;local poolReads=0;local slotReads=0;local samePlate=false;local poolLocked=2
    local poolHost={native={handle_valid=function(h)return h==poolP or h==poolV or h==poolOther end,resolve=function(n)return supported and (n:find("POOL",1,true)~=nil or n=="VISE::_GET_VEHICLE_PLATE_TEXT") end}}
    local function poolCall(n,sig,...)
     local a,b,c=...
     if n=="PED::GET_VEHICLE_PED_IS_USING" or n=="PLAYER::GET_PLAYERS_LAST_VEHICLE" then return true,Z end
     if n=="VISE::_POOL_SNAPSHOT" then expect(a==1,"vehicle pool only");poolReads+=1;return true,count end
     if n=="VISE::_POOL_SNAPSHOT_AT" then expect(a==1,"vehicle pool only");slotReads+=1;return true,b==0 and poolV or poolOther end
     if n=="ENTITY::DOES_ENTITY_EXIST" or n=="ENTITY::IS_ENTITY_A_VEHICLE" then return true,a==poolV or a==poolOther end
     if n=="ENTITY::GET_ENTITY_MODEL" then return true,"0x0000000000ABCDEF" end
     if n=="ENTITY::GET_ENTITY_COORDS" then return true,100,100,0 end
     if n=="VISE::_GET_VEHICLE_PLATE_TEXT" then local t=(a==poolV or samePlate) and "TEST123" or "OTHER123";buffer.writestring(b,0,t);return true,#t end
     if n=="VEHICLE::GET_PED_IN_VEHICLE_SEAT" then return true,Z end
     if n=="VEHICLE::GET_VEHICLE_DOOR_LOCK_STATUS" then return true,poolLocked end
     if n=="VEHICLE::SET_VEHICLE_DOORS_LOCKED" then poolLocked=b;return true end
     if sig=="h->f32" then return true,.9 end
     if sig=="h->b" then return true,true end
     return false
    end
    local pg=G.new(poolHost,poolCall,function()end,function()end,S)
    pg.api={B=B,get=function()return saved end,commitQuiet=function(q)saved=q;return true end,purchase=function()return false end}
    pg:tick(1,poolP,1,true,false);expect(poolReads==0 and pg.rows[1].expired,"no garage background pool probe")
    pg:tick(1,poolP,1,true,true);expect(poolReads==1 and slotReads==0 and pg.rows[1].expired,"oversized pool rejected")
    count=2;samePlate=true;pg:tick(6,poolP,1,true,true);expect(pg.rows[1].expired and slotReads==2,"ambiguous matching plate refuses rebind")
    samePlate=false;pg:tick(1,poolP,1,true,true);expect(pg.rows[1].expired and poolReads==2,"pool throttle")
    pg:tick(5,poolP,1,true,true);expect(not pg.rows[1].expired and pg.rows[1].h==poolV and #pg.rows==1,"selected persisted key relinks only exact nearby vehicle")
    pg:action(pg.rows[1].id,"usekey");expect(poolLocked==1,"persisted key works without prior current/last drive")
    pg:reset();supported=false;pg:tick(1,poolP,1,true,true);expect(pg.rows[1].expired and poolReads==3,"unsupported VISE safely falls back")
    print("PASS 2.3.0 persisted key recovery: menu-only, 5-second throttle, 64-pool cap, ambiguity rejection, exact relink/unlock and unavailable SDK fallback")



end

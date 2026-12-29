-- A single mutually exclusive screen state. Native pause has no safe world mutation
-- context, so it owns only Settings until the actual game resumes.
local S={}
local Labels=require("@/fieldkit_settings")
S.tabs={
    {id="character",label="CHARACTER SHEET",color={0.72,0.84,0.43,1}},
    {id="medical",label="MEDICAL",color={0.97,0.46,0.65,1}},
    {id="talents",label="TALENTS",color={0.61,0.75,0.98,1}},
    {id="inventory",label="INVENTORY",color={0.46,0.83,0.75,1}},
    {id="shop",label="SHOP",color={0.95,0.74,0.4,1}},
    {id="finance",label="FINANCE",color={0.56,0.88,0.49,1}},
    {id="party",label="PARTY",color={0.4,0.74,0.98,1}},
    {id="pets",label="PETS",color={0.93,0.65,0.44,1}},
    {id="garage",label="GARAGE",color={0.62,0.74,0.8,1}},
    {id="codex",label="CODEX",color={0.79,0.73,0.55,1}},
    {id="weaponupgrades",label="WEAPON UPGRADES",color={0.98,0.51,0.38,1}},
    {id="clothingupgrades",label="CLOTHING UPGRADES",color={0.76,0.66,0.92,1}},
    {id="hideout",label="HIDEOUT",color={0.94,0.77,0.42,1}},
    {id="building",label="BUILDING",color={0.64,0.79,0.49,1}},
    {id="factions",label="FACTIONS",color={0.88,0.52,0.76,1}},
    {id="intel",label="INTEL",color={0.39,0.86,0.85,1}},
    {id="contracts",label="CONTRACTS",color={0.91,0.68,0.29,1}},
    {id="research",label="RESEARCH",color={0.49,0.85,0.9,1}},
    {id="implants",label="IMPLANTS",color={0.72,0.59,0.96,1}},
    {id="settings",label="SETTINGS",color={0.76,0.8,0.86,1}},
}
function S.new()
    local r={tab=nil,native=false}
    function r:allowed(id,cfg)
        if id=="settings" then return true end
        if self.native or not cfg.enabled or cfg["tab_"..id]==false then return false end
        if id=="building" or id=="finance" or id=="factions" or id=="intel" or id=="hideout" then return true end
        if id=="contracts" then return cfg.contracts==true end
        if id=="implants" then return cfg.showCharacter==true end
        if id=="medical" or id=="research" then return cfg.showCharacter==true end
        if id=="shop" then return cfg.shop==true end
        if id=="inventory" then return cfg.showInventory==true end
        if id=="pets" then return cfg.pets==true end
        if id=="garage" then return cfg.garage==true end
        if id=="weaponupgrades" or id=="clothingupgrades" then return cfg.showLab==true end
        return (id=="codex" or id=="character" or id=="talents" or id=="party") and cfg.showCharacter==true
    end
    function r:open(id,native,cfg)
        if self.native and id~="settings" then return false end
        if native and id~="settings" then return false end
        if not self:allowed(id,cfg) then return false end
        self.tab=id;self.native=native==true
        return true
    end
    function r:close()
        local native=self.native
        self.tab=nil;self.native=false
        return native
    end
    function r:next(delta,cfg)
        if not self.tab or self.native then return nil end
        local at=1
        for i,t in ipairs(S.tabs) do if t.id==self.tab then at=i;break end end
        for k=1,#S.tabs-1 do
            local i=(at-1+delta*k)%#S.tabs+1
            if self:allowed(S.tabs[i].id,cfg) then return S.tabs[i].id end
        end
    end
    function r:flags()
        return self.tab=="inventory" or self.tab=="shop",
            self.tab=="hideout" or self.tab=="contracts" or self.tab=="implants" or self.tab=="research" or self.tab=="medical" or self.tab=="factions" or self.tab=="intel" or self.tab=="building" or self.tab=="finance" or self.tab=="codex" or self.tab=="character" or self.tab=="talents" or self.tab=="party" or self.tab=="pets" or self.tab=="garage" or self.tab=="weaponupgrades" or self.tab=="clothingupgrades",
            self.tab=="settings",
            self.tab=="settings" and self.native
    end
    -- Primary controls cannot leak into page-specific navigation or a text/capture modal.
    function r:request(cfg,input,modal)
        if not self.tab or modal then return nil,false end
        if input.settings then return "settings",true end
        if self.native then return nil,false end
        if input.inventory and self:allowed("inventory",cfg) then return "inventory",true end
        if input.character and self:allowed("character",cfg) then return "character",true end
        if input.partyMenu and self:allowed("party",cfg) then return "party",true end
        if input.previous then return self:next(-1,cfg),false end
        if input.next then return self:next(1,cfg),false end
        return nil,false
    end
    return r
end
-- Original 5x5 glyphs drawn in the same palette as the tab labels.
local icons={
 "01110/01010/01110/11111/10001","00100/00100/11111/00100/00100",
 "00100/01110/11111/01110/01010","01110/11011/10001/10001/11111",
 "01110/10001/11111/10001/11111","00101/00101/10101/10111/11111",
 "01010/01010/00000/11111/10101","01010/10101/00100/01110/01110",
 "01110/10001/11111/10101/10001","11111/10101/10101/10101/11111",
 "11111/10000/11100/00100/00100","11011/11111/01110/01110/01110",
 "00100/01110/11111/10001/11111","11100/10100/11111/00101/00111",
 "10101/11111/01110/01110/00100","00100/01110/10101/01110/00100","11111/10001/10111/10001/11111",
 "00100/01010/01010/10001/11111","01010/11111/01110/11111/01010",
 "10101/01110/11011/01110/10101"}
local function tabIcon(rect,i,x,y,c)
    local row=0
    for line in icons[i]:gmatch("[^/]+") do
        for j=1,5 do if line:sub(j,j)=="1" then rect(x+(j-1)*2,y+row*2,2,2,c,0) end end
        row+=1
    end
end
function S.header(X,cfg,rect,txt,palette)
	rect(33,10,1534,46,palette.dark,5)
	txt(51,22,"FIELDKIT",22,palette.accent,true)
	local visible={}
    for i,t in ipairs(X.Screen.tabs) do if t.id=="settings" or cfg["tab_"..t.id]~=false then visible[#visible+1]={i=i,t=t} end end
    local x=195;local gap=4;local total=math.min(1242-(#visible-1)*gap,#visible*180)
	local widths,sum={},0
    for i,v in ipairs(visible) do
        widths[i]=Labels.labelWidth(v.t.label,cfg.language,11);sum=sum+widths[i]
    end
    for i,v in ipairs(visible) do
        local t=v.t
        local tw=18+(total-18*#visible)*widths[i]/math.max(1,sum)
		local selected=X.screen.tab==t.id
		local enabled=X.screen:allowed(t.id,cfg)
		local c=t.color
        local bg=selected and {c[1]*.19,c[2]*.19,c[3]*.19,1} or palette.card
        rect(x,16,tw,34,bg,4)
        if enabled then
            rect(x,selected and 46 or 48,tw,selected and 4 or 2,{c[1],c[2],c[3],selected and 1 or .62},2)
        end
        tabIcon(rect,v.i,x+tw*.5-5,18,enabled and c or palette.muted)
        txt(x+tw*.5,30,t.label,Labels.fitLabel(t.label,cfg.language,11,tw-8),enabled and c or palette.muted,true,1)
		x=x+tw+gap
	end
	txt(1550,24,X.screen.native and "PAUSE: SETTINGS" or (X.bindName and X.bindName("tabNext") or "TAB / L1 R1"),13,palette.muted,true,2)
end
function S.sampleHotkeys(X,cfg,key,pad,down,vise)
X.hotHeld=X.hotHeld or {};X.hotEvents={}
local function heldKey(k)
return k and k~="NONE" and ((vise.input.is_down and vise.input.is_down(k)==true) or key(k))
end
local function heldPad(p)
return down(p)==true or pad(p)
end
for _,id in ipairs({"settings","inventory","partyMenu"}) do
local k,p=cfg.bindKeys[id],cfg.bindPads[id]
local pressed=heldKey(k)
if id=="inventory" and (p=="LB+Y" or p=="RB+Y") then
pressed=pressed or (heldPad("Y") and (heldPad("LB") or heldPad("RB")))
elseif p and p~="NONE" then
local a,b=p:match("^(%w+)%+([%w_]+)$")
if a then pressed=pressed or (heldPad(a) and heldPad(b))
else pressed=pressed or (heldPad(p) and (p=="LB" or p=="RB" or not (heldPad("LB") or heldPad("RB")))) end
end
X.hotEvents[id]=pressed==true and not X.hotHeld[id]
X.hotHeld[id]=pressed==true
end
end
function S.menuDirect(X,cfg,key,pad,down,id,Settings)
local k,p=cfg.bindKeys[id],cfg.bindPads[id]
if X.hotEvents and (id=="inventory" or id=="settings" or id=="partyMenu") then
if k=="TAB" and key("TAB") then return false end
if (p=="LB" or p=="RB") and pad(p) then return false end
return X.hotEvents[id]
end
return (k and k~="NONE" and k~="TAB" and key(k))
or (p~="LB" and p~="RB" and Settings.padMatch(p,pad,down))
end
function S.menuRequest(X,cfg,key,pad,down,vise,context)
local modal=X.searching or context~=nil or X.talentUI.searching or X.capture~=nil
local tab=X.bind("tabNext")
local reverse=tab and cfg.bindKeys.tabNext=="TAB" and key("TAB") and vise.input.is_down and (vise.input.is_down("SHIFT") or vise.input.is_down(0x10))
local usingStick=(X.screen.tab=="shop" and X.store.section==1 and X.bind("shopTextSearch")) or (X.screen.tab=="building" and X.bind("buildScan"))
local input={inventory=X.menuDirect("inventory"),character=not usingStick and X.menuDirect("character"),partyMenu=not (X.screen.tab=="talents" and X.bind("talentPrestige")) and X.menuDirect("partyMenu"),
previous=reverse or X.bind("tabPrev"),next=tab and not reverse}
return X.screen:request(cfg,input,modal)
end
function S.storyProtected(X,cfg,call)
 if X.cutscene then return true end
 if not cfg.enabled or not cfg.freeRoam or X.storyMission~=true then return false end
 if cfg.combatInventory then
  local ok,wanted=call("PLAYER::GET_PLAYER_WANTED_LEVEL","i32->i32",0)
  if ok and type(wanted)=="number" and wanted>0 then return false end
 end
 return true
end
function S.checkSafe(X,player,UI,call,cfg)
X.pursuitOnly=false
if X.cutscene then return false,"Cutscene: protected view" end
if not player or not UI.available() then return false,"Player or overlay unavailable" end
local ok,dead=call("ENTITY::IS_ENTITY_DEAD","h->b",player)
if not ok or dead then return false,"Player not available" end
local okV,inVeh=call("PED::IS_PED_IN_ANY_VEHICLE","h,b,b,b->b",player,false,false,false)
if not okV or inVeh then return false,"Get out of the vehicle to use inventory" end
local okF,faded=call("CAMERA::IS_SCREEN_FADED_IN","->b")
if not okF or not faded then return false,"Waiting for game screen" end
if cfg.freeRoam then
local m=X.storyMission
if m~=false then
local okWanted,wanted=call("PLAYER::GET_PLAYER_WANTED_LEVEL","i32->i32",0)
if cfg.combatInventory and okWanted and type(wanted)=="number" and wanted>0 then
X.pursuitOnly=true
else return false,m==true and "Inventory paused in a mission" or "Mission state unknown - check Free roam only" end
end
end
return true
end
-- Mission/cinematic inspection uses the real shared tab state, but sends no
-- purchase, equip, placement, setting, mission or native-control action.
-- Only allow medical treatment (never other page mutations) in a confirmed
-- active mission when the actor and native controls are safe. A failed probe
-- leaves the view read-only.
function S.storyCare(X,call,player)
 if X.cutscene or X.storyMission~=true or not player or not X.inventoryMotionSafe() then return false end
 local a,v=call("PED::IS_PED_IN_ANY_VEHICLE","h,b,b,b->b",player,false,false,false)
 return a and v==false
end
function S.review(X,cfg,enter,close,notify,dt,Settings)
 local tab=X.screen.tab
 if tab and not X.review then close();tab=nil end
 local target,direct
 -- Holding a shoulder chord must not turn its shoulder into a tab press.
 for _,id in ipairs({"inventory","settings","partyMenu"}) do
  if X.hotHeld[id] and not X.hotEvents[id] then return end
 end
 if X.bind("settings") then target,direct="settings",true
 elseif tab then
  if X.bind("back") then close();return end
  target,direct=X.menuRequest()
 elseif X.bind("inventory") then target="inventory"
 elseif X.bind("character") then target="character"
 elseif X.bind("partyMenu") then target="party" end
 if target then
  if target==tab and direct then close()
  elseif target~=tab then enter(target) end
  return
 end
 if not tab then return end
 if tab=="contracts" then return
 elseif tab=="intel" then X.intel:input(X,nil,true);return
 elseif tab=="character" and X.stats then X.stats:input(X,true);return
 elseif tab=="codex" then X.Book.input(X,dt,true)
 elseif tab=="settings" then
  local d=X.localTabBind("prev") and -1 or X.localTabBind("next") and 1 or 0
  if d~=0 then X.buildOptions=false;X.pausePage=(X.pausePage-1+d)%#Settings.pages+1;X.pauseIndex=1;X.pauseFirst=1
  else
   local n=#X.pauseRows()
   if n>0 then
    if X.bind("up") then X.pauseIndex=(X.pauseIndex-2)%n+1
    elseif X.bind("down") then X.pauseIndex=X.pauseIndex%n+1 end
    Settings.scroll(X,n)
   end
  end
 elseif tab=="medical" then
  if X.storyCareReady then X.storyCareInput();return end
  if X.bind("up") then X.med.index=(X.med.index-2)%7+1
  elseif X.bind("down") then X.med.index=X.med.index%7+1
  elseif X.bind("left") then X.med.action=math.max(1,X.med.action-1)
  elseif X.bind("right") then X.med.action=math.min(#X.med:options(),X.med.action+1) end
 elseif tab=="implants" then
  if X.bind("up") then X.implants.slot=(X.implants.slot-2)%8+1
  elseif X.bind("down") then X.implants.slot=X.implants.slot%8+1
  elseif X.bind("left") then X.implants.tier=(X.implants.tier-2)%5+1
  elseif X.bind("right") then X.implants.tier=X.implants.tier%5+1 end
 end
 if X.bind("confirm") or X.bind("remove") or X.bind("context") then notify("Protected view: resume gameplay to perform actions") end
end
function S.reviewLocked(X)
 return X.screen.tab=="hideout" or X.screen.tab=="shop" or X.screen.tab=="finance" or X.screen.tab=="garage" or X.screen.tab=="building" or X.screen.tab=="weaponupgrades" or X.screen.tab=="clothingupgrades"
end
function S.reviewPanel(X,rect,txt,p)
 local label=X.screen.tab
 for _,t in ipairs(S.tabs) do if t.id==label then label=t.label;break end end
 rect(90,66,1420,766,p.background,7)
 txt(120,97,"FIELDKIT / "..label,28,p.accent,true)
 txt(800,350,"PROTECTED STORY VIEW",27,p.warning,true,1)
 txt(800,402,"Live services are suspended during this sequence.",20,p.text,false,1)
 txt(800,447,"Resume gameplay and reopen FieldKit to perform actions.",18,p.muted,false,1)
end
function S.reviewBanner(rect,txt,p,X)
 rect(420,56,760,26,p.dark,4)
 txt(800,60,X.screen.tab=="medical" and X.storyCareReady and "STORY VIEW  /  MEDICAL ACTIVE  •  TAB / LB RB SWITCH  •  ESC / B CLOSE" or "STORY VIEW  /  READ ONLY  •  TAB / LB RB SWITCH  •  ESC / B CLOSE",15,p.warning,true,1)
end
return S

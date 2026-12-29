local P={}
local Polish=require("@/fieldkit_polish")
local Toggle=require("@/fieldkit_toggle_ui")
function P.draw(X,w,h,cfg,who,UI,rect,txt,line,palette)
local S=X.party.store
local rows=S:roster()
local nearby={}
for i,r in ipairs(X.RecruitCatalog) do nearby[#nearby+1]={tier=i,label=r.label} end
for _,r in ipairs(X.party.candidates) do nearby[#nearby+1]=r end
UI.draw_rect(0,0,w,h,0.012,0.017,0.019,0.92)
rect(90,66,1420,766,palette.background,7);rect(90,66,1420,4,palette.accent)
txt(122,90,"FIELDKIT / PARTY",30,palette.accent,true)
txt(1478,94,who and who.name:upper() or "CHARACTER UNAVAILABLE",22,palette.text,true,2)
txt(122,137,"SURVIVORS  "..S.count.."   /   DEPLOYED  "..#X.party.order.."   /   NO MOD PARTY LIMIT",15,palette.muted,true)
txt(1478,137,"NEXT CIVILIAN  $"..S:price().."  |  "..X.paymentLabel(),16,palette.accent,true,2)
line(122,166,1356,palette.border)
Polish.panel(rect,palette,112,181,695,542,false,nil);Polish.panel(rect,palette,819,181,669,542,false,nil)
local rf=X.partyFocus=="roster"
txt(134,197,"YOUR PARTY",20,rf and palette.accent or palette.text,true)
txt(841,197,"RECRUIT NPC",20,not rf and palette.accent or palette.text,true)
txt(785,203,#rows.." MEMBERS",12,palette.muted,true,2)
txt(1466,203,#X.party.candidates.." NEARBY",12,palette.muted,true,2)
local ri=math.clamp(X.partyRosterIndex or 1,1,math.max(1,#rows))
local ni=math.clamp(X.partyNearbyIndex or 1,1,math.max(1,#nearby))
X.partyRosterIndex=ri;X.partyNearbyIndex=ni
X.partyRenderedCandidate=nearby[ni] and nearby[ni].h or nil
X.partyRenderedTier=nearby[ni] and nearby[ni].tier or nil
local function first(idx)return math.floor((idx-1)/8)*8+1 end
for i=first(ri),math.min(#rows,first(ri)+7) do
local m=rows[i];local a=X.party.actors[m.id];local y=233+(i-first(ri))*59
local sel=rf and i==ri
local profile=X.colony:companionProfile(m.id);Polish.panel(rect,palette,132,y,655,53,sel,Polish.role(profile.role))
Polish.portrait(X.polishImage,m.id,52,140,y+4,44)
txt(198,y+5,X.colony:companionName(m.id,X.RecruitCatalog[X.party:tier(m.model)].label:upper().." #"..m.id),16,palette.text,true,0,395)
txt(768,y+5,"LEVEL "..m.level.." / 100",15,palette.accent,true,2)
local state=X.expedition:status(m.id) or (m.state=="F" and "FALLEN" or a and "DEPLOYED" or "AWAITING DEPLOYMENT")
txt(198,y+29,state..(a and a.health and ("   |   HP "..a.health.." / "..tostring(a.maxHealth or "?")) or ""),12,m.state=="F" and palette.warning or palette.muted,true,0,395)
txt(768,y+29,m.state=="A" and (m.level<100 and ("UPGRADE $"..X.PartyStore.upgradePrice(m.level)) or "MAX LEVEL") or "DISMISS ONLY",12,palette.muted,true,2)
end
for i=first(ni),math.min(#nearby,first(ni)+7) do
local c=nearby[i];local y=233+(i-first(ni))*59;local sel=not rf and i==ni
Polish.panel(rect,palette,839,y,629,53,sel,c.tier and Polish.role(c.tier) or palette.border)
if c.tier then
Polish.icon(X.polishImage,({"people","shield","attack"})[c.tier] or "people",852,y+9,35)
txt(900,y+6,c.label:upper(),17,palette.text,true)
txt(1451,y+5,"$"..X.party:price(c.tier),16,palette.accent,true,2)
txt(900,y+29,"SPAWN RANDOM AVAILABLE MODEL",12,palette.muted,true)
txt(1451,y+29,"ADD RECRUIT",12,palette.muted,true,2)
else
Polish.icon(X.polishImage,"people",852,y+9,35)
txt(900,y+5,"NEARBY CIVILIAN "..c.model:sub(-4),16,palette.text,true)
txt(1451,y+5,"$"..S:price(),15,palette.accent,true,2)
txt(900,y+29,string.format("%.1f M  |  HP %d/%d  |  %s",c.distance,c.health,c.maxHealth,c.armed and "ARMED" or "UNARMED"),12,palette.muted,true)
txt(1451,y+29,"RECRUIT",12,palette.muted,true,2)
end
end
if #rows==0 then txt(459,347,"No recruited survivors",21,palette.muted,true,1) end
if #nearby==0 then txt(1153,347,"No eligible civilians nearby",18,palette.muted,true,1) end
rect(112,735,1376,82,palette.dark,5)
local m=rf and rows[ri] or nil
if not cfg.party then txt(134,750,"Party disabled in FieldKit General settings",17,palette.warning,true)
elseif not S.ready or not X.party.active then txt(134,750,S.ready and "Party unavailable during unsafe gameplay" or S.status,17,palette.warning,true)
elseif m then
local health,acc,rate=X.PartyStore.bonuses(m.level)
txt(134,747,string.format("SURVIVOR #%d  |  +%.0f%% MAX HEALTH   +%d ACCURACY   +%.1f%% MOVEMENT",m.id,health*100,acc,rate*100),16,palette.accent,true)
txt(134,777,X.partyDismiss==m.id and "CONFIRM DISMISSAL — press Remove again (no refund)" or "ENTER / A upgrade  |  DELETE / X dismiss twice",14,X.partyDismiss==m.id and palette.warning or palette.text,true)
else
txt(134,747,X.party.buy and "RECRUIT DEPLOYMENT IN PROGRESS — payment only after confirmation" or "Select + Civilian, Police or Military — or recruit a nearby civilian.",16,palette.accent,true)
txt(134,777,"ENTER / A / + recruit  |  Prices increase after each successful hire.",14,palette.text,true)
end
txt(800,92,"PARTY "..(cfg.party and "ON" or "OFF").."  |  "..X.bindName("context").." TOGGLE",15,Toggle.color(cfg.party),true,1)
txt(800,115,X.bindName("partyMenu").."  OPEN / CLOSE",12,palette.muted,true,1)
txt(800,857,"Q / E  LT / RT  EXPEDITION / COMPANIONS  |  LEFT / RIGHT PANEL  |  TAB / L1 R1 MAIN TAB  |  ESC / B CLOSE",13,palette.muted,true,1,1376)
end
return P

-- Original vendor directory. Specialties partition all current store rows.
local V={}
V.list={
 {"Trade network","All merchandise","All existing FieldKit stock and services","network",{.63,.80,.52,1}},
 {"Rourke","Weapons & ammunition","Firearms, ammunition and refills","arms",{.88,.62,.40,1}},
 {"Vega","Armor & apparel","Helmets, armor, gloves, clothing and masks","armor",{.45,.71,.91,1}},
 {"Dr. Hale","Medical supplies","Trauma kits, medicine and recovery supplies","medical",{.96,.53,.69,1}},
 {"Nyx","Black market","Illicit consumables and stimulants","illicit",{.74,.54,.92,1}},
 {"Mara","Food & provisions","Food, drinks and supplements","food",{.57,.84,.56,1}},
 {"Wrench","Equipment & salvage","Fuel, graphics cards, capacity upgrades and salvage","supply",{.92,.77,.38,1}},
 {"Dr. Lin","LAZARUS technology","Biomechanical implants","implants",{.44,.85,.83,1}},
 {"Father Ash","Ascension, extraction & jewelry","Grace, Blessings and relic jewelry","priest",{.85,.66,.87,1}},
}
function V.category(v,d,c)
 if v.type=="gunshop" or v.type=="tradegun" or c==3 or v.kind=="throwable" or v.kind=="throw" then return 2 end
 if v.type=="implant" then return 8 end
 if v.set then return 9 end
 if v.type=="equipment" or c==9 then return 3 end
 if c==6 then return 4 end
 if c==7 then return 5 end
 if c==4 or c==5 or c==8 then return 6 end
 return 7
end
function V.matches(v,d,c,vendor,section)
 if section==3 or section==4 or vendor==1 then return true end
 return V.category(v,d,c)==vendor
end
function V.select(s,i)
 local v=V.list[i];if not v then return end
 s.vendor=i;s.gallery=false;s.vendorCursor=i;s.section=i==9 and 4 or 1
 s.filter=1;s.sort=1;s.units=1;s.index=1;s.query="";s.preview=nil;s.age=1
end
function V.input(s,X,api)
 local b=X.bind
 local move=b("left") and -1 or b("right") and 1 or b("up") and -5 or b("down") and 5 or 0
 if move~=0 then s.vendorCursor=math.clamp(s.vendorCursor+move,1,#V.list)
 elseif b("search") then V.select(s,1);s.search=true;s:refresh()
 elseif b("context") then s.help=true
 elseif b("remove") then V.select(s,1);s:refresh()
 elseif b("confirm") or api.keypress("LMB") then V.select(s,s.vendorCursor);s:refresh()
 else
  local d=X.localTabBind("next") and 1 or X.localTabBind("prev") and -1 or 0
  if d~=0 then V.select(s,1);s.section=(s.section-1+d)%4+1;s:refresh() end
 end
end
-- Reputation is cumulative, per-character, and independent of faction/karma.
V.thresholds={0,25,100,300,1000}
V.ranks={"NEW CONTACT","KNOWN","TRUSTED","ALLY","INNER CIRCLE"}
function V.points(p,i)return p and p.vendorRep and p.vendorRep[i] or 0 end
function V.rank(p,i)
 local n=V.points(p,i);local level=1;for j,k in ipairs(V.thresholds) do if n>=k then level=j end end
 return level,V.thresholds[level+1],n
end
function V.copy(p,n)n.vendorRep=table.clone(p.vendorRep or {}) end
function V.encode(p,lines)
 for i=1,#V.list do local n=V.points(p,i);if n>0 then lines[#lines+1]="VR,"..i..","..n end end
end
function V.decode(p,line)
 local i,n=line:match("^VR,(%d+),(%d+)$");i,n=tonumber(i),tonumber(n)
 if not i or not V.list[i] or not n or n<1 or n>1000000 then return false end
 p.vendorRep=p.vendorRep or {};if p.vendorRep[i] then return false end;p.vendorRep[i]=n;return true
end
function V.add(p,i,value)
 if not V.list[i] then return end
 local n=math.clamp(1+math.floor(math.sqrt(math.max(0,value or 0)/1000)),1,25)
 p.vendorRep=p.vendorRep or {};p.vendorRep[i]=math.min(1000000,V.points(p,i)+n)
 if i~=1 then p.vendorRep[1]=math.min(1000000,V.points(p,1)+n) end
end
function V.salePrice(p,i,base)
 local rank=V.rank(p,i);return math.floor(base*(1+(rank-1)*.025)+.5)
end
function V.directoryDraw(s,rect,txt,pal,icon,p,lang,fit)
 txt(94,151,"VENDORS / SELECT A SPECIALIST",18,pal.accent,true)
 txt(1505,151,"TRADE REPUTATION / CASH SALE BONUS UP TO +10%",14,pal.muted,true,2)
 for i,d in ipairs(V.list) do
  local row=i<=5 and 0 or 1;local at=i<=5 and i-1 or i-6
  local x=(row==0 and 94 or 237)+at*286;local y=184+row*302
  local sel=i==s.vendorCursor;local color=d[5]
  rect(x,y,268,285,sel and pal.selected or pal.card,8)
  rect(x+10,y+10,248,168,pal.dark,5)
  icon({type="vendor",kind="misc",art="vendor_"..d[4]},x+51,y+10,168,color)
  rect(x+12,y+15,4,157,color,2)
  txt(x+134,y+185,d[1],fit and fit(d[1],lang,19,245) or 19,pal.text,true,1)
  txt(x+134,y+208,d[2],fit and fit(d[2],lang,14,245) or 13,color,true,1)
  local rank,nextRep,points=V.rank(p,i)
  txt(x+13,y+233,V.ranks[rank],fit and fit(V.ranks[rank],lang,12,155) or 12,pal.text,true)
  txt(x+255,y+233,tostring(points).." RP",12,color,true,2)
  rect(x+13,y+261,242,6,pal.dark,3)
  local part=nextRep and (points-V.thresholds[rank])/(nextRep-V.thresholds[rank]) or 1
  rect(x+13,y+261,242*math.clamp(part,0,1),6,color,3)
  if sel then rect(x,y,268,4,pal.accent,2) end
 end
 txt(94,811,"ENTER / A SELECT  |  X / DELETE ALL MERCHANDISE  |  Y / RMB GUIDE  |  Q E / LT RT QUICK SECTION",14,pal.muted,true)
end
return V

-- Leonida Wilds: independent, shared, persistent collectible ledger.
local C={}
C.tiers={"Common","Uncommon","Rare","Epic","Legendary"}
C.colors={{.70,.75,.76,1},{.38,.84,.53,1},{.31,.66,1,1},{.76,.45,1,1},{1,.77,.28,1}}
C.names={
"Marsh Lantern","Reed Skitter","Copper Moth","Dune Burrower","Slate Hopper","Tide Glider","Moss Warden","Cinder Sprout","Pearl Crawler","Rain Slink",
"Bog Bell","Rust Kite","Shell Runner","Frost Finch","Lumen Toad","Salt Whisker","Root Drifter","Ash Beetle","Pond Sentinel","Duskwisp",
"Fern Walker","Pebbleback","Bramble Crow","Quartz Snail","Mist Otter","Amber Nibbler","Silt Darter","Thorn Finch","Dew Stalker","Cloud Midge",
"Coal Cricket","Gloom Minnow","Reef Climber","Dusk Hare","Hollow Moth","Mire Cricket","Loam Strider","Spore Finch","Bay Skater","Glass Slug",
"Moon Bristle","Iron Tusk","Saffron Mantis","Lattice Ray","Violet Frond","Storm Tick","Ember Gecko","Obsidian Tern","Fungal Grazer","Shale Hunter",
"Drift Antler","Vapor Squid","Garnet Scuttler","Blight Bloom","River Sphinx","Haze Hound","Flint Wyvern","Twilight Weaver","Verdant Rook","Silver Sapper",
"Sunken Golem","Pollen Drake","Coral Jackal","Neon Basilisk","Prism Crawler",
"Grave Orchid","Tempest Ray","Abyss Warden","Cobalt Hydra","Solar Mantis","Eclipse Stag","Thunder Roc","Jade Leviathan","Midnight Mycelium","Opal Cyclops",
"Rift Strider","Phantom Kestrel","Grim Carapace","Glacier Wyrm","Molten Scarab","Sable Chimera","Starling Specter","Ivory Colossus","Crimson Reef","Lunar Harrier",
"Obsidian Oracle","Void Monarch","Chrono Serpent","Astral Golem","Watchfire Titan","Nightglass Drake","Solaris Weaver","Hollow Sovereign","Aurora Kraken","Ruin Phoenix",
"Eternal Meridian","Null Leviathan","Crown of Embers","Celestial Warden","The Last Dawn"}
C.catalog={};C.pools={{},{},{},{},{}}
for i,name in ipairs(C.names) do
 local tier=i<=40 and 1 or i<=65 and 2 or i<=85 and 3 or i<=95 and 4 or 5
 local e={id=i,name=name,tier=tier,art=string.format("%03d",i)}
 C.catalog[i]=e;table.insert(C.pools[tier],i)
end
C.weights={normal={50,27,15,6,2},fast={43,28,18,8,3},elite={20,28,27,17,8},boss={5,15,30,30,20}}
local chanceKeys={normal="outbreakCardNormal",fast="outbreakCardFast",elite="outbreakCardElite",boss="outbreakCardBoss"}
local chances={normal=5,fast=8,elite=25,boss=100}
local function clamp(n,a,b)return math.max(a,math.min(n,b))end
local function finite(n)return type(n)=="number" and n==n and math.abs(n)<1000000 end
local function validPos(p)return p and finite(p.x) and finite(p.y) and finite(p.z) and (p.x~=0 or p.y~=0 or p.z~=0)end
function C.roll(kind,cfg,rng)
 if cfg.outbreakCards==false then return nil end
 kind=C.weights[kind] and kind or "normal";rng=rng or math.random
 if rng(1,100)>clamp(tonumber(cfg[chanceKeys[kind]]) or chances[kind],0,100) then return nil end
 local roll=rng(1,100);local tier=1
 for i,w in ipairs(C.weights[kind]) do tier=i;roll=roll-w;if roll<=0 then break end end
 local pool=C.pools[tier];return pool[rng(1,#pool)]
end
local key="fieldkit.cards.v1"
local function decode(raw)
 if raw==nil then return {},{} end
 if type(raw)~="string" or #raw>32000 or raw:sub(1,8)~="FKCARD1\n" then return end
 local owned,drops={},{}
 for line in raw:sub(9):gmatch("[^\n]+") do
  local id,n=line:match("^C (%d+) (%d+)$");id,n=tonumber(id),tonumber(n)
  if id then
   if not C.catalog[id] or not n or n<1 or n>99999 or owned[id] then return end
   owned[id]=n
  else
   local a,x,y,z=line:match("^D (%d+) ([^ ]+) ([^ ]+) ([^ ]+)$")
   local g={id=tonumber(a),x=tonumber(x),y=tonumber(y),z=tonumber(z)}
   if not C.catalog[g.id] or not validPos(g) or #drops>=128 then return end
   table.insert(drops,g)
  end
 end
 return owned,drops
end
local function encode(owned,drops)
 local lines={"FKCARD1"}
 for i=1,100 do if owned[i] then lines[#lines+1]=string.format("C %d %d",i,owned[i]) end end
 for _,g in ipairs(drops) do lines[#lines+1]=string.format("D %d %.6f %.6f %.6f",g.id,g.x,g.y,g.z) end
 return table.concat(lines,"\n").."\n"
end
function C.new(host,notify)
 local r={owned={},drops={},cursor=1,clock=0,markers={},ready=false,retry=0}
 function r:load()
  if self.ready then return true end
  local ok,raw=pcall(host.storage.get,key)
  if not ok then return false end
  local owned,drops=decode(raw)
  if not owned then self.corrupt=true;return false end
  self.owned,self.drops,self.ready=owned,drops,true;return true
 end
 function r:save(owned,drops)
  local ok,w=pcall(host.storage.set,key,encode(owned,drops))
  if not ok or w~=true then return false end
  self.owned,self.drops=owned,drops;return true
 end
 function r:drop(pos,kind,cfg,rng)
  if not validPos(pos) or not self:load() or #self.drops>=128 then return false end
  local id=C.roll(kind,cfg,rng);if not id then return false end
  local drops={};for i,g in ipairs(self.drops) do drops[i]=g end
  drops[#drops+1]={id=id,x=pos.x,y=pos.y,z=pos.z}
  return self:save(self.owned,drops)
 end
 function r:collect(pos)
  if not self.ready or not validPos(pos) then return 0 end
  local owned,drops,found={},{},{}
  for id,n in pairs(self.owned) do owned[id]=n end
  for _,g in ipairs(self.drops) do
   if (g.x-pos.x)^2+(g.y-pos.y)^2+(g.z-pos.z)^2<=9 and (owned[g.id] or 0)<99999 then
    owned[g.id]=(owned[g.id] or 0)+1;found[#found+1]=g.id
   else drops[#drops+1]=g end
  end
  if #found==0 or not self:save(owned,drops) then return 0 end
  self.markers={};self.toast={id=found[#found],count=#found,left=4,new=owned[found[#found]]==1}
  if notify then notify("Leonida Wilds: "..C.catalog[found[#found]].name..(#found>1 and (" +"..(#found-1).." more") or "")) end
  return #found
 end
 function r:tick(dt,player,call,enabled)
  if self.toast then self.toast.left=self.toast.left-dt;if self.toast.left<=0 then self.toast=nil end end
  if not enabled then self.markers={};return end
  self.clock=self.clock+dt;if self.clock<.3 then return end;self.clock=0
  if not self.ready then
   self.retry=self.retry+1;if self.retry==1 or self.retry>=20 then self.retry=1;self:load() end
  end
  if not self.ready or #self.drops==0 then self.markers={};return end
  local ok,x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",player,true);local pos={x=x,y=y,z=z}
  if not ok or not validPos(pos) then self.markers={};return end
  self:collect(pos)
  local close={}
  for _,g in ipairs(self.drops) do local d=(g.x-pos.x)^2+(g.y-pos.y)^2+(g.z-pos.z)^2;if d<=400 then close[#close+1]={g=g,d=d} end end
  table.sort(close,function(a,b)return a.d<b.d end)
  self.markers={}
  for i=1,math.min(4,#close) do
   local g=close[i].g
   local a,b=buffer.create(4),buffer.create(4)
   local good,visible=call("GRAPHICS::GET_SCREEN_COORD_FROM_WORLD_COORD","v3,buf,buf->b",g.x,g.y,g.z+.3,a,b)
   if good and visible then local x,y=buffer.readf32(a,0),buffer.readf32(b,0);if x>=0 and x<=1 and y>=0 and y<=1 then self.markers[#self.markers+1]={id=g.id,x=x,y=y,d=math.sqrt(close[i].d)} end end
  end
 end
 function r:input(X)
  local b=X.bind
  local d=b("left") and -1 or b("right") and 1 or b("up") and -3 or b("down") and 3 or b("pageup") and -6 or b("pagedown") and 6 or 0
  self.cursor=clamp(self.cursor+d,1,100)
 end
 function r:draw(rect,txt,p,img)
  self:load()
  local unique,total=0,0;local counts={0,0,0,0,0}
  for id,n in pairs(self.owned) do unique=unique+1;total=total+n;local t=C.catalog[id].tier;counts[t]=counts[t]+1 end
  txt(100,220,"LEONIDA WILDS",25,p.accent,true);txt(1500,224,unique.." / 100 DISCOVERED   |   "..total.." CARDS",16,p.muted,true,2)
  rect(100,255,1400,7,p.dark,3);if unique>0 then rect(100,255,1400*unique/100,7,p.accent,3) end
  local first=math.floor((self.cursor-1)/6)*6+1
  for i=first,math.min(first+5,100) do
   local e=C.catalog[i];local n=self.owned[i];local x=100+((i-first)%3)*294;local y=276+math.floor((i-first)/3)*245
   local color=n and C.colors[e.tier] or p.muted
   rect(x,y,282,234,i==self.cursor and p.selected or p.panel,7);rect(x,y,282,3,color,2)
   if n then img(e.art,x+77,y+12,128,179)
   else rect(x+77,y+12,128,179,p.dark,5);txt(x+141,y+70,"?",40,p.muted,true,1);txt(x+141,y+143,"#"..e.art,15,p.muted,true,1) end
   txt(x+14,y+200,n and e.name or "Undiscovered",15,color,true)
   txt(x+268,y+215,n and ("x"..n) or ("#"..e.art),13,p.muted,true,2)
  end
  local e=C.catalog[self.cursor];local n=self.owned[e.id];local color=n and C.colors[e.tier] or p.muted
  rect(994,276,506,479,p.panel,7);rect(994,276,506,4,color,2)
  if n then img(e.art,1127,291,240,336)
  else rect(1127,291,240,336,p.dark,6);txt(1247,412,"?",72,p.muted,true,1);txt(1247,556,"RESTRICTED / "..e.art,17,p.muted,true,1) end
  txt(1247,641,n and e.name or "Unknown creature",23,color,true,1)
  txt(1247,674,n and (C.tiers[e.tier]:upper().."  |  "..n.." OWNED") or "Collect from infected to reveal",16,p.muted,true,1)
  for i=1,5 do txt(1010+(i-1)*96,710,C.tiers[i],12,C.colors[i],true);txt(1010+(i-1)*96,730,counts[i].."/"..#C.pools[i],13,p.text,true) end
  txt(100,775,string.format("PAGE %d / 17   |   %d DUPLICATES",math.floor((first-1)/6)+1,total-unique),15,p.muted,true)
  txt(1500,775,self.ready and "Approach a fallen infected card cache to collect." or "Collection storage unavailable; no changes saved.",14,p.muted,true,2)
  txt(800,814,"Q E / LT RT SECTION     D-PAD / ARROWS SELECT     PGUP PGDN PAGE     TAB / LB RB MAIN TAB",14,p.accent,true,1)
 end
 function r:hud(rect,txt,w,h,img,p)
  for _,m in ipairs(self.markers) do
   local x,y=m.x*w,m.y*h;local c=C.colors[C.catalog[m.id].tier]
   rect(x-3,y-10,6,6,c,2);txt(x,y,"CARD  "..math.floor(m.d).. "m",12,c,true,1)
  end
  if self.toast then
   local e=C.catalog[self.toast.id];local c=C.colors[e.tier];local x=w-320
   rect(x,95,300,92,p.panel,6);rect(x,95,3,92,c,1);img(e.art,x+10,103,54,76)
   txt(x+75,106,self.toast.new and "NEW DISCOVERY" or "CARD ACQUIRED",14,c,true)
   txt(x+75,130,e.name,16,p.text,true);txt(x+75,155,C.tiers[e.tier].."  |  +"..self.toast.count,13,p.muted,true)
  end
 end
 return r
end
return C

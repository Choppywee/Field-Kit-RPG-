-- FieldKit agriculture: sparse character-bound plots; no world actors or natives.
local A={}
-- name, price, care cycles, food yield, art, optional processed supply
A.crops={
 {"Corn",450,3,9,"corn"},{"Wheat",400,3,8,"wheat"},{"Potatoes",350,2,6,"potato"},
 {"Tomatoes",550,3,10,"tomato"},{"Carrots",300,2,5,"carrot"},{"Cotton",600,4,0,"cotton","bandage"}
}
A.animals={
 {"Chickens",850,2,8,"chicken"},{"Cattle",2500,4,19,"cow"},{"Goats",1300,3,12,"goat"},
 {"Pigs",1600,3,14,"pig"},{"Sheep",1500,3,11,"sheep"},{"Rabbits",600,2,7,"rabbit"}
}
A.maxSlots=72;A.workerCap=6;A.maxLevel=3
local function int(n,a,b)return type(n)=="number" and n==math.floor(n) and n>=a and n<=b end
-- Dedicated farm stock is sparse; legacy settlement food/water remain fallback.
A.supplies={{"SEEDS",2},{"FERTILIZER",4},{"FARM WATER",2},{"ANIMAL FEED",3}}
A.quantities={1,10,50,100}
A.thresholds={0,10,25,50,100}
A.stockCap=100000
function A.stock(s)
 return s.farmStock or {items={0,0,0,0},min={0,0,10,10},auto=false,account=0}
end
function A.payment(s)local a=A.stock(s).account;return a==1 and true or a==2 and "bank" or nil end
function A.ensure(s)
 if not s.farmStock then s.farmStock=A.stock(s) end
 return s.farmStock
end
function A.buy(s,i,n)
 if not int(i,1,4) or not int(n,1,100) then return nil end
 local a=A.stock(s);if a.items[i]+n>A.stockCap then return nil end
 local v=A.ensure(s);v.items[i]+=n;return n*A.supplies[i][2]
end
function A.available(s,i)
 local n=A.stock(s).items[i]
 return n+(i==3 and s.water or i==4 and s.food or 0)
end
local function take(s,i,n)
 if n==0 then return end
 local stock=A.stock(s);local a=math.min(n,stock.items[i])
 if a>0 then local v=A.ensure(s);v.items[i]-=a end
 if i==3 then s.water=s.water-(n-a) elseif i==4 then s.food=s.food-(n-a) end
end
-- Demand for the next care cycle only, after deployment/ready checks.
function A.demand(s)
 local d={0,0,0,0}
 for i,t in pairs(s.farm or {}) do
  if not A.ready(i,t) and (A.active(s,t) or t.care==1) then
   local w,f=A.cost(i,t);d[3]+=w;d[4]+=f
   if i<=36 then
    local left=A.def(i,t)[3]-t.progress
    if t.progress==0 and left>1 then d[1]+=1 end
    if left>1 then d[2]+=1 end
   end
  end
 end
 return d
end
-- Only one bounded purchase per eligible settlement tick; no catch-up orders.
function A.restock(s)
 local a=A.stock(s);if not a.auto then return 0 end
 local demand=A.demand(s);local cost,remaining=0,100
 for _,i in ipairs({3,4,1,2}) do
  if demand[i]>0 and a.items[i]<a.min[i] then
   local n=math.min(remaining,a.min[i]-a.items[i])
   if n>0 then cost+=A.buy(s,i,n);remaining-=n end
  end
 end
 return cost
end
function A.catalog(i)return i<=36 and A.crops or A.animals end
function A.def(i,t)return A.catalog(i)[t.kind] end
function A.tile(s,i)return s.farm and s.farm[i] end
function A.load(s,id)
 local n=0
 for _,t in pairs(s.farm or {}) do if t.worker==id then n+=1 end end
 return n
end
function A.active(s,t)return t.worker>0 and s.people[t.worker] and s.people[t.worker].left==0 and not (s.campaign and s.campaign.injured[t.worker]) end
function A.coords(i)local j=(i-1)%36;return j%6+(i>36 and 6 or 0),math.floor(j/6) end
function A.move(i,dx,dy)
 local x,y=A.coords(i);x=math.clamp(x+dx,0,11);y=math.clamp(y+dy,0,5)
 return (x>=6 and 36 or 0)+y*6+(x%6)+1
end
function A.yield(i,t)
 local d=A.def(i,t);return d[4]*t.level,d[6] and t.level or 0
end
function A.cost(i,t)
 -- Upgraded crop beds use drip irrigation on alternate care cycles.
 local water=i<=36 and t.level>=2 and t.progress%2==1 and 0 or 1
 return water,i>36 and t.level or 0
end
function A.plant(s,i,k)
 if not int(i,1,72) or not int(k,1,6) or A.tile(s,i) then return false end
 s.farm=s.farm or {};s.farm[i]={kind=k,progress=0,worker=0,level=1,care=0};return true
end
function A.assign(s,i,id)
 local t=A.tile(s,i);if not t or not int(id,0,#s.people) then return false end
 if id>0 and (s.people[id].left>0 or (s.campaign and s.campaign.injured[id]) or (t.worker~=id and A.load(s,id)>=A.workerCap)) then return false end
 t.worker=id;return true
end
function A.ready(i,t)return t.progress>=A.def(i,t)[3] end
function A.tend(s,i)
 local t=A.tile(s,i);if not t or A.ready(i,t) or t.care==1 then return false end
 t.care=1;return true
end
function A.harvest(p,i,B,storageLimit,typesLimit)
 local s=p.colony;local t=A.tile(s,i);if not t or not A.ready(i,t) then return false end
 local d=A.def(i,t);local food,goods=A.yield(i,t)
 if s.food+food>100000 then return false end
 if goods>0 then
  local stash=p.stash or {};local n=stash[d[6]] or 0
  if not B.byId[d[6]] or n+goods>storageLimit then return false end
  if n==0 then local types=0;for _ in pairs(stash) do types+=1 end;if types>=typesLimit then return false end end
  p.stash=stash;stash[d[6]]=n+goods
 end
 s.food+=food;t.progress=0;t.care=0;return true
end
function A.upgradeCost(i,t)return A.def(i,t)[2]*(t.level+1) end
function A.upgrade(s,i)
 local t=A.tile(s,i);if not t or t.level>=A.maxLevel or i>36 then return false end
 t.level+=1;return true
end
function A.breed(s,i)
 local t=A.tile(s,i);if i<=36 or not t or t.level>=A.maxLevel or not A.ready(i,t) then return false end
 local feed,water=4*t.level,2
 if A.available(s,4)<feed or A.available(s,3)<water then return false end
 take(s,4,feed);take(s,3,water);t.level+=1;t.progress=0;t.care=0;return true
end
function A.status(s,i,t)
 if not t then return "EMPTY PLOT" end
 if A.ready(i,t) then return "READY TO COLLECT" end
 local w,f=A.cost(i,t)
 if A.available(s,3)<w or A.available(s,4)<f then return "NEEDS SUPPLIES" end
 if t.care==1 then return "CARE QUEUED" end
 if t.worker>0 and s.campaign and s.campaign.injured[t.worker] then return "RECOVERING" end
 if t.worker>0 and not A.active(s,t) then return "WORKER AWAY" end
 if A.active(s,t) then return "AUTOMATED" end
 return t.care==1 and "CARE QUEUED" or "NEEDS CARE"
end
function A.tick(p,B,storageLimit,typesLimit)
 local s=p.colony;if not s.farm or not next(s.farm) then return end
 -- Rotate the priority each settlement tick so scarce water/feed does not
 -- permanently starve the same plots. A worker services at most six assigned tiles.
 for k=0,71 do
  local i=(s.step+k-1)%72+1;local t=s.farm[i]
  if t then
   local auto=A.active(s,t)
   if A.ready(i,t) then
    if auto then A.harvest(p,i,B,storageLimit,typesLimit) end
   elseif auto or t.care==1 then
    local water,food=A.cost(i,t)
    if A.available(s,3)>=water and A.available(s,4)>=food then
     take(s,3,water);take(s,4,food)
     local start=t.progress;t.progress+=1
     if i<=36 and start==0 and not A.ready(i,t) and A.stock(s).items[1]>0 then take(s,1,1);t.progress+=1 end
     if i<=36 and not A.ready(i,t) and A.stock(s).items[2]>0 then take(s,2,1);t.progress+=1 end
     t.care=0
    end
   end
  end
 end
end
function A.encode(s,lines)
 local a=s.farmStock
 if a then lines[#lines+1]="X8Z,"..(a.auto and "1" or "0")..","..table.concat(a.items,",")..","..table.concat(a.min,",")..","..a.account end
 for i=1,72 do local t=A.tile(s,i);if t then
  lines[#lines+1]=string.format("X8Y,%d,%d,%d,%d,%d,%d",i,t.kind,t.progress,t.worker,t.level,t.care)
 end end
end
function A.decode(s,line)
 if not s then return false end
 if line:sub(1,4)=="X8Z," then
  if s.farmStock then return false end
  local v={};for x in line:sub(5):gmatch("[^,]+") do v[#v+1]=tonumber(x) or -1 end
  if #v~=10 or not int(v[1],0,1) or not int(v[10],0,2) or not line:match("^X8Z,%d+,%d+,%d+,%d+,%d+,%d+,%d+,%d+,%d+,%d+$") then return false end
  local a={auto=v[1]==1,items={},min={},account=v[10]}
  for i=1,4 do
   if not int(v[i+1],0,A.stockCap) or not int(v[i+5],0,100) then return false end
   a.items[i]=v[i+1];a.min[i]=v[i+5]
  end
  s.farmStock=a;return true
 end
 local i,k,p,w,l,c=line:match("^X8Y,(%d+),(%d+),(%d+),(%d+),(%d+),(%d+)$")
 i,k,p,w,l,c=tonumber(i),tonumber(k),tonumber(p),tonumber(w),tonumber(l),tonumber(c)
 if not int(i,1,72) or not int(k,1,6) or not int(p,0,A.catalog(i)[k][3]) or not int(w,0,100) or not int(l,1,3) or not int(c,0,1) or (p==A.catalog(i)[k][3] and c~=0) or A.tile(s,i) then return false end
 s.farm=s.farm or {};s.farm[i]={kind=k,progress=p,worker=w,level=l,care=c};return true
end
function A.valid(s)
 local a=s.farmStock
 if a then
  if type(a)~="table" or type(a.auto)~="boolean" or not int(a.account,0,2) or type(a.items)~="table" or type(a.min)~="table" or #a.items~=4 or #a.min~=4 then return false end
  for i=1,4 do if not int(a.items[i],0,A.stockCap) or not int(a.min[i],0,100) then return false end end
 end
 if not s.farm then return true end
 local workers={}
 for i,t in pairs(s.farm) do
  if not int(i,1,72) or type(t)~="table" or not int(t.kind,1,6) or not int(t.progress,0,A.def(i,t)[3]) or not int(t.worker,0,#s.people) or not int(t.level,1,3) or not int(t.care,0,1) or (A.ready(i,t) and t.care~=0) then return false end
  if t.worker>0 then workers[t.worker]=(workers[t.worker] or 0)+1;if workers[t.worker]>A.workerCap then return false end end
 end
 return true
end
return A

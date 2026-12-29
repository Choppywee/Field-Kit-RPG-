-- VISE 1.2 SDK relationship-group ABI + npc_director blocking signature.
-- No global wanted edits, model swaps, unverified cop setters, or player immunity.
local L={}
local PLAYER,COMPANION=0x6F0783F5,0x880E50D5
local function validGroup(v)return type(v)=="number" and v>0 and v<=4294967295 and v~=0x252FF97D end
function L.new(host,call,log)
 local r={edges={},next=0}
 local function valid(h)return type(h)=="string" and #h==16 and host.native.handle_valid(h) end
 local function group(h)
  if not valid(h) then return nil end
  local ok,g=call("PED::GET_PED_RELATIONSHIP_GROUP_HASH","h->u32",h)
  return ok and validGroup(g) and g or nil
 end
 local function edge(other)
  if not validGroup(other) then return false end
  if r.edges[other] then return true end
  local ok=call("PED::SET_RELATIONSHIP_BETWEEN_GROUPS","i32,u32,u32->",2,r.group,other)
  local back=other==r.group or call("PED::SET_RELATIONSHIP_BETWEEN_GROUPS","i32,u32,u32->",2,other,r.group)
  if ok and back then r.edges[other]=true;return true end
  return false
 end
 function r:ready(player,clock)
  if not valid(player) then return false end
  if not self.attempted then
   self.attempted=true
   if type(host.joaat)=="function" then
    local ok,h=pcall(host.joaat,"FIELDKIT_OWNED_PARTY");if ok and type(h)=="number" then self.group=h%4294967296 end
   end
   if validGroup(self.group) and self.group~=PLAYER and self.group~=COMPANION then
    local out=buffer.create(4)
    local ok,v=call("PED::ADD_RELATIONSHIP_GROUP","u32,buf->b",self.group,out)
    self.created=ok and v==true and buffer.readu32(out,0)==self.group
   end
   log("Party loyalty: private group confirmed="..tostring(self.created==true))
  end
  if not self.created then return false end
  if clock>=self.next then
   self.next=clock+1
   local ok,h=call("PLAYER::_GET_PARTNER_PED","->h")
   self.partner=ok and valid(h) and h~=player and h or nil
   self.playerGroup=group(player)
   self.partnerGroup=self.partner and group(self.partner) or nil
  end
  -- Only our private group is modified. Neither existing team has its original
  -- relationships with the rest of the game's world changed.
  -- Do not create a friendly edge to COP/LAW/MILITARY if the player is temporarily
  -- assigned that group by a script; normal law behavior remains intact.
  local current=self.playerGroup
  if current==0xA49E591C or current==0x11CA4541 or current==0xAD7B8C13 then current=nil end
  local pgroup=self.partnerGroup
  if pgroup==0xA49E591C or pgroup==0x11CA4541 or pgroup==0xAD7B8C13 then pgroup=nil end
  return edge(self.group) and edge(PLAYER) and edge(COMPANION) and (not current or edge(current)) and (not pgroup or edge(pgroup))
 end
 function r:friendly(h,player)
  return h==player or h==self.partner
 end
 function r:apply(a,player,clock,strict)
  if not valid(a.h) then return false end
  local ready=self:ready(player,clock)
  local before=group(a.h)
  local groupOK=false
  if ready and before then
   if before==self.group then groupOK=true
   else
    if a.partyGroupOriginal==nil then a.partyGroupOriginal=before end
    if call("PED::SET_PED_RELATIONSHIP_GROUP_HASH","h,u32->",a.h,self.group) then
     a.partyGroupOwned=true;groupOK=group(a.h)==self.group;a.retask=true
    end
   end
  end
  local ok,blocked=call("PED::_GET_BLOCKING_OF_NON_TEMPORARY_EVENTS","h->b",a.h)
  local blockedOK=ok and blocked==true
  if ok and blocked==false then
   if a.partyBlockOriginal==nil then a.partyBlockOriginal=false end
   if call("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS","h,b->",a.h,true) then
    a.partyBlockOwned=true
    local read,after=call("PED::_GET_BLOCKING_OF_NON_TEMPORARY_EVENTS","h->b",a.h);blockedOK=read and after==true
   end
  end
  -- Existing civilian fallback remains usable; native law recruits require both
  -- verified protections, so unsupported runners never charge for unsafe hires.
  if not strict then return true end
  if not groupOK or not blockedOK then return false end
  local function mutual(other)
   local x,v=call("PED::GET_RELATIONSHIP_BETWEEN_PEDS","h,h->i32",a.h,other)
   local y,w=call("PED::GET_RELATIONSHIP_BETWEEN_PEDS","h,h->i32",other,a.h)
   return x and y and type(v)=="number" and type(w)=="number" and v>=1 and v<=2 and w>=1 and w<=2
  end
  local friendly=mutual(player)
  if friendly and self.partner and self.partner~=a.h then friendly=mutual(self.partner) end
  if not friendly then
   -- A native script may reset the matrix without changing the actor's group.
   -- Rebuild only the private edges on the next bounded maintenance cycle.
   self.edges={};a.retask=true
  end
  return friendly
 end
 function r:clearIfHostile(a,player,owned)
  local hostile=false
  for _,h in ipairs({player,self.partner}) do
   if valid(h) and h~=a.h then
    local ok,v=call("PED::IS_PED_IN_COMBAT","h,h->b",a.h,h)
    if ok and v==true then hostile=true;break end
   end
  end
  if a.task=="fight" and (self:friendly(a.target,player) or (owned and owned(a.target))) then hostile=true end
  if hostile or a.retask then
   call("TASK::CLEAR_PED_TASKS","h,b->",a.h,false)
   a.task=nil;a.target=nil;a.nextTask=0;a.retask=nil
  end
  return hostile
 end
 function r:restore(a)
  if not valid(a.h) then return end
  if a.partyGroupOwned and a.partyGroupOriginal and group(a.h)==self.group then
   call("PED::SET_PED_RELATIONSHIP_GROUP_HASH","h,u32->",a.h,a.partyGroupOriginal)
  end
  if a.partyBlockOwned then
   local ok,v=call("PED::_GET_BLOCKING_OF_NON_TEMPORARY_EVENTS","h->b",a.h)
   if ok and v==true then call("PED::SET_BLOCKING_OF_NON_TEMPORARY_EVENTS","h,b->",a.h,false) end
  end
  a.partyGroupOwned=nil;a.partyBlockOwned=nil;a.partyGroupOriginal=nil;a.partyBlockOriginal=nil
 end
 return r
end
return L

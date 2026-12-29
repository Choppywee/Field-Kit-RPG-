-- Shop weapon purchases share the verified loot grant mode. A native grant
-- acknowledgement is not proof of delivery. Retain the receipt until settled.
local P={}
function P.new(cb)
 if cb.call then
  local call=cb.call
  local native={
valid=function(h) local a,b=call("WEAPON::IS_WEAPON_VALID","u32->b",h);return a and b==true end,
owned=function(h)
local a,b=call("WEAPON::IS_PED_CARRYING_WEAPON","h,u32->b",cb.player(),h)
local c,d=call("WEAPON::HAS_PED_GOT_WEAPON","h,u32,i32,b->b",cb.player(),h,0,false)
if a and b==true or c and d==true then return true end
local inv=cb.inventoryId();local id=cb.characterInventoryId()
if not inv and not id then return nil end
local uncertain=false
for _,v in ipairs({inv or id,id or inv}) do
local ok,n=call("INVENTORY::_INVENTORY_GET_ITEM_QUANTITY_WITH_ITEMID","i32,u32,b->u64",v,h,false);n=tonumber(n)
if not ok or not n or n<0 then uncertain=true elseif n>0 then return true end
end
if not uncertain and a and c and b==false and d==false then return false end
end,
give=function(p,h)return call("VISE::_GIVE_ITEM_TO_PED","h,u32,i32,i32->i32",p,h,1,2) end,
  }
  cb.valid=native.valid;cb.owned=native.owned;cb.give=native.give
 end
 local s={jobs={}}
 function s:begin(item,ped,key)
  self.job=self.jobs[key]
  if self.job then cb.notice("Wait for pending weapon purchase");return end
  local has=cb.owned(item.hash)
  if has==true then cb.notice("Already owned");return elseif has==nil then cb.notice("Weapon ownership unavailable");return end
  if not cb.valid(item.hash) then cb.notice("Weapon cannot be verified");return end
  local receipt=cb.debit(item.price);if not receipt then return end
  local a,result=cb.give(ped,item.hash)
  self.job={hash=item.hash,ped=ped,key=key,remaining=8,label=item.label,price=item.price,receipt=receipt,explicit=a and result==0}
  self.jobs[key]=self.job
  cb.log(("Weapon shop %08X mode=2 grant=%s result=%s"):format(item.hash,tostring(a),tostring(result)))
  self:tick(0,ped,key)
  if self.job then cb.notice("Purchase submitted; verifying game inventory") end
 end
 function s:tick(dt,ped,key)
  local q=self.jobs[key];self.job=q;if not q then return end
  -- Same character/save, even if respawn changed the ped handle.
  q.ped=ped;q.receipt.ped=ped
  local owned=cb.owned(q.hash)
  if owned==true then
   self.jobs[key]=nil;self.job=nil;cb.delivered(q.hash,q.price);cb.notice(q.label.." purchased");return
  end
  q.remaining=q.remaining-math.min(dt,.25)
  if owned==false and (q.explicit or q.remaining<=0) then
   self.jobs[key]=nil;self.job=nil;local refunded=cb.refund(q.receipt)
   local msg=refunded and "Weapon not delivered; payment refunded" or "Weapon delivery failed; refund unconfirmed, check balance"
   cb.notice(msg);cb.log(("Weapon shop %08X: %s"):format(q.hash,msg))
  elseif q.remaining<=0 and not q.warned then
   q.warned=true;cb.notice("Weapon ownership readback unavailable; purchase held for verification")
  end
 end
 return s
end
return P

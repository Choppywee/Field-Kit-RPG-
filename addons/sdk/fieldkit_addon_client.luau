-- Optional cooperative adapter for a separately installed VISE package.
-- Copy into your own package scripts/lib; load from your entry with
-- require("@/fieldkit_addon_client").connect(vise, metadata, read, apply).
-- It does not grant access to FieldKit inventory, saves, natives or UI.
local C={}
function C.connect(vise,meta,read,apply)
 if not vise.events or type(vise.events.on)~="function" or type(vise.events.emit)~="function" then return false end
 if type(meta)~="table" or type(meta.id)~="string" or #meta.id>48 or not meta.id:match("^[a-z0-9][a-z0-9._%-]*$") or type(meta.name)~="string" or #meta.name>48 or meta.name:find("[^ -~]") or type(meta.version)~="string" or not meta.version:match("^%d+%.%d+%.%d+$") then return false end
 local scan,seen,count
 local function value()local ok,v=pcall(read);return ok and type(v)=="boolean" and v or false end
 local function emit(p)pcall(vise.events.emit,"fieldkit.addons.v1.response",p)end
 local ok,token=pcall(vise.events.on,"fieldkit.addons.v1.request",function(p)
  if type(p)~="table" or p.api~=1 or type(p.token)~="string" or #p.token>48 then return end
  if p.kind=="scan" then
   if scan~=p.token then scan=p.token;seen={};count=0 end
   emit({kind="announce",api=1,token=scan,id=meta.id,name=meta.name,version=meta.version,capability="toggle",enabled=value()})
  elseif p.kind=="set" and scan and p.token==scan and p.id==meta.id and type(p.enabled)=="boolean" and type(p.nonce)=="string" and #p.nonce<=80 and not seen[p.nonce] and count<16 then
   seen[p.nonce]=true;count=count+1;local success,accepted=pcall(apply,p.enabled)
   local actual=value()
   emit({kind="ack",api=1,token=scan,id=meta.id,nonce=p.nonce,accepted=success and accepted==true and actual==p.enabled,enabled=actual})
  end
 end)
 return ok and type(token)=="number" and token>0
end
return C

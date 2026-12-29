local C=dofile("addons/sdk/fieldkit_addon_client.luau")
local cb,events,enabled,calls=nil,{},false,0
local host={events={on=function(name,fn)assert(name=="fieldkit.addons.v1.request");cb=fn;return 1 end,emit=function(name,p)events[#events+1]={name,p};return 1 end}}
assert(not C.connect({}, {},function()end,function()end))
assert(C.connect(host,{id="test_addon",name="Test Addon",version="1.0.0"},function()return enabled end,function(v)calls=calls+1;if v==false then return false end;enabled=v;return true end))
cb({kind="set",api=1,id="test_addon",token="scan",nonce="1",enabled=true});assert(calls==0)
cb({kind="scan",api=1,token="scan"});assert(events[1][2].enabled==false)
cb({kind="set",api=1,id="other",token="scan",nonce="1",enabled=true});assert(calls==0)
cb({kind="set",api=1,id="test_addon",token="old",nonce="1",enabled=true});assert(calls==0)
cb({kind="set",api=1,id="test_addon",token="scan",nonce="1",enabled=true});assert(calls==1 and enabled and events[2][2].accepted)
cb({kind="set",api=1,id="test_addon",token="scan",nonce="1",enabled=true});assert(calls==1)
cb({kind="set",api=1,id="test_addon",token="scan",nonce="2",enabled=false});assert(calls==2 and enabled and events[3][2].accepted==false)
cb({kind="set",api=1,id="test_addon",token="scan",nonce="1",enabled=true});assert(calls==2)
print("PASS 2.0 developer cooperative adapter: scan, targeted state, invalid/stale/duplicate commands and refused change")

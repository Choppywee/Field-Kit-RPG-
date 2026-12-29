"""Run actual main-script tick/render integration against the existing mock VISE
host. Use a Luau CLI if supplied. --lua53 uses temporary mechanical syntax
conversion and minimal Luau library shims with texlua; no game code is changed.
"""
import argparse,re,subprocess,tempfile
from pathlib import Path
root=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser()
parser.add_argument("--lua53",action="store_true")
parser.add_argument("--exe",default=None)
parser.add_argument("--preview",action="store_true")
parser.add_argument("--gear",action="store_true")
a=parser.parse_args()
def longstr(s):
    sep="===="
    while "]"+sep+"]" in s:sep+="="
    return "["+sep+"[\n"+s+"]"+sep+"]"
def convert(s,name):
    if name=="fieldkit_backpack":
        s=s.replace("local hash=if h then tonumber(h,16) else nil","local hash=h and tonumber(h,16) or nil")
        s=s.replace('for line in string.gmatch(s,"[^\\n]+") do\n','for line in string.gmatch(s,"[^\\n]+") do\n do\n',1)
        s=s.replace('    end\n    local lootCount,ordinary=0,0','    end\n ::next_line::\n    end\n    local lootCount,ordinary=0,0',1)
        s=re.sub(r'\bcontinue\b','goto next_line',s)
    elif name=="fieldkit_progress":
        s=s.replace('for _,def in ipairs(defs) do\n                local rank','for _,def in ipairs(defs) do\n do\n                local rank',1)
        s=s.replace('else self.status[def.i]="READBACK UNCERTAIN"; continue end','else self.status[def.i]="READBACK UNCERTAIN"; goto next_def end',1)
        s=s.replace('            end\n            for _,def in ipairs(globals) do','            end\n ::next_def::\n            end\n            for _,def in ipairs(globals) do',1)
        s=s.replace('for h in pairs(handles) do\n            if sampled','for h in pairs(handles) do\n do\n            if sampled',1)
        s=s.replace('        end\n        -- Bounded state even across dense crowds','        end\n ::next_handle::\n        end\n        -- Bounded state even across dense crowds',1)
        s=re.sub(r'\bcontinue\b','goto next_handle',s)
    elif name=="main":
        # Two loops over the native fallback's fixed setting schema.
        pat=r'(        for _,r in ipairs\((?:group|g)\) do\n)'
        s=re.sub(pat,r'\1do\n',s)
        s=s.replace('then continue end','then goto next_setting end')
        s=s.replace('            table.insert(values,v)\n        end','            table.insert(values,v)\nend\n::next_setting::\n        end',1)
        s=s.replace('        end\n    end\n    local nativeActionCount=','end\n::next_setting::\n        end\n    end\n    local nativeActionCount=',1)
    # For these sources compound assignments have simple identifier/property lvalues.
    s=re.sub(r'\b([A-Za-z_]\w*(?:\.[A-Za-z_]\w*|\[[^\[\]\r\n]*\])*)\s*(\.\.|[+*/%^-])=',lambda m:m[1]+"="+m[1]+m[2],s)
    return s
shim=r'''
loadstring=load
function getfenv()return _G end
function setfenv(f,e)
    local n=debug.getupvalue(f,1)
    if n=="_ENV" then debug.setupvalue(f,1,e) end
    return f
end
math.clamp=function(n,a,b)return math.max(a,math.min(b,n)) end
math.round=function(n)return n>=0 and math.floor(n+.5) or math.ceil(n-.5) end
math.atan2=math.atan
table.clone=function(t)local n={};for k,v in pairs(t) do n[k]=v end;return n end
table.find=function(t,v)for i,x in ipairs(t) do if x==v then return i end end end
buffer={}
function buffer.create(len)return {s=string.rep("\0",len)} end
function buffer.writestring(b,offset,s,len)
    s=s:sub(1,len or #s);b.s=b.s:sub(1,offset)..s..b.s:sub(offset+#s+1)
end
function buffer.readstring(b,offset,len)return b.s:sub(offset+1,offset+len) end
function buffer.copy(dst,doff,src,soff,len)buffer.writestring(dst,doff,buffer.readstring(src,soff or 0,len or #src.s)) end
function buffer.readu8(b,o)return b.s:byte(o+1) end
for name,fmt in pairs({u32="<I4",i32="<i4",f32="<f"}) do
    buffer["read"..name]=function(b,o)return (string.unpack(fmt,b.s,o+1)) end
    buffer["write"..name]=function(b,o,v)buffer.writestring(b,o,string.pack(fmt,v)) end
end
'''
mods={p.stem:p.read_text() for p in (root/"scripts/lib").glob("*.luau")}
mods["main"]=(root/"scripts/fieldkit_inventory.luau").read_text()
host=(root/"tests/mock_host.luau").read_text()
# Retain the actual mock native implementations + step/render harness, not the
# older regression scenarios, which run separately via run_tests.py.
host=host[:host.index("for i=1,25 do step() end")]
host+="\n(function()\n"+(root/"tests/unified_host_cases.luau").read_text()+"\n"+(root/"tests/equip_open_cases.luau").read_text()+"\n"+(root/"tests/companion_host_cases.luau").read_text()+"\n"+(root/"tests/ammo_upgrade_host_cases.luau").read_text()+"\n"+(root/"tests/multi_upgrade_host_cases.luau").read_text()+"\n"+(root/"tests/auto_ammo_host_cases.luau").read_text()+"\n"+(root/"tests/weapon_loot_host_cases.luau").read_text()+"\n"+(root/"tests/equipment_host_cases.luau").read_text()+"\n"+(root/"tests/store_host_cases.luau").read_text()+"\n"+(root/"tests/fracture_host_cases.luau").read_text()+"\n"+(root/"tests/medical_garage_host_cases.luau").read_text()+"\n"+(root/"tests/research_host_cases.luau").read_text()+"\n"+(root/"tests/expanded_medical_host_cases.luau").read_text()+"\n"+(root/"tests/implant_host_cases.luau").read_text()+"\n"+(root/"tests/story_ui_host_cases.luau").read_text()+"\n"+(root/"tests/contracts_host_cases.luau").read_text()+"\n"+(root/"tests/radiation_host_cases.luau").read_text()+"\n"+(root/"tests/endgame153_host_cases.luau").read_text()+"\nend)()\n"
# Reuse the existing ambient-native fixture without rerunning its historical scenarios.
original=(root/"tests/mock_host.luau").read_text()
start=original.index('do\n    local O=mod("fieldkit_outbreak")')
stop=original.index('    observe(60,true)',start)
if not a.gear:
    host+="\n;(function()\n"+original[start:stop]+(root/"tests/faction_host_cases.luau").read_text()+"\nend)()\n"
if a.gear: host=host[:host.index("(function()\n-- Appended to the existing mock")]+(root/"tests/gear_host_cases.luau").read_text()+"\n"+(root/"tests/colony_host_cases.luau").read_text()+"\n"+(root/"tests/addons_host_cases.luau").read_text()
if a.lua53:
    mods={k:convert(v,k) for k,v in mods.items()}
    host=convert(host,"host")
src=(shim if a.lua53 else "")+"\nlocal CAPTURE_PREVIEW="+("true" if a.preview else "false")+"\nlocal SOURCES={\n"+",\n".join("["+longstr(k)+"]="+longstr(v) for k,v in mods.items())+"\n}\n"+host
with tempfile.TemporaryDirectory() as d:
    p=Path(d)/"unified_tests.lua"
    # Long strings as literal keys need a space after opening bracket.
    p.write_text(src.replace("[[====[","[ [====["))
    subprocess.run([a.exe or ("texlua" if a.lua53 else "luau"),str(p)],check=True)

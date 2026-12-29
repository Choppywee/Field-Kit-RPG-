"""Compare FieldKit's explicit canonical native names and host ABI structs with
a user-supplied VISE 1.2 SDK ZIP. No game/native invocation is performed.
Usage: python tests/audit_vise_sdk.py /path/to/VISE-Developer-SDK-1.2.0-windows-x64.zip
"""
from pathlib import Path
import json, re, sys, zipfile
root=Path(__file__).resolve().parents[1]
with zipfile.ZipFile(sys.argv[1]) as z:
    files=z.namelist()
    def read(suffix): return z.read(next(p for p in files if p.endswith(suffix))).decode()
    profile=json.loads(read("profiles/natives.1.0.2.1.json"))
    known={n["name"] for n in profile["natives"]}
    builtins="\n".join(z.read(p).decode(errors="replace") for p in files if p.endswith(("include/vise_builtins.hpp","include/vise_story.hpp","README.md")) or ("/scripts/lib/" in p and p.endswith(".luau")))
    new=read("include/vise.h")
    old=(root/"native/include/vise.h").read_text()
names=set()
for p in (root/"packages/fieldkit_inventory/scripts").rglob("*.luau"):
    names.update(re.findall(r'["\']([A-Z][A-Z0-9_]*::[A-Z_][A-Z0-9_]*)["\']',p.read_text()))
missing=[n for n in sorted(names) if n not in known and n not in builtins]
assert not missing,missing
for typ in ("vise_host_api_v1","vise_native_ctx_v1","vise_plugin_info_v1"):
    def struct(s):
        body=re.search(r'typedef struct '+typ+r'\s*\{(.*?)\}\s*\w+\s*;',s,re.S).group(1)
        return "".join(re.sub(r'/\*.*?\*/|//[^\n]*','',body,flags=re.S).split())
    assert struct(old)==struct(new),typ
assert re.search(r'#define VISE_ABI_MAJOR 1\b',new) and re.search(r'#define VISE_ABI_MINOR 11\b',new)
print(f"PASS VISE 1.2 SDK: {len(names)} explicit native names in profile/helper declarations; three matching ABI structs (1.10/1.11). Not a complete signature or live-native check.")

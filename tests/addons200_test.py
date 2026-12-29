from pathlib import Path
import copy, json, tempfile, shutil, hashlib, sys
root=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root/'tools'))
import prepare_addons as a
maps=a.glyphs(root)
raw=a.read_json(root/'addons/supply_workshop.json')
compiled=a.validate(raw,maps)
assert compiled['id']=='fieldkit.supply_workshop' and len(compiled['recipes'])==1
assert a.compile_registry(root)[0]==(root/a.REGISTRY).read_bytes()
def reject(fn):
    try:fn()
    except (ValueError,TypeError,KeyError):return
    raise AssertionError('invalid input accepted')
for change in (
    {'schema':'fieldkit.addon.v2'}, {'id':'../other'}, {'id':'fieldkit_inventory'},
    {'version':'1;os.execute("bad")'}, {'name':{'en':'missing locales'}}, {'script':'evil.luau'},
    {'recipes':[{'id':'bad','name':raw['recipes'][0]['name'],'inputs':{'ammo_cache':1},'output':{'medkit':1}}]},
    {'recipes':[{'id':'bad','name':raw['recipes'][0]['name'],'inputs':{'bandage':3},'output':{'diamond':1}}]},
    {'recipes':[{'id':'bad','name':raw['recipes'][0]['name'],'inputs':{'bandage':3},'output':{'bandage':1}}]},
    {'recipes':[{'id':'bad','name':raw['recipes'][0]['name'],'inputs':{'water':True},'output':{'ration':1}}]},
    {'recipes':[raw['recipes'][0]]*5},
):
    m=copy.deepcopy(raw);m.update(change);reject(lambda m=m:a.validate(m,maps))
m=copy.deepcopy(raw);m['name']['en']='bad\nname';reject(lambda:a.validate(m,maps))
m=copy.deepcopy(raw);m['name']['zh-CN']='🦄';reject(lambda:a.validate(m,maps))
with tempfile.TemporaryDirectory() as tmp:
    d=Path(tmp)
    (d/'addons').mkdir();(d/'installer').mkdir()
    target=d/a.REGISTRY;target.parent.mkdir(parents=True)
    for f in (root/a.REGISTRY).parent.glob('fieldkit_glyphs_*.luau'):shutil.copy2(f,target.parent)
    target.write_bytes((root/a.REGISTRY).read_bytes())
    manifest=d/'installer/manifest.json';old=target.read_bytes()
    manifest.write_text(json.dumps({'version':'2.1.0','files':[{'path':a.REGISTRY,'bytes':len(old),'sha256':hashlib.sha256(old).hexdigest()},{'path':'unchanged','bytes':10,'sha256':'untouched'}]}))
    shutil.copy2(root/'addons/supply_workshop.json',d/'addons/one.json')
    a.update(d);assert target.read_bytes()==old
    before=manifest.read_bytes()
    shutil.copy2(d/'addons/one.json',d/'addons/duplicate.json')
    reject(lambda:a.update(d));assert manifest.read_bytes()==before and target.read_bytes()==old
    (d/'addons/duplicate.json').unlink()
    (d/'addons/bad.json').write_text('{"id":"x","id":"y"}')
    reject(lambda:a.update(d));assert manifest.read_bytes()==before and target.read_bytes()==old
    (d/'addons/bad.json').unlink()
    (d/'addons/one.json').unlink()
    a.update(d);assert b'return {}' in target.read_bytes()
    m=json.loads(manifest.read_text());assert m['files'][1]['sha256']=='untouched'
    assert m['files'][0]['sha256']==hashlib.sha256(target.read_bytes()).hexdigest()
    (d/'addons/evil.json').write_text('x'*16385);reject(lambda:a.update(d))
    (d/'addons/evil.json').unlink()
    for i in range(9):(d/'addons'/f'{i}.json').write_text('{}')
    reject(lambda:a.update(d))
rows=(root/'packages/fieldkit_inventory/scripts/lib/fieldkit_locale180.luau').read_text().split('local rows=[=[\n')[1].split('\n]=]')[0].splitlines()
actual={line.split('\t')[0].upper() for line in rows}
new=[line.split('\t') for line in (root/'tools/addons_locale200.tsv').read_text().splitlines()]
assert all(len(line)==8 and line[0].upper() in actual for line in new)
import re
for key in re.findall(r'cb\.notice\("([^"]+)"\)',(root/'packages/fieldkit_inventory/scripts/lib/fieldkit_addons.luau').read_text()):assert key.upper() in actual,key
assert (root/'addons/sdk/fieldkit_addon_client.luau').is_file()
assert len((root/a.REGISTRY).read_bytes())<=a.MAX_REGISTRY
print(f'PASS 2.0 add-on compiler: strict schema, limits, duplicate IDs/keys, invalid glyphs, unsafe output, atomic refusal, exact manifest ownership, {len(new)} eight-language keys, single bounded registry')

import subprocess
subprocess.run(["texlua", str(root/"tests/addons_client_test.lua")],cwd=root,check=True)

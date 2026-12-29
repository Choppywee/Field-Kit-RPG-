"""Validate JSON-only FieldKit add-ons and generate a single data-only registry.
No mod code is run or imported. Run from the extracted release before Setup.
"""
from pathlib import Path
import argparse, hashlib, json, re, os, tempfile
ROOT=Path(__file__).resolve().parents[1]
REGISTRY='packages/fieldkit_inventory/scripts/lib/fieldkit_addons_registry.luau'
LOCALES=('en','zh-CN','de','es','fr','ru','zh-TW','zh-HK')
OPTIONAL_LOCALE='ko-KR'
IDS=re.compile(r'[a-z0-9][a-z0-9._-]{0,47}\Z')
DESTINATIONS={'settlement':{'food','water'},'farm':{'seeds','fertilizer','farm_water','animal_feed'}}
SUPPLIES={'ration','snack','water','bandage','medkit','battery','tourniquet','ammo_cache'}
MAX_ADDONS=8
MAX_RECIPES=4
MAX_JSON=16384
MAX_REGISTRY=65536
SCHEMA='fieldkit.addon.v1'
def err(message):raise ValueError(message)
def unique_pairs(pairs):
    d={}
    for k,v in pairs:
        if k in d:err(f'duplicate JSON key: {k}')
        d[k]=v
    return d
def read_json(path):
    if path.is_symlink() or not path.is_file() or path.stat().st_size>MAX_JSON:err('not a regular JSON file or exceeds 16 KiB')
    return json.loads(path.read_text(encoding='utf-8-sig'),object_pairs_hook=unique_pairs,parse_constant=lambda _:err('non-finite number'))
def exact_keys(x,keys):
    if not isinstance(x,dict) or set(x)!=set(keys):err(f'expected exactly: {", ".join(keys)}')
def identifier(x):
    if not isinstance(x,str) or not IDS.fullmatch(x) or x in ('fieldkit_inventory','fieldkit','vise'):err('invalid or reserved identifier')
    return x
def glyphs(root):
    path=root/'packages/fieldkit_inventory/scripts/lib'
    return {loc:set(map(int,re.findall(r'\[(\d+)\]=', (path/f'fieldkit_glyphs_{region}.luau').read_text()))) for loc,region in zip(LOCALES+(OPTIONAL_LOCALE,),('sc','sc','sc','sc','sc','sc','tw','hk','ko')) if (path/f'fieldkit_glyphs_{region}.luau').is_file()}
def localized(x,maxlen,maps):
    locales=LOCALES+(OPTIONAL_LOCALE,) if isinstance(x,dict) and OPTIONAL_LOCALE in x else LOCALES
    exact_keys(x,locales)
    result=[]
    for loc in locales:
        v=x[loc]
        if not isinstance(v,str) or not v.strip() or len(v)>maxlen or len(v.encode('utf-8'))>maxlen*3 or any(ord(c)<32 or ord(c)==127 for c in v):err(f'invalid text in {loc}')
        # Only supported glyphs: guarantees safe raster fallback for authored text.
        unsupported={c for c in v if ord(c) not in maps[loc]}
        if unsupported:err(f'unsupported glyphs in {loc}: {"".join(sorted(unsupported))}')
        result.append(v)
    return result
def count(n,lo,hi):
    if type(n)!=int or not lo<=n<=hi:err('quantity outside allowed range')
    return n
def validate(m,maps):
    exact_keys(m,('schema','id','version','name','description','recipes'))
    if m['schema']!=SCHEMA:err('unsupported API schema')
    id=identifier(m['id'])
    if not isinstance(m['version'],str) or not re.fullmatch(r'\d{1,4}\.\d{1,4}\.\d{1,4}',m['version']):err('version must use X.Y.Z')
    recipes=m['recipes']
    if not isinstance(recipes,list) or len(recipes)>MAX_RECIPES:err('maximum 4 recipes per add-on')
    ids=set();rr=[]
    for recipe in recipes:
        exact_keys(recipe,('id','name','inputs','output','destination') if isinstance(recipe,dict) and 'destination' in recipe else ('id','name','inputs','output'))
        dest=recipe.get('destination')
        if 'destination' in recipe and (not isinstance(dest,str) or dest not in DESTINATIONS):err('unsupported recipe destination')
        rid=identifier(recipe['id'])
        if rid in ids:err('duplicate recipe ID')
        ids.add(rid)
        inp=recipe['inputs'];out=recipe['output']
        if not isinstance(inp,dict) or not 1<=len(inp)<=3 or not set(inp)<=SUPPLIES:err('1–3 approved input items required')
        if not isinstance(out,dict) or len(out)!=1 or not set(out)<=(DESTINATIONS[dest] if dest else SUPPLIES) or (not dest and set(inp)&set(out)):err('one approved, distinct output required')
        ins=[[k,count(v,1,10)] for k,v in sorted(inp.items())]
        k,v=next(iter(out.items()));qty=count(v,1,5)
        if qty>=sum(x[1] for x in ins):err('output quantity must be lower than total input quantity')
        rr.append({'id':rid,'name':localized(recipe['name'],44,maps),'inputs':ins,'output':[k,qty]})
        if dest:rr[-1]['destination']=dest
    return {'id':id,'version':m['version'],'fingerprint':hashlib.sha256(json.dumps(m,ensure_ascii=False,sort_keys=True,separators=(',',':')).encode()).hexdigest(),
            'name':localized(m['name'],44,maps),'description':localized(m['description'],100,maps),'recipes':rr}
def lua(x):
    # Emit only scalar/table literals. JSON escaped strings are a valid Lua subset
    # for approved printable glyphs; no long-string, raw source or interpolated code.
    if isinstance(x,str):return json.dumps(x,ensure_ascii=False)
    if type(x)==int:return str(x)
    if isinstance(x,list):return '{'+','.join(lua(v) for v in x)+'}'
    if isinstance(x,dict):return '{'+','.join('['+lua(k)+']='+lua(v) for k,v in x.items())+'}'
    raise ValueError('unexpected value')
def compile_registry(root):
    folder=root/'addons'
    if not folder.is_dir() or folder.is_symlink():err('missing or linked addons folder')
    paths=sorted(folder.glob('*.json'),key=lambda p:p.name.casefold())
    if len(paths)>MAX_ADDONS:err('maximum 8 JSON manifests in addons folder')
    maps=glyphs(root);rows=[];seen=set()
    for p in paths:
        # Refuse the entire compilation, retain the previous registry on any error.
        try:
            m=validate(read_json(p),maps)
            if m['id'] in seen:err('duplicate add-on ID')
            seen.add(m['id']);rows.append(m)
        except (ValueError,UnicodeError,OSError,RecursionError) as e:err(f'{p.name}: {e}')
    data=('-- Generated from validated JSON; never put executable code here.\nreturn '+lua(rows)+'\n').encode('utf-8')
    if len(data)>MAX_REGISTRY:err('registry exceeds 64 KiB')
    return data,rows
def atomic_write(path,data):
    with tempfile.NamedTemporaryFile(dir=path.parent,prefix='.fieldkit-addon-',delete=False) as f:f.write(data);tmp=Path(f.name)
    try:os.replace(tmp,path)
    finally:
        if tmp.exists():tmp.unlink()
def update(root):
    data,rows=compile_registry(root)
    target=root/REGISTRY;mp=root/'installer/manifest.json'
    if target.is_symlink() or mp.is_symlink():err('linked target refused')
    if not target.is_file() or not mp.is_file():err('extract the full FieldKit 2.0.0+ package')
    current=target.read_bytes();old_manifest=mp.read_bytes();manifest=json.loads(old_manifest)
    if manifest.get('version') not in ('2.0.0','2.0.1','2.1.0','2.1.1','2.2.0','2.2.1','2.3.0'):err('incompatible FieldKit package')
    if manifest.get('version') not in ('2.2.0','2.2.1','2.3.0') and any('destination' in recipe for row in rows for recipe in row['recipes']):err('settlement/farm destinations require FieldKit 2.2.0')
    entries=[e for e in manifest['files'] if e['path']==REGISTRY]
    if len(entries)!=1:err('registry not owned by installer manifest')
    entry=entries[0]
    if entry['sha256']!=hashlib.sha256(current).hexdigest() or entry['bytes']!=len(current):err('registry does not match current manifest; restore verified release')
    entry.update(bytes=len(data),sha256=hashlib.sha256(data).hexdigest())
    new_manifest=(json.dumps(manifest,indent=1)+'\n').encode()
    atomic_write(target,data)
    try:atomic_write(mp,new_manifest)
    except BaseException:
        atomic_write(target,current);raise
    print(f'Prepared {len(rows)} add-on(s), {sum(len(row["recipes"]) for row in rows)} recipe(s), one {len(data)}-byte registry. Run FieldKit_Setup.bat to install/update.')
if __name__=='__main__':
    ap=argparse.ArgumentParser();ap.add_argument('--check',action='store_true')
    a=ap.parse_args()
    try:
        if a.check:
            b,r=compile_registry(ROOT);print(f'VALID: {len(r)} add-on(s), {len(b)} bytes')
        else:update(ROOT)
    except (ValueError,OSError,KeyError,TypeError,RecursionError) as e:raise SystemExit(f'Add-ons refused: {e}')

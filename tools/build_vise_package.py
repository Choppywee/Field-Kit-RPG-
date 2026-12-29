"""Assemble the current packaged checkout into a clean installer staging folder.

Preserve the package ID, shared artwork, prior exact legacy-removal list and
native plugins. No user soundtrack files, development caches or save data.
Usage: python tools/build_vise_package.py /absolute/new/staging/folder
"""
import hashlib,json,shutil,sys
from pathlib import Path
root=Path(__file__).resolve().parents[1]
out=Path(sys.argv[1]).resolve()
if out.exists(): raise SystemExit("Destination must not exist")
if root in out.parents: raise SystemExit("Stage outside the development directory")
out.mkdir(parents=True)
ignore=shutil.ignore_patterns('__pycache__','*.pyc','*.obj','*.o','*.exe','*.tmp','*.pdb','*.mp3','.data')
for p in sorted(root.glob("*.md")):shutil.copy2(p,out/p.name)
shutil.copy2(root/'FieldKit_Setup.bat',out/'FieldKit_Setup.bat')
shutil.copy2(root/'FieldKit_Prepare_Addons.bat',out/'FieldKit_Prepare_Addons.bat')
for d in ('installer','native','tests','tools','docs','scripts','packages','addons'):
    shutil.copytree(root/d,out/d,ignore=ignore)
pkg=out/'packages/fieldkit_inventory'
mod=json.loads((pkg/'vise.mod.json').read_text())
assert mod['id']=='fieldkit_inventory'
assert all((pkg/p).is_file() for p in mod['plugins'])
files=sorted(p for d in ('scripts','packages') for p in (out/d).rglob('*') if p.is_file())
entries=[{"path":p.relative_to(out).as_posix(),"sha256":hashlib.sha256(p.read_bytes()).hexdigest(),"bytes":p.stat().st_size} for p in files]
old=json.loads((root/'installer/manifest.json').read_text())
paths={e['path'] for e in entries}
legacy=sorted((set(old['legacyFiles'])|{x['path'] for x in old['files'] if not x['path'].lower().endswith('.mp3')})-paths)
(out/'installer/manifest.json').write_text(json.dumps({"format":1,"version":mod['version'],"files":entries,"legacyFiles":legacy},indent=1)+'\n')
package_count=sum(p.is_file() for p in pkg.rglob('*'))
assert package_count+20<=256
assert all(p.stat().st_size<=262144 for p in (pkg/'scripts').rglob('*.luau'))
assert not any(p.suffix.lower()=='.mp3' for p in files)
print(f"Staged {mod['version']}: {len(files)} payload paths, {package_count} TOTAL package files, {len(legacy)} legacy removals")

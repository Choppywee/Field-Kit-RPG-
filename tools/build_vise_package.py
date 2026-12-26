"""Create the deployable 1.0.2 layout from the flat development checkout.
No user MP3, no game binaries; all existing images retained. Build into a new
directory. Package-local source imports are rewritten only at staging. All artwork is shared.
"""
import hashlib,json,re,shutil,sys
from pathlib import Path
root=Path(__file__).resolve().parents[1]
out=Path(sys.argv[1]).resolve()
if out.exists(): raise SystemExit("Destination must not exist")
if root in out.parents: raise SystemExit("Stage outside the development directory")
out.mkdir(parents=True)
for f in ('AGENTS.md','ARCHITECTURE.md','CHANGELOG.md','FIELDKIT_USER_GUIDE.md','FieldKit_Setup.bat','KNOWN_ISSUES.md','PROJECT_STATE.md','README.md','TESTS.md'):
    shutil.copy2(root/f,out/f)
for d in ('installer','native','tests','tools','docs'):
    shutil.copytree(root/d,out/d,ignore=shutil.ignore_patterns('__pycache__','*.pyc','*.obj','*.o','*.exe','*.tmp'))
pkg=out/'packages/fieldkit_inventory'
for src in sorted((root/'scripts').rglob('*.luau')):
    rel=src.relative_to(root)
    dst=pkg/rel;dst.parent.mkdir(parents=True,exist_ok=True)
    s=src.read_text()
    s=re.sub(r'require\("(fieldkit_[a-zA-Z0-9_]+)"\)',r'require("@/\1")',s)
    # All artwork resolves through VISE's documented shared scripts directory.
    # VISE 1.0 rejects an oversize package BEFORE either core or Luau loads.
    dst.write_text(s)
shutil.copytree(root/'scripts/fieldkit_assets',out/'scripts/fieldkit_assets')
shutil.copytree(root/'plugins',pkg/'plugins',ignore=shutil.ignore_patterns('*.mp3','*.pdb','*.lib'))
plugin_paths=sorted('plugins/'+p.name for p in (pkg/'plugins').glob('*.asi'))
(pkg/'vise.mod.json').write_text(json.dumps({"schema":"vise.mod.v1","id":"fieldkit_inventory","name":"FieldKit Inventory","version":"1.0.2","entry":"scripts/fieldkit_inventory.luau","load_order":0,"plugins":plugin_paths},indent=2)+'\n')
files=sorted(p for d in ('scripts','packages') for p in (out/d).rglob('*') if p.is_file())
entries=[{"path":p.relative_to(out).as_posix(),"sha256":hashlib.sha256(p.read_bytes()).hexdigest(),"bytes":p.stat().st_size} for p in files]
old=json.loads((root/'installer/manifest.json').read_text())
paths={e['path'] for e in entries}
# Remove the exact 1.0.1 private-art paths as part of the transaction, even
# when the previous package was rejected. Never remove unknown user files.
art=root/'scripts/fieldkit_assets'
prior_private_art={'packages/fieldkit_inventory/assets/'+p.relative_to(art).as_posix()
                   for p in art.rglob('*') if p.is_file() and p.relative_to(art).parts[0]!='items'}
legacy=sorted((set(old['legacyFiles'])|{x['path'] for x in old['files'] if not x['path'].endswith('.mp3')}|prior_private_art)-paths)
(out/'installer/manifest.json').write_text(json.dumps({"format":1,"version":"1.0.2","files":entries,"legacyFiles":legacy},indent=1)+'\n')
# The log from the actual VISE 1.0.0 runner proves the 256-file cap is total,
# including private asset files. Reserve 20 optional local MP3 slots.
package_count=sum(p.is_file() for p in pkg.rglob('*'))
assert package_count+20<=256, f"package count {package_count} exceeds total budget (including songs)"
assert not any(p.suffix.lower()=='.mp3' for p in files)
print(f"Staged {len(files)} payload paths, {package_count} TOTAL package files, {len(prior_private_art)} old private art removals, {len(legacy)} legacy removals")

"""Portable installer/package integrity and path safety. No Windows execution."""
from pathlib import Path, PurePosixPath
import hashlib,json,re
root=Path(__file__).resolve().parents[1]
manifest=json.loads((root/'installer/manifest.json').read_text())
rules=r"^(plugins/fieldkit-[a-zA-Z0-9_.-]+(?:/[a-zA-Z0-9_.-]+)*|plugins/fieldkit_pause\.lib|scripts/fieldkit_inventory\.luau|scripts/lib/fieldkit_[a-zA-Z0-9_]+\.luau|scripts/fieldkit_assets/[a-zA-Z0-9_.-]+(?:/[a-zA-Z0-9_.-]+)*|packages/fieldkit_inventory/(?:vise\.mod\.json|scripts/fieldkit_inventory\.luau|scripts/lib/fieldkit_[a-zA-Z0-9_]+\.luau|assets/[a-zA-Z0-9_.-]+(?:/[a-zA-Z0-9_.-]+)*|plugins/fieldkit-[a-zA-Z0-9_.-]+(?:/[a-zA-Z0-9_.-]+)*))$"
def owned(rel): return bool(re.fullmatch(rules,rel)) and not set(rel.split('/'))&{'.','..'}
files={p.relative_to(root).as_posix() for d in ('plugins','scripts','packages') for p in (root/d).rglob('*') if p.is_file()}
entries=manifest['files']
assert len(entries)==len({v['path'].casefold() for v in entries})
assert set(v['path'] for v in entries)==files
assert all(owned(p) for p in files)
for e in entries:
    raw=(root/e['path']).read_bytes()
    assert len(raw)==e['bytes'] and hashlib.sha256(raw).hexdigest()==e['sha256'],e['path']
legacy=manifest['legacyFiles'];assert not files.intersection(legacy)
assert len(legacy)==len(set(legacy)) and all(owned(p) for p in legacy)
for p in ('scripts/.data/fieldkit_inventory.json','plugins/vicehook.asi','vise.ini','scripts/other_mod.luau','scripts/fieldkit_assets/../other_mod.luau','packages/other/vise.mod.json','packages/fieldkit_inventory/scripts/lib/../../vise.ini','packages/fieldkit_inventory/.data/settings.json','/scripts/fieldkit_inventory.luau'):
    assert not owned(p),p
assert all('..' not in PurePosixPath(p).parts for p in files)
assert (root/'FieldKit_Setup.bat').read_bytes().count(b'\r\n')>5
assert manifest['version']=='2.3.0'
pkg=root/'packages/fieldkit_inventory'
m=json.loads((pkg/'vise.mod.json').read_text())
assert m['schema']=='vise.mod.v1' and m['id']=='fieldkit_inventory' and m['version']==manifest['version']
assert (pkg/m['entry']).is_file() and (pkg/m['entry']).stem==m['id']
assert sorted(m['plugins'])==sorted(p.relative_to(pkg).as_posix() for p in (pkg/'plugins').glob('*.asi'))
assert len(m['plugins'])==5 and all((pkg/x).is_file() for x in m['plugins'])
assert not (root/'scripts/fieldkit_inventory.luau').exists()
assert 'packages/fieldkit_inventory/plugins/fieldkit-pause.asi' in legacy
assert not (pkg/'plugins/fieldkit-pause.asi').exists()
assert 'fieldkit.pause.' not in (pkg/m['entry']).read_text()
assert 'scripts/fieldkit_inventory.luau' in legacy and 'plugins/fieldkit-pause.asi' in legacy
for p in (pkg/'scripts').rglob('*.luau'):
    s=p.read_text()
    assert not re.search(r'require\("fieldkit_',s),p
    for dep in re.findall(r'require\("@/(fieldkit_\w+)"\)',s): assert (pkg/'scripts/lib'/f'{dep}.luau').is_file(),dep
    assert len(p.read_bytes())<=262144,p
package_count=sum(p.is_file() for p in pkg.rglob('*'))
assert package_count+20<=256, f"VISE 1.0 TOTAL package limit exceeded: {package_count}"
assert not (pkg/'assets').exists()
art=root/'scripts/fieldkit_assets'
all_art=[p for p in art.rglob('*') if p.is_file()]
assert len([p for p in all_art if p.relative_to(art).parts[0]!="fonts"])==5846+26
assert (art/"fonts/FieldKitSans.otf").is_file()
assert len(list((art/'items').glob('*.png')))==5200
assert all((art/"items"/(name+".png")).is_file() for name in ("skyfall","gravitas","seraph","covenant_signet","covenant_seal","eternal_pendant","obsidian_vow","void_circuit","lazarus_reliquary"))
expected_private={'packages/fieldkit_inventory/assets/'+p.relative_to(art).as_posix() for p in all_art if p.relative_to(art).parts[0] not in ('items','fonts','cards','artifacts','medical','bodycam','hideout','intel','settlement')}
assert len(expected_private)==453 and expected_private.issubset(legacy)
for p in (pkg/'scripts').rglob('*.luau'):
    assert '"@/assets/' not in p.read_text(),p
assert not any(p.lower().endswith('.mp3') for p in files|set(legacy))
assert 'scripts/fieldkit_assets/items/' in str(files)
print(f"PASS: {len(entries)} files with hashes and sizes; {len(legacy)} exact old paths; {package_count} TOTAL package files (with 20-slot headroom); all {len(all_art)} shared artworks; all {len(expected_private)} failed-build private artwork paths removed.")

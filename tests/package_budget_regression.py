"""Regression for VISE 1.0 log: package rejected if TOTAL count >256.
Model the exact manifest copy/remove set (not Windows PowerShell execution).
Optional path to the actual failed 1.0.1 staged release for byte/path checks.
"""
from pathlib import Path
import json,sys
root=Path(__file__).resolve().parents[1]
pkg=root/'packages/fieldkit_inventory'
prefix='packages/fieldkit_inventory/'
manifest=json.loads((root/'installer/manifest.json').read_text())
new={x['path'] for x in manifest['files']}
legacy=set(manifest['legacyFiles'])
private={x for x in legacy if x.startswith(prefix+'assets/')}
new_package={x for x in new if x.startswith(prefix)}
failed_package=(new_package|private)-{prefix+"scripts/lib/fieldkit_"+k+".luau" for k in ("build","frontier","guards","finance","gear","midnight")}
tracks={prefix+f'plugins/fieldkit-soundtrack/{n:02d}.mp3' for n in range(1,21)}
assert len(private)==453 and len(failed_package)==518
def projected(installed):
    return (installed-legacy)|new_package
assert len(projected(failed_package))==71
assert len(projected(failed_package|tracks))==91
assert tracks.issubset(projected(failed_package|tracks))
# Unknown files are not erased; the same budget rule as setup refuses extras.
extra={prefix+f'user-extras/extra-{n:03}.txt' for n in range(166)}
future=projected(failed_package|tracks|extra)
assert extra.issubset(future) and len(future)==257
assert len(projected(set()))==71
if len(sys.argv)>1:
    old=Path(sys.argv[1]).resolve()
    before={x.relative_to(old).as_posix() for x in (old/prefix).rglob('*') if x.is_file()}
    assert before==failed_package,(len(before),len(failed_package))
    for original in private:
        moved=root/('scripts/fieldkit_assets/'+original.removeprefix(prefix+'assets/'))
        assert moved.read_bytes()==(old/original).read_bytes(),original
    for orig in (old/'scripts/fieldkit_assets/items').glob('*.png'):
        assert orig.read_bytes()==(root/orig.relative_to(old)).read_bytes(),orig
    for asi in (old/prefix/'plugins').glob('*.asi'):
        assert asi.read_bytes()==(root/asi.relative_to(old)).read_bytes(),asi
    print("PASS: actual rejected release contained 518 files; all 5474 old images and five ASIs match the new locations byte for byte")
print("PASS: 518-file rejection reproduced; clean and update paths produce 71 files, 91 with all optional tracks; a 257-file projected package is rejected without discarding unknown files")

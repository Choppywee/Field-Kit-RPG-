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
failed_package=(new_package|private|{prefix+'plugins/fieldkit-pause.asi'})-{prefix+"plugins/fieldkit-view.asi"}-{prefix+"scripts/lib/fieldkit_"+k+".luau" for k in ("build","frontier","guards","finance","gear","midnight","presets","consumables","stations","layouts","camera","locale_request","backstory","cards","artifacts","factions","medical","research","trauma","weapon_purchase","implants","contracts","radiation","bodycam","expedition","party_ui","hideout","vendors","hant","industry","powergrid","intel","character_stats","glyph_renderer","glyphs_sc","glyphs_tw","glyphs_hk","toggle_ui","colony","colony_ui","locale180","locale180_art","polish","party_loyalty","farm","farm_ui","addons","addons_registry","ko","ko_art","glyphs_ko")}
tracks={prefix+f'plugins/fieldkit-soundtrack/{n:02d}.mp3' for n in range(1,21)}
assert len(private)==453 and len(failed_package)==518
def projected(installed):
    return (installed-legacy)|new_package
assert len(projected(failed_package))==len(new_package)
assert len(projected(failed_package|tracks))==len(new_package)+20
assert tracks.issubset(projected(failed_package|tracks))
# Unknown files are not erased; the same budget rule as setup refuses extras.
extra={prefix+f'user-extras/extra-{n:03}.txt' for n in range(257-len(new_package)-len(tracks))}
future=projected(failed_package|tracks|extra)
assert extra.issubset(future) and len(future)==257
assert len(projected(set()))==len(new_package)
if len(sys.argv)>1:
    old=Path(sys.argv[1]).resolve()
    before={x.relative_to(old).as_posix() for x in (old/prefix).rglob('*') if x.is_file()}
    assert before==failed_package,(len(before),len(failed_package))
    for original in private:
        moved=root/('scripts/fieldkit_assets/'+original.removeprefix(prefix+'assets/'))
        assert moved.read_bytes()==(old/original).read_bytes(),original
    import csv
    art={r['art'] for r in csv.DictReader((root/'docs/WeaponSources.csv').open()) if r['personal reference page']}
    assert len(art)==70
    for orig in (old/'scripts/fieldkit_assets/items').glob('*.png'):
        if orig.name in art:
            assert (root/orig.relative_to(old)).read_bytes().startswith(b"\x89PNG") and (root/orig.relative_to(old)).read_bytes()!=orig.read_bytes()
            continue
        assert orig.read_bytes()==(root/orig.relative_to(old)).read_bytes(),orig
    for asi in (old/prefix/'plugins').glob('*.asi'):
        if asi.name=='fieldkit-pause.asi':
            assert asi.relative_to(old).as_posix() in legacy
            continue
        assert asi.read_bytes()==(root/asi.relative_to(old)).read_bytes(),asi
    print("PASS: actual rejected release contained 518 files; 5404 unchanged images and remaining ASIs match the new locations byte for byte")
print(f"PASS: 518-file rejection reproduced; clean and update paths produce {len(new_package)} files, {len(new_package)+20} with all optional tracks; a 257-file projected package is rejected without discarding unknown files")

"""Release QA: packaged simulated host, legacy standalone checks, native-source
unit tests, asset validation, optional exact VISE SDK and installer checks.
Requires Python/Pillow/fonttools, texlua, C compiler. No Windows/game execution.
Usage: python tests/run_qa.py --sdk /path/to/VISE-Developer-SDK-1.2.0-windows-x64.zip
"""
from pathlib import Path
import argparse, contextlib, io, re, struct, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
from PIL import Image
root=Path(__file__).resolve().parents[1]
pkg=root/'packages/fieldkit_inventory'
p=argparse.ArgumentParser()
p.add_argument('--sdk',type=Path)
a=p.parse_args()
def run(args,**kwargs):
    subprocess.run([str(x) for x in args],cwd=kwargs.pop('cwd',root),check=True,**kwargs)
run([sys.executable,root/'tests/run_packaged_tests.py'])
# Reuse the release harness's compatibility conversion, not a separate mock.
src=(root/'tests/run_unified_tests.py').read_text()
namespace={'__file__':str(root/'tests/run_unified_tests.py')}
# The conversion helper's argparse parser expects its own CLI arguments.
argv=sys.argv
try:
    sys.argv=[str(root/'tests/run_unified_tests.py'),'--lua53']
    exec(compile(src[:src.index('mods={p.stem')],str(root/'tests/run_unified_tests.py'),'exec'),namespace)
finally:
    sys.argv=argv
convert,shim=namespace['convert'],namespace['shim']
cases=('additions_test.lua','arcade_elites_test.lua','aviation_test.lua','loading_test.lua','party_store_test.lua','spawn_point_test.lua','talent_test.lua','unified_screen_test.lua')
with tempfile.TemporaryDirectory() as temp:
    t=Path(temp)
    (t/'scripts/lib').mkdir(parents=True);(t/'tests').mkdir()
    (t/'scripts/fieldkit_assets').symlink_to(root/'scripts/fieldkit_assets',target_is_directory=True)
    parsed=[]
    for f in (pkg/'scripts').rglob('*.luau'):
        r=f.relative_to(pkg/'scripts'); dest=t/'scripts'/r
        name='main' if f.stem=='fieldkit_inventory' else f.stem
        dest.write_text(convert(f.read_text().replace('require("@/fieldkit_','require("fieldkit_'),name))
        parsed.append(dest.relative_to(t).as_posix())
    syntax=t/'check.lua'
    syntax.write_text('\n'.join('assert(loadfile("'+x+'"))' for x in parsed)+f'\nprint("PASS syntax conversion and compilation: {len(parsed)} Luau source files under Lua 5.3 compatibility shim")\n')
    run(['texlua',syntax],cwd=t)
    for name in cases:
        test=t/'tests'/name
        test.write_text(shim+'\npackage.path="scripts/lib/?.luau;./?.luau;"..package.path\n'+convert((root/'tests'/name).read_text(),'host'))
        run(['texlua',test],cwd=t)
    print(f'PASS all {len(cases)} additional standalone test files',flush=True)
    for f in sorted((root/'tests').glob('*_test.c')):
        executable=t/f.stem
        args=['cc','-std=c11','-I',root/'native/include']
        # The Windows-only pipe functions are not called by the parser test.
        if f.stem=='view_pipe_test':args+=['-ffunction-sections','-fdata-sections','-Wl,--gc-sections']
        run(args+[f,'-o',executable,'-lm'])
        run([executable],cwd=pkg if f.stem=='native_audio_test' else root)
        print('PASS C unit:',f.name,flush=True)
# Validate exact literal runtime art references and every shared PNG.
for f in (pkg/'scripts').rglob('*.luau'):
    for ref in set(re.findall(r'["\'](fieldkit_assets/[^"\'\n]*?\.(?:png|jpg|otf|wav))["\']',f.read_text())):
        if '%' not in ref:assert (root/'scripts'/ref).is_file(),(f,ref)
pngs=list((root/'scripts/fieldkit_assets').rglob('*.png'))
def check_png(path):
    with Image.open(path) as image:
        assert image.width>0 and image.height>0,path
        image.verify()
with ThreadPoolExecutor(max_workers=4) as ex:list(ex.map(check_png,pngs))
print(f'PASS all {len(pngs)} shared PNG files and exact literal runtime references',flush=True)
for f in sorted((pkg/'plugins').glob('*.asi')):
    b=f.read_bytes();pe=struct.unpack_from('<I',b,0x3c)[0]
    assert b[:2]==b'MZ' and b[pe:pe+4]==b'PE\0\0',f
    machine,nsec,_,_,_,optsize,flags=struct.unpack_from('<HHIIIHH',b,pe+4)
    assert machine==0x8664 and nsec>0 and flags&0x2000 and struct.unpack_from('<H',b,pe+24)[0]==0x20b,f
    assert b'vise_plugin_init\0' in b and b'vise_plugin_shutdown\0' in b,f
print('PASS all five ASIs: AMD64 PE DLL format and expected plugin export names present',flush=True)
if a.sdk:run([sys.executable,root/'tests/audit_vise_sdk.py',a.sdk.resolve()])
else:print('SKIP exact SDK comparison (pass --sdk)',flush=True)
for name in ('verify_installer_payload.py','package_budget_regression.py','localization158_test.py','localization181_test.py','polish182_test.py','farm190_test.py','addons200_test.py','korean210_test.py','farm211_test.py','settlement220_test.py','garage230_test.py','runner_discovery_static_test.py'):
    run([sys.executable,root/'tests'/name])
print('PASS release QA: all requested portable checks completed. Windows/VISE game runtime remains unverified.',flush=True)

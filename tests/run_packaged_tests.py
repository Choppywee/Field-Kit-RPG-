"""Exercise shipped package source in the existing Lua 5.3 simulation.
Only the documented package path prefixes are reversed in a temporary fixture;
this is not an in-game VISE package discovery test.
"""
import shutil,subprocess,tempfile,sys
from pathlib import Path
root=Path(__file__).resolve().parents[1]
pkg=root/'packages/fieldkit_inventory'
with tempfile.TemporaryDirectory() as d:
    tmp=Path(d)
    shutil.copytree(pkg/'scripts',tmp/'scripts')
    shutil.copytree(root/'tests',tmp/'tests')
    for p in (tmp/'scripts').rglob('*.luau'):
        p.write_text(p.read_text().replace('require("@/fieldkit_','require("fieldkit_').replace('"@/assets/','"fieldkit_assets/'))
    subprocess.run([sys.executable,str(tmp/'tests/run_unified_tests.py'),'--lua53'],cwd=tmp,check=True)
    subprocess.run([sys.executable,str(tmp/'tests/run_extra.py'),'--lua53'],cwd=tmp,check=True)
    subprocess.run([sys.executable,str(tmp/"tests/run_unified_tests.py"),"--lua53","--gear"]+(["--preview"] if "--preview" in sys.argv else []),cwd=tmp,check=True)
    for name in ('horde_test.lua','vise100_test.lua','music_test.lua','pet_protection_test.lua','cards_test.lua','artifacts_test.lua','artifact_recovery_test.lua','factions_test.lua','bodycam_test.lua'):
        subprocess.run(['texlua',f'tests/{name}'],cwd=tmp,check=True)

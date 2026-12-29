"""Run standalone Luau scenarios under the same Lua 5.3 compatibility shim."""
from pathlib import Path
import sys
base=Path(__file__).resolve()
src=(base.parent/'run_unified_tests.py').read_text()
exec(compile(src[:src.index('mods={p.stem')],str(base),'exec'))
for case in ['party_runtime_test.lua','response_test.luau']:
    with tempfile.TemporaryDirectory() as d:
        parts=[shim]
        for name in ('camera','bodycam','party','settings','toggle_ui','response','fracture_config','tracked_spawn'):
            mod='fieldkit_'+name
            parts.append('package.preload["../scripts/lib/'+mod+'"]=function()\n'+convert((root/'scripts/lib'/(mod+'.luau')).read_text(),mod)+'\nend\npackage.preload["'+mod+'"]=package.preload["../scripts/lib/'+mod+'"]')
        test=(root/'tests'/case).read_text().replace('dofile(arg[1] or "scripts/lib/fieldkit_party.luau")','require("../scripts/lib/fieldkit_party")')
        parts.append(convert(test,'host'))
        path=Path(d)/'extra.lua';path.write_text('\n'.join(parts));subprocess.run(['texlua',str(path)],check=True)

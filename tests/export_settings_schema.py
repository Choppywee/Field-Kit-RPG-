"""Generate native fallback metadata from the same Luau source of truth."""
import subprocess,sys,json
from pathlib import Path
root=Path(__file__).resolve().parents[1]
lines=subprocess.check_output([sys.argv[1],str(root/'tests/export_settings_schema.luau')],text=True).splitlines()
rows=[];keys=[];pads=[]
for ln in lines:
    a=ln.split('\t')
    if a[0]=='ROW': rows.append(a[1:])
    elif a[0]=='KEY': keys.append(a[1])
    elif a[0]=='PAD': pads.append(a[1])
q=lambda s:json.dumps(s,ensure_ascii=True)
out=['/* GENERATED from scripts/lib/fieldkit_settings.luau; do not edit manually. */',
'typedef struct { int page; const char *id,*label,*detail; int kind,min,max,step,initial; } fk_row;',
'static const fk_row fk_rows[]={']
for page,id,label,detail,*nums in rows: out.append('    {'+','.join([page,q(id),q(label),q(detail),*map(str,map(lambda x:int(float(x)),nums))])+'},')
out += ['};','#define FK_COUNT ((int)(sizeof(fk_rows)/sizeof(fk_rows[0])))',
'static const char *const fk_keys[]={'+','.join(map(q,keys))+'};',
'static const char *const fk_pads[]={'+','.join(map(q,pads))+'};',
'static const char *const fk_pages[]={"GENERAL","INVENTORY","PROGRESSION","POWERS","KEYBOARD","CONTROLLER","OUTBREAK"};']
(root/'native/settings_schema.h').write_text('\n'.join(out)+'\n')

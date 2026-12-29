"""Run with a Luau CLI: python tests/run_tests.py /path/to/luau"""
from pathlib import Path
import subprocess
import sys
import tempfile

root=Path(__file__).resolve().parents[1]
def luau_string(text):
    sep="===="
    while "]"+sep+"]" in text: sep+="="
    return "["+sep+"[\n"+text+"]"+sep+"]"

sources={
    "fieldkit_bodycam":root/"scripts/lib/fieldkit_bodycam.luau",
    "fieldkit_screen":root/"scripts/lib/fieldkit_screen.luau",
    "fieldkit_settings":root/"scripts/lib/fieldkit_settings.luau",
    "fieldkit_model":root/"scripts/lib/fieldkit_model.luau",
    "fieldkit_catalog":root/"scripts/lib/fieldkit_catalog.luau",
    "fieldkit_equipment_talents":root/"scripts/lib/fieldkit_equipment_talents.luau",
    "fieldkit_upgrade_sheet":root/"scripts/lib/fieldkit_upgrade_sheet.luau",
    "fieldkit_store":root/"scripts/lib/fieldkit_store.luau",
    "fieldkit_weapon_loot":root/"scripts/lib/fieldkit_weapon_loot.luau",
    "fieldkit_backpack":root/"scripts/lib/fieldkit_backpack.luau",
    "fieldkit_powers":root/"scripts/lib/fieldkit_powers.luau",
    "fieldkit_combat":root/"scripts/lib/fieldkit_combat.luau",
    "fieldkit_talent_catalog":root/"scripts/lib/fieldkit_talent_catalog.luau",
    "fieldkit_talent_config":root/"scripts/lib/fieldkit_talent_config.luau",
    "fieldkit_talents":root/"scripts/lib/fieldkit_talents.luau",
    "fieldkit_talent_ui":root/"scripts/lib/fieldkit_talent_ui.luau",
    "fieldkit_progress":root/"scripts/lib/fieldkit_progress.luau",
    "fieldkit_horde":root/"scripts/lib/fieldkit_horde.luau",
    "fieldkit_horde_models":root/"scripts/lib/fieldkit_horde_models.luau",
    "fieldkit_response":root/"scripts/lib/fieldkit_response.luau",
    "fieldkit_ammo_shop":root/"scripts/lib/fieldkit_ammo_shop.luau",
    "fieldkit_corpses":root/"scripts/lib/fieldkit_corpses.luau",
    "fieldkit_outbreak":root/"scripts/lib/fieldkit_outbreak.luau",
    "fieldkit_party_store":root/"scripts/lib/fieldkit_party_store.luau",
    "fieldkit_party":root/"scripts/lib/fieldkit_party.luau",
    "fieldkit_pet_catalog":root/"scripts/lib/fieldkit_pet_catalog.luau",
    "fieldkit_pets":root/"scripts/lib/fieldkit_pets.luau",
    "fieldkit_garage":root/"scripts/lib/fieldkit_garage.luau",
    "fieldkit_companion_ui":root/"scripts/lib/fieldkit_companion_ui.luau",
    "main":root/"scripts/fieldkit_inventory.luau",
}
sources.update({p.stem:p for p in (root/"scripts/lib").glob("*.luau")})
src=("local CAPTURE_PREVIEW = true\n" if "--preview" in sys.argv else "local CAPTURE_PREVIEW = false\n")+"local SOURCES = {\n"+",\n".join(f'["{name}"]={luau_string(path.read_text(encoding="utf-8"))}' for name,path in sources.items())+"\n}\n"
src+=(root/"tests/mock_host.luau").read_text(encoding="utf-8")
with tempfile.TemporaryDirectory() as tmp:
    target=Path(tmp)/"fieldkit_tests.luau"
    target.write_text(src,encoding="utf-8")
    subprocess.run([sys.argv[1] if len(sys.argv)>1 else "luau",str(target)],check=True)

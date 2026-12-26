
FIELDKIT SETUP — Windows 10/11 (Windows PowerShell 5.1)

1. Exit GTA VI and Vodka completely. Install VISE 1.0.0 before setup.
2. Extract ALL contents of this ZIP into a separate folder.
3. Double-click FieldKit_Setup.bat at the top of the extracted folder.
4. Choose 1 to install, 2 to update, 3 to uninstall, or Q to exit.
5. Confirm the VISE directory and the file counts before applying changes.
6. For install/update, start Vodka and load story mode. B opens the inventory.

The usual detected directory is %LOCALAPPDATA%\vodka. If it is wrong,
paste the active VISE root containing vise_core.dll and vise.ini.
The path shown at the start of vise.log is authoritative. Custom plugins_dir
and scripts_dir paths in the [vise] section are respected. Junctions/symlinks
in destinations are refused to avoid unintentional writes outside the selected
directory. Extract into a separate location (not directly into VISE).

Install and Update both copy verified payload files whose bytes differ; the
correct mode can be chosen even on a previous manual install. Identical
FieldKit files are skipped. Existing flat executable files and moved assets are
removed by exact manifest path, with backup. New VISE package lives beside
the configured scripts directory, under packages/fieldkit_inventory. All 5,474 artwork files stay at scripts/fieldkit_assets. The
failed 1.0.1 private artwork is removed by exact manifest paths. Installer
checks the TOTAL package file count before and after install; VISE rejects
packages exceeding 256 files. The corrected package contains 71 files. A disabled
package must first be enabled in VISE Manager. No duplicate flat mod is loaded. Uninstall uses exact filenames
from this package and known legacy files; use the newest release's installer
for newer versions. No wildcard deletion is used.

Saves, VISE settings, scripts/.data, and third-party mods are kept. Local MP3 slots 01–20 are copied into the new package only when empty; no MP3 is removed or overwritten. The
installer verifies source SHA-256 and byte length on install/update, backs
up existing files before making changes, and verifies the copied bytes.
It attempts to restore any changed files if a copy/removal fails. If Windows
interrupts the process, or a rollback cannot finish, use the recovery folder.

Recovery: in the VISE root, open FieldKit_Backups and the timestamped
operation folder. It contains the original affected files organized under
plugins, packages and scripts plus transaction.json detailing the original destinations
and which paths previously existed. With the game closed, restore original
files to their listed Target locations; for entries with Existed=false,
remove the corresponding newly added file only if needed to roll back.
Keep that backup until you confirm the game works. Do not overwrite
unrelated files or delete scripts/.data. This tool backs up affected mod files,
not a complete game save backup; keep your own game-save backup.

Optional advanced PowerShell commands (run from the extracted directory):
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\installer\FieldKit_Setup.ps1" -Action Update -VisePath "$env:LOCALAPPDATA\vodka" -DryRun
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\installer\FieldKit_Setup.ps1" -Action Install -VisePath "$env:LOCALAPPDATA\vodka"
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\installer\FieldKit_Setup.ps1" -Action Uninstall -VisePath "$env:LOCALAPPDATA\vodka"

-DryRun verifies and lists changes without writing. -Yes skips prompts when
a unique valid directory is supplied or detected; it never bypasses the
closed-game requirement or path/manifest checks. PowerShell execution policy
is scoped to that launch only. The installer does not install VISE itself,
change vise.ini, modify saved story progress, or launch the game.

Verification: package file hashes and exact ownership coverage checked
offline. Windows PowerShell was not available on the build host. A separate
isolated Windows smoke test is included in tests/installer_windows_test.ps1.
It can be run on Windows after closing Vodka, and uses only a temporary fake
VISE folder. Actual Windows execution remains to be verified.

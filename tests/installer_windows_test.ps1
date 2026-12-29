#requires -Version 5.1
# Optional regression for a Windows PC with GTA VI / Vodka closed. All changes
# are made in an isolated temporary fixture, never a real VISE installation.
$ErrorActionPreference='Stop'
$source = Join-Path (Split-Path -Parent $PSScriptRoot) 'installer\FieldKit_Setup.ps1'
$fixture = Join-Path ([IO.Path]::GetTempPath()) ('FieldKitSetupTest-' + [guid]::NewGuid().ToString('N'))
$package = Join-Path $fixture 'package'
$root = Join-Path $fixture 'fake VISE'
function Check($condition,[string]$message) { if (-not $condition) { throw $message } }
function Put([string]$Path,[string]$Value) { [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($Path)); [IO.File]::WriteAllText($Path,$Value) }
function Run-Setup([string]$Operation,[switch]$Preview,[switch]$ExpectFailure) {
    $arguments = @('-NoLogo','-NoProfile','-ExecutionPolicy','Bypass','-File',(Join-Path $package 'installer\FieldKit_Setup.ps1'),'-Action',$Operation,'-VisePath',$root,'-Yes')
    if ($Preview) { $arguments += '-DryRun' }
    & (Join-Path $PSHOME 'powershell.exe') @arguments
    if ($ExpectFailure) { Check ($LASTEXITCODE -ne 0) "Expected refusal: $Operation" }
    else { Check ($LASTEXITCODE -eq 0) "Setup failed: $Operation" }
}
try {
    [void][IO.Directory]::CreateDirectory((Join-Path $package 'installer'))
    Copy-Item -LiteralPath $source -Destination (Join-Path $package 'installer\FieldKit_Setup.ps1')
    Put (Join-Path $root 'vise_core.dll') 'fake root marker'
    $ini = "[vise]`r`nplugins_dir = custom plugins`r`nscripts_dir = custom scripts`r`n"
    Put (Join-Path $root 'vise.ini') $ini
    Put (Join-Path $root 'custom scripts\.data\settings.bin') 'saved progress'
    Put (Join-Path $root 'custom scripts\other_mod.luau') 'another mod'
    Put (Join-Path $root 'custom plugins\OtherMod.asi') 'another plugin'
    Put (Join-Path $root 'custom plugins\fieldkit-pause.pdb') 'legacy FieldKit'
    Put (Join-Path $root 'custom scripts\fieldkit_inventory.luau') 'old flat script'
    Put (Join-Path $root 'custom plugins\fieldkit-pause.asi') 'old flat plugin'
    Put (Join-Path $root 'custom plugins\fieldkit-soundtrack\01.mp3') 'local track'
    Put (Join-Path $root 'packages\fieldkit_inventory\plugins\fieldkit-pause.asi') 'old package plugin'
    $files = @()
    foreach ($rel in @('packages/fieldkit_inventory/vise.mod.json','packages/fieldkit_inventory/scripts/fieldkit_inventory.luau','packages/fieldkit_inventory/plugins/fieldkit-progress.asi','scripts/fieldkit_assets/items/test.png')) {
        $src = Join-Path $package ($rel.Replace('/','\'))
        Put $src ('new-' + $rel)
        $files += [pscustomobject]@{path=$rel;sha256=(Get-FileHash -LiteralPath $src -Algorithm SHA256).Hash.ToLowerInvariant();bytes=(Get-Item -LiteralPath $src).Length}
    }
    $legacy = @('plugins/fieldkit-pause.pdb','scripts/fieldkit_inventory.luau','plugins/fieldkit-pause.asi','packages/fieldkit_inventory/plugins/fieldkit-pause.asi')
    # Reproduce a rejected package with >256 known private assets. Migration
    # removes only the exact owned entries and must pass a projected-file check.
    for ($i=1;$i -le 270;$i++) {
        $rel = 'packages/fieldkit_inventory/assets/old-{0:D3}.png' -f $i
        Put (Join-Path $root ($rel.Replace('/','\'))) 'old asset'
        $legacy += $rel
    }
    @{format=1;version='test';files=$files;legacyFiles=$legacy} | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $package 'installer\manifest.json') -Encoding UTF8
    $script = Join-Path $root 'packages\fieldkit_inventory\scripts\fieldkit_inventory.luau'
    $plugin = Join-Path $root 'packages\fieldkit_inventory\plugins\fieldkit-progress.asi'
    Run-Setup Install -Preview
    Check (-not (Test-Path -LiteralPath $script)) 'Dry run wrote a file'
    Check (-not (Test-Path -LiteralPath (Join-Path $root 'FieldKit_Backups'))) 'Dry run created backup'
    Run-Setup Install
    Check ((Test-Path -LiteralPath $script) -and (Test-Path -LiteralPath $plugin)) 'Install omitted payload'
    Check (-not (Test-Path -LiteralPath (Join-Path $root 'packages\fieldkit_inventory\plugins\fieldkit-pause.asi'))) 'Old packaged pause plugin retained'
    Check (-not (Test-Path -LiteralPath (Join-Path $root 'custom plugins\fieldkit-pause.pdb'))) 'Legacy file retained'
    Check (-not (Test-Path -LiteralPath (Join-Path $root 'packages\fieldkit_inventory\assets\old-270.png'))) 'Rejected package art retained'
    Check (-not (Test-Path -LiteralPath (Join-Path $root 'custom scripts\fieldkit_inventory.luau'))) 'Old flat script retained'
    Check (-not (Test-Path -LiteralPath (Join-Path $root 'custom plugins\fieldkit-pause.asi'))) 'Old flat plugin retained'
    $newTrack=Join-Path $root 'packages\fieldkit_inventory\plugins\fieldkit-soundtrack\01.mp3'
    Check ([IO.File]::ReadAllText($newTrack) -eq 'local track') 'Track migration failed'
    # Unknown user extras must trigger a refusal, not be deleted to force fit.
    $extraDir=Join-Path $root 'packages\fieldkit_inventory\user-extras'
    for ($i=1;$i -le 260;$i++) { Put (Join-Path $extraDir ('user-{0:D3}.dat' -f $i)) 'user data' }
    Run-Setup Update -Preview -ExpectFailure
    Check ((Get-ChildItem -LiteralPath $extraDir -File).Count -eq 260) 'Unknown extras removed'
    Remove-Item -LiteralPath $extraDir -Recurse -Force
    Put $newTrack 'new local track'
    Put $script 'previous version'
    Run-Setup Update
    Check ([IO.File]::ReadAllText($script) -eq 'new-packages/fieldkit_inventory/scripts/fieldkit_inventory.luau') 'Update did not replace file'
    $backups=@(Get-ChildItem -LiteralPath (Join-Path $root 'FieldKit_Backups') -Directory | Where-Object {$_.Name -like '*-Update'})
    Check ($backups.Count -eq 1) 'Update backup missing'
    Check ([IO.File]::ReadAllText((Join-Path $backups[0].FullName 'packages\fieldkit_inventory\scripts\fieldkit_inventory.luau')) -eq 'previous version') 'Backup did not preserve prior bytes'
    # Uninstall uses only the manifest; source payload need not remain present.
    Remove-Item -LiteralPath (Join-Path $package 'packages\fieldkit_inventory\scripts\fieldkit_inventory.luau')
    Run-Setup Uninstall
    Check (-not (Test-Path -LiteralPath $script) -and -not (Test-Path -LiteralPath $plugin)) 'Uninstall failed to remove payload'
    Check ([IO.File]::ReadAllText((Join-Path $root 'custom scripts\.data\settings.bin')) -eq 'saved progress') 'Progress changed'
    Check ([IO.File]::ReadAllText((Join-Path $root 'custom scripts\other_mod.luau')) -eq 'another mod') 'Other script changed'
    Check ([IO.File]::ReadAllText((Join-Path $root 'custom plugins\OtherMod.asi')) -eq 'another plugin') 'Other plugin changed'
    Check ([IO.File]::ReadAllText((Join-Path $root 'vise.ini')) -eq $ini) 'VISE config changed'
    Check ([IO.File]::ReadAllText($newTrack) -eq 'new local track') 'Local track overwritten or removed'
    Check ([IO.File]::ReadAllText((Join-Path $root 'custom plugins\fieldkit-soundtrack\01.mp3')) -eq 'local track') 'Original soundtrack changed'
    Run-Setup Uninstall
    Write-Host 'PASS: custom paths, dry run, install/update/uninstall, verified backup, legacy cleanup, repeat uninstall and preserved data.' -ForegroundColor Green
} finally {
    if (Test-Path -LiteralPath $fixture) { Remove-Item -LiteralPath $fixture -Recurse -Force }
}

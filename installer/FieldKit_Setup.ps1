#requires -Version 5.1
[CmdletBinding()]
param(
    [ValidateSet('Install','Update','Uninstall')][string]$Action,
    [string]$VisePath,
    [switch]$Yes,
    [switch]$DryRun
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$Package = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$Manifest = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'manifest.json') -Raw | ConvertFrom-Json
if ($Manifest.format -ne 1) { throw 'Unsupported FieldKit setup manifest.' }
$PathComparer = [StringComparer]::OrdinalIgnoreCase

function Get-FullPath([string]$Value) {
    $Value = $Value.Trim().Trim('"').Trim("'")
    return [IO.Path]::GetFullPath($Value)
}
function Test-Within([string]$Path, [string]$Base) {
    $a = $Path.TrimEnd([char[]]@('\','/'))
    $b = $Base.TrimEnd([char[]]@('\','/'))
    return ($PathComparer.Equals($a,$b) -or $a.StartsWith($b + '\',[StringComparison]::OrdinalIgnoreCase))
}
function Test-Overlap([string]$A,[string]$B) {
    return ((Test-Within $A $B) -or (Test-Within $B $A))
}
function Test-ViseRoot([string]$Dir) {
    if (-not $Dir) { return $false }
    return ((Test-Path -LiteralPath (Join-Path $Dir 'vise_core.dll') -PathType Leaf) -and
           (Test-Path -LiteralPath (Join-Path $Dir 'vise.ini') -PathType Leaf))
}
function Find-ViseRoot {
    $candidates = New-Object 'System.Collections.Generic.List[string]'
    $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    $guesses = @()
    if ($env:LOCALAPPDATA) { $guesses += (Join-Path $env:LOCALAPPDATA 'vodka'); $guesses += (Join-Path $env:LOCALAPPDATA 'VISE') }
    if ($env:APPDATA) { $guesses += (Join-Path $env:APPDATA 'vodka'); $guesses += (Join-Path $env:APPDATA 'VISE') }
    $guesses += (Get-Location).Path
    $parent = [IO.DirectoryInfo]$Package
    while ($null -ne $parent) {
        $guesses += $parent.FullName
        if ($parent.Parent) { $guesses += (Join-Path $parent.Parent.FullName 'vodka'); $guesses += (Join-Path $parent.Parent.FullName 'VISE') }
        $parent = $parent.Parent
    }
    foreach ($guess in $guesses) {
        $full = Get-FullPath $guess
        if ($seen.Add($full) -and (Test-ViseRoot $full)) { $candidates.Add($full) }
    }
    if ($candidates.Count -eq 1) {
        Write-Host ('Detected VISE: ' + $candidates[0]) -ForegroundColor Green
        if ($Yes -or (Read-Host 'Use this folder? [Y/n]') -notmatch '^[Nn]') { return $candidates[0] }
    } elseif ($candidates.Count -gt 1) {
        if ($Yes) { throw "Multiple VISE installations detected. Supply -VisePath." }
        Write-Host 'Multiple VISE installations found. Choose the one used by your current vise.log.'
        for ($i=0;$i -lt $candidates.Count;$i++) { Write-Host ("  {0}. {1}" -f ($i+1),$candidates[$i]) }
        $choice = Read-Host 'Number, or press Enter to enter a different folder'
        $n = 0
        if ([int]::TryParse($choice,[ref]$n) -and $n -ge 1 -and $n -le $candidates.Count) { return $candidates[$n-1] }
    }
    if ($Yes) { throw 'Could not select one VISE installation. Supply -VisePath with the active folder.' }
    while ($true) {
        $inputPath = Read-Host 'Paste the folder containing vise_core.dll and vise.ini (or Q to cancel)'
        if ($inputPath -match '^[Qq]$' -or [string]::IsNullOrWhiteSpace($inputPath)) { return $null }
        try { $full = Get-FullPath $inputPath; if (Test-ViseRoot $full) { return $full } } catch {}
        Write-Host 'That folder is not a VISE installation.' -ForegroundColor Yellow
    }
}
function Get-ViseDirectories([string]$Root) {
    $settings = @{plugins_dir='plugins';scripts_dir='scripts'}
    $inVise = $false
    foreach ($line in Get-Content -LiteralPath (Join-Path $Root 'vise.ini')) {
        if ($line -match '^\s*\[([^\]]+)\]') { $inVise = ($Matches[1].Trim() -ieq 'vise'); continue }
        if ($inVise -and $line -match '^\s*(plugins_dir|scripts_dir)\s*=\s*(.*?)\s*$') {
            $key = $Matches[1]; $value = $Matches[2]
            $value = ($value -replace '\s+[#;].*$','').Trim().Trim('"').Trim("'")
            if (-not $value) { throw "Empty VISE directory setting: $key" }
            $settings[$key] = $value
        }
    }
    $result = @{}
    foreach ($kind in @('plugins','scripts')) {
        $value = $settings[$kind + '_dir']
        if ([IO.Path]::IsPathRooted($value)) { $result[$kind] = Get-FullPath $value }
        else { $result[$kind] = Get-FullPath (Join-Path $Root $value) }
    }
    # VISE resolves packages as a sibling of its configured scripts directory.
    $result['packages'] = Get-FullPath (Join-Path (Split-Path -Parent $result.scripts) 'packages')
    return $result
}
# Cache checks on the folder chain. Refuse junctions/symlinks rather than
# following them to files unrelated to the selected VISE installation.
$CheckedDirectories = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
function Assert-SafeDirectory([string]$Path) {
    $cur = [IO.DirectoryInfo]$Path
    while ($null -ne $cur) {
        if ($CheckedDirectories.Contains($cur.FullName)) { return }
        if (Test-Path -LiteralPath $cur.FullName) {
            $item = Get-Item -LiteralPath $cur.FullName -Force
            if (-not $item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
                throw ('Unsafe or redirected directory: ' + $cur.FullName)
            }
        }
        [void]$CheckedDirectories.Add($cur.FullName)
        $cur = $cur.Parent
    }
}
function Assert-SafeFile([string]$Path) {
    Assert-SafeDirectory ([IO.Path]::GetDirectoryName($Path))
    if (Test-Path -LiteralPath $Path) {
        $item = Get-Item -LiteralPath $Path -Force
        if ($item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw "Unsafe file destination: $Path" }
    }
}
function Get-Hash([string]$Path) {
    return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
}
function Assert-OwnedPath([string]$Rel) {
    # Exact manifest entries only; no wildcard removals. The whitelist is a
    # second guard against malformed paths or accidentally including saves.
    if ($Rel -notmatch '^(plugins/fieldkit-[a-zA-Z0-9_.-]+(?:/[a-zA-Z0-9_.-]+)*|plugins/fieldkit_pause\.lib|scripts/fieldkit_inventory\.luau|scripts/lib/fieldkit_[a-zA-Z0-9_]+\.luau|scripts/fieldkit_assets/[a-zA-Z0-9_.-]+(?:/[a-zA-Z0-9_.-]+)*|packages/fieldkit_inventory/(?:vise\.mod\.json|scripts/fieldkit_inventory\.luau|scripts/lib/fieldkit_[a-zA-Z0-9_]+\.luau|assets/[a-zA-Z0-9_.-]+(?:/[a-zA-Z0-9_.-]+)*|plugins/fieldkit-[a-zA-Z0-9_.-]+(?:/[a-zA-Z0-9_.-]+)*))$' -or
        ($Rel.Split('/') -contains '..') -or ($Rel.Split('/') -contains '.')) {
        throw "Refusing unowned manifest path: $Rel"
    }
}
function Get-Target([string]$Relative, $Directories) {
    Assert-OwnedPath $Relative
    $pieces = $Relative -split '/',2
    $target = Get-FullPath (Join-Path $Directories[$pieces[0]] ($pieces[1].Replace('/','\')))
    if (-not (Test-Within $target $Directories[$pieces[0]])) { throw "Target escapes its configured directory: $Relative" }
    return $target
}
function Ensure-Parent([string]$Path) {
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($Path))
}
# VISE 1.0's runtime rejects a package containing more than 256 TOTAL files.
# Count every installed file, including user tracks and unrecognized extras.
# Enumerate without following junctions or deleting extra files.
function Get-PackageFileSet([string]$Base) {
    $files = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    if (Test-Path -LiteralPath $Base) {
        $baseItem = Get-Item -LiteralPath $Base -Force
        if (-not $baseItem.PSIsContainer -or ($baseItem.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "Unsafe package directory: $Base"
        }
        $pending = New-Object 'System.Collections.Generic.Stack[string]'
        $pending.Push($baseItem.FullName)
        while ($pending.Count -gt 0) {
            $parent = $pending.Pop()
            foreach ($child in Get-ChildItem -LiteralPath $parent -Force) {
                if ($child.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw "Redirected path in FieldKit package: $($child.FullName)" }
                if ($child.PSIsContainer) { $pending.Push($child.FullName) }
                else { [void]$files.Add($child.FullName) }
            }
        }
    }
    return ,$files
}
function Assert-PackageBudget([string]$Base, $Plan) {
    $projected = Get-PackageFileSet $Base
    foreach ($entry in $Plan) {
        if (Test-Within $entry.Target $Base) {
            if ($entry.Kind -eq 'Copy') { [void]$projected.Add($entry.Target) }
            else { [void]$projected.Remove($entry.Target) }
        }
    }
    if ($projected.Count -gt 256) {
        throw "FieldKit package would have $($projected.Count) files after setup (VISE limit 256). Back up and move additional non-mod files out of packages/fieldkit_inventory; setup will not delete unknown files."
    }
    return $projected.Count
}
function Assert-GameClosed {
    $running = @(Get-Process -ErrorAction SilentlyContinue | Where-Object {
        $_.ProcessName -match '^(vodka(?:[-_].*)?|game_scarlett_master|GTA6|GTAVI|vise[-_]?runner)$'
    })
    if ($running.Count -gt 0) { throw ('Close GTA VI and Vodka first. Running: ' + (($running | Select-Object -ExpandProperty ProcessName -Unique) -join ', ')) }
}
try {
    Write-Host ''
    Write-Host ('FIELDKIT SETUP   v' + $Manifest.version) -ForegroundColor Green
    Write-Host 'Install / update / uninstall. Saves, settings and other mods are kept.'
    if (-not $Action) {
        Write-Host ''
        Write-Host '  [1] Install FieldKit'
        Write-Host '  [2] Update existing FieldKit'
        Write-Host '  [3] Uninstall FieldKit (keep all saved data)'
        Write-Host '  [Q] Quit'
        switch (Read-Host 'Select an option') {
            '1' {$Action='Install'}
            '2' {$Action='Update'}
            '3' {$Action='Uninstall'}
            default { Write-Host 'Cancelled.'; exit 0 }
        }
    }
    if ($VisePath) { $Root = Get-FullPath $VisePath } else { $Root = Find-ViseRoot }
    if (-not $Root) { Write-Host 'Cancelled.'; exit 0 }
    if (-not (Test-ViseRoot $Root)) { throw 'Select the active folder containing vise_core.dll and vise.ini.' }
    Assert-SafeDirectory $Root
    $dirs = Get-ViseDirectories $Root
    $BackupBase = Join-Path $Root 'FieldKit_Backups'
    if ((Test-Overlap $dirs.plugins $dirs.scripts) -or (Test-Overlap $dirs.plugins $BackupBase) -or (Test-Overlap $dirs.scripts $BackupBase) -or (Test-Overlap $dirs.packages $dirs.scripts) -or (Test-Overlap $dirs.packages $dirs.plugins) -or (Test-Overlap $dirs.packages $BackupBase)) { throw 'VISE plugins/scripts/backup paths overlap. Check vise.ini.' }
    foreach ($kind in @('plugins','scripts','packages')) {
        Assert-SafeDirectory $dirs[$kind]
        if (Test-Overlap $dirs[$kind] $Package) { throw 'Extract the FieldKit ZIP into a separate folder first. Do not run setup from the installed VISE files.' }
    }
    Assert-SafeDirectory $BackupBase
    if (Test-Path -LiteralPath (Join-Path $dirs.packages '.disabled\fieldkit_inventory')) {
        throw 'Enable FieldKit in VISE Manager before install/update/uninstall. A disabled package must not be duplicated.'
    }
    Write-Host ('Operation : ' + $Action)
    Write-Host ('VISE      : ' + $Root)
    Write-Host ('Plugins   : ' + $dirs.plugins)
    Write-Host ('Scripts   : ' + $dirs.scripts)
    Write-Host ('Packages  : ' + $dirs.packages)
    if (-not $DryRun) { Assert-GameClosed }
    Write-Host 'Checking the release manifest and installed files ...'
    $plan = New-Object 'System.Collections.Generic.List[object]'
    $seenFiles = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    $seenTargets = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    $unchanged = 0
    $checked = 0
    foreach ($entry in $Manifest.files) {
        $checked++
        if ($checked % 250 -eq 0) { Write-Progress -Activity "Verifying FieldKit files" -Status "$checked of $($Manifest.files.Count)" -PercentComplete (100.0*$checked/$Manifest.files.Count) }
        $rel = [string]$entry.path
        if (-not $seenFiles.Add($rel)) { throw "Duplicate release path: $rel" }
        if ($entry.sha256 -notmatch '^[a-fA-F0-9]{64}$') { throw "Invalid SHA256 in manifest: $rel" }
        $dest = Get-Target $rel $dirs
        if (-not $seenTargets.Add($dest)) { throw "Duplicate destination: $dest" }
        Assert-SafeFile $dest
        $exists = Test-Path -LiteralPath $dest -PathType Leaf
        # Preserve locally substituted tracks on updates and uninstall.
        if ($exists -and $rel -eq 'plugins/fieldkit-soundtrack/01.mp3' -and (Get-Hash $dest) -ne $entry.sha256) {
            Write-Host 'Preserving your local soundtrack in slot 01.'
            continue
        }
        if ($Action -eq 'Uninstall') {
            if ($exists) { $plan.Add([pscustomobject]@{Relative=$rel;Target=$dest;Source='';Kind='Remove';Existed=$true;OldHash=(Get-Hash $dest);NewHash=''}) }
        } else {
            $source = Join-Path $Package ($rel.Replace('/','\'))
            Assert-SafeFile $source
            if (-not (Test-Path -LiteralPath $source -PathType Leaf)) { throw "Missing payload file: $rel. Extract the entire archive." }
            if ((Get-Item -LiteralPath $source).Length -ne [long]$entry.bytes -or (Get-Hash $source) -ne $entry.sha256) { throw "Payload verification failed: $rel" }
            $oldHash = if ($exists) { Get-Hash $dest } else { '' }
            if ($exists -and $oldHash -eq $entry.sha256) { $unchanged++ }
            else { $plan.Add([pscustomobject]@{Relative=$rel;Target=$dest;Source=$source;Kind='Copy';Existed=$exists;OldHash=$oldHash;NewHash=[string]$entry.sha256}) }
        }
    }
    Write-Progress -Activity "Verifying FieldKit files" -Completed
    foreach ($rel in $Manifest.legacyFiles) {
        if (-not $seenFiles.Add([string]$rel)) { throw "Duplicate legacy path: $rel" }
        $dest = Get-Target $rel $dirs
        if (-not $seenTargets.Add($dest)) { throw "Duplicate legacy destination: $dest" }
        Assert-SafeFile $dest
        if (Test-Path -LiteralPath $dest -PathType Leaf) {
            $plan.Add([pscustomobject]@{Relative=$rel;Target=$dest;Source='';Kind='Remove';Existed=$true;OldHash=(Get-Hash $dest);NewHash=''})
        }
    }
    # Optional local soundtracks are not distributed or removed. Copy old slots
    # into the new location only when empty, preserving both originals and edits.
    if ($Action -ne 'Uninstall') {
        for ($i=1;$i -le 20;$i++) {
            $track = ('{0:D2}.mp3' -f $i)
            $old = Get-Target ('plugins/fieldkit-soundtrack/' + $track) $dirs
            $rel = 'packages/fieldkit_inventory/plugins/fieldkit-soundtrack/' + $track
            $dest = Get-Target $rel $dirs
            Assert-SafeFile $old
            Assert-SafeFile $dest
            if ((Test-Path -LiteralPath $old -PathType Leaf) -and -not (Test-Path -LiteralPath $dest)) {
                if (-not $seenTargets.Add($dest)) { throw "Duplicate local track target: $dest" }
                $plan.Add([pscustomobject]@{Relative=$rel;Target=$dest;Source=$old;Kind='Copy';Existed=$false;OldHash='';NewHash=(Get-Hash $old)})
            }
        }
    }
    $fieldkitPackageRoot = Join-Path $dirs.packages 'fieldkit_inventory'
    if ($Action -ne 'Uninstall') {
        $budgetUsed = Assert-PackageBudget $fieldkitPackageRoot $plan
        Write-Host ("Projected VISE package: {0} / 256 files (all files counted)" -f $budgetUsed)
    }
    $copies = @($plan | Where-Object {$_.Kind -eq 'Copy'}).Count
    $removals = @($plan | Where-Object {$_.Kind -eq 'Remove'}).Count
    Write-Host ("Files to copy/update: {0} | Remove: {1} | Already current: {2}" -f $copies,$removals,$unchanged)
    if ($DryRun) { Write-Host 'Dry run complete. Nothing was written or removed.' -ForegroundColor Green; exit 0 }
    if ($plan.Count -eq 0) { Write-Host 'Nothing to change.' -ForegroundColor Green; exit 0 }
    Write-Host 'Existing files that will change are backed up. Game saves and scripts/.data are excluded.'
    if (-not $Yes -and (Read-Host 'Continue? [y/N]') -notmatch '^[Yy](es)?$') { Write-Host 'Cancelled.'; exit 0 }
    Assert-GameClosed
    $stamp = (Get-Date -Format 'yyyyMMdd-HHmmss') + '-' + [guid]::NewGuid().ToString('N').Substring(0,8)
    $backup = Join-Path $BackupBase ($stamp + '-' + $Action)
    Assert-SafeDirectory $backup
    [void][IO.Directory]::CreateDirectory($backup)
    $journal = Join-Path $backup 'transaction.json'
    $plan | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $journal -Encoding UTF8
    Write-Host ('Backup: ' + $backup)
    # Back up every changed original before making any modification, verifying
    # that the installed file did not change since planning.
    foreach ($item in $plan) {
        $exists = Test-Path -LiteralPath $item.Target -PathType Leaf
        if ($exists -ne $item.Existed) { throw "Target changed during setup: $($item.Target)" }
        if ($exists) {
            if ((Get-Hash $item.Target) -ne $item.OldHash) { throw "Target changed during setup: $($item.Target)" }
            $saved = Join-Path $backup ($item.Relative.Replace('/','\'))
            Ensure-Parent $saved
            Copy-Item -LiteralPath $item.Target -Destination $saved -Force
            if ((Get-Hash $saved) -ne $item.OldHash) { throw "Failed backup verification: $($item.Relative)" }
        }
    }
    Assert-GameClosed
    $applied = New-Object 'System.Collections.Generic.List[object]'
    try {
        $n = 0
        foreach ($item in $plan) {
            # Record before mutation so a partial copy also gets rolled back.
            $applied.Add($item)
            if ($item.Kind -eq 'Copy') {
                Ensure-Parent $item.Target
                Copy-Item -LiteralPath $item.Source -Destination $item.Target -Force
                if ((Get-Hash $item.Target) -ne $item.NewHash) { throw "Copy verification failed: $($item.Relative)" }
            } else {
                Remove-Item -LiteralPath $item.Target -Force
                if (Test-Path -LiteralPath $item.Target) { throw "Could not remove $($item.Relative)" }
            }
            $n++
            if ($n % 100 -eq 0 -or $n -eq $plan.Count) {
                Write-Progress -Activity 'FieldKit setup' -Status "$n of $($plan.Count) files" -PercentComplete (100.0*$n/$plan.Count)
            }
        }
        Write-Progress -Activity 'FieldKit setup' -Completed
        if ($Action -ne 'Uninstall') {
            $installed = Get-PackageFileSet $fieldkitPackageRoot
            if ($installed.Count -gt 256) { throw "Installed package exceeds VISE's total file cap: $($installed.Count)" }
            Write-Host ("Verified installed VISE package: {0} / 256 files" -f $installed.Count)
        }
    } catch {
        $failure = $_.Exception.Message
        Write-Host ('Setup failed; restoring changed files: ' + $failure) -ForegroundColor Red
        $rollbackErrors = 0
        for ($i=$applied.Count-1;$i -ge 0;$i--) {
            $item = $applied[$i]
            try {
                if ($item.Existed) {
                    $saved = Join-Path $backup ($item.Relative.Replace('/','\'))
                    Ensure-Parent $item.Target
                    Copy-Item -LiteralPath $saved -Destination $item.Target -Force
                    if ((Get-Hash $item.Target) -ne $item.OldHash) { throw 'Restore verification failed.' }
                } elseif (Test-Path -LiteralPath $item.Target -PathType Leaf) {
                    Remove-Item -LiteralPath $item.Target -Force
                    if (Test-Path -LiteralPath $item.Target) { throw 'New file could not be removed.' }
                }
            } catch { $rollbackErrors++; Write-Warning ("Manual recovery needed: {0} ({1})" -f $item.Target,$_.Exception.Message) }
        }
        if ($rollbackErrors -gt 0) { throw "Rollback incomplete. Keep the backup and transaction journal at $backup." }
        throw "Changes rolled back. Backup retained at $backup. Error: $failure"
    }
    if ($Action -eq 'Uninstall') {
        # Remove only empty dedicated asset folders; shared dirs and unknown
        # files are left untouched. Empty shared lib/scripts/plugin dirs stay.
        foreach ($folder in @((Join-Path $dirs.scripts 'fieldkit_assets'),(Join-Path $dirs.plugins 'fieldkit-audio'),(Join-Path $dirs.packages 'fieldkit_inventory'))) {
            if (Test-Path -LiteralPath $folder -PathType Container) {
                # Enumerate only directories represented in the exact manifest.
                $parents = @($plan | ForEach-Object { [IO.Path]::GetDirectoryName($_.Target) } |
                    Where-Object { Test-Within $_ $folder } | Sort-Object -Property Length -Descending)
                foreach ($dir in @($parents) + @($folder)) {
                    try {
                        if ((Test-Path -LiteralPath $dir -PathType Container) -and
                            -not ((Get-Item -LiteralPath $dir -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) -and
                            @(Get-ChildItem -LiteralPath $dir -Force).Count -eq 0) {
                            Remove-Item -LiteralPath $dir
                        }
                    } catch { Write-Warning "Empty folder retained: $dir" }
                }
            }
        }
    }
    Write-Host ''
    Write-Host ("FieldKit $Action completed successfully.") -ForegroundColor Green
    Write-Host 'Your saves, shared VISE settings and other mods were left unchanged.'
    Write-Host ('Recovery backup: ' + $backup)
    if ($Action -ne 'Uninstall') { Write-Host 'Launch Vodka and load Story Mode. Press B for Inventory or F6 for Settings.' }
    exit 0
} catch {
    Write-Host ''
    Write-Host ('ERROR: ' + $_.Exception.Message) -ForegroundColor Red
    exit 1
}

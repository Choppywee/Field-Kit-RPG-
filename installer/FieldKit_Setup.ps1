#requires -Version 5.1
[CmdletBinding()]
param(
    [ValidateSet('Install','Update','Uninstall')][string]$Action,
    [ValidateSet('keep','en','zh-CN','zh-Hans','de','es','fr','ru','zh-Hant','zh-Hant-TW','zh-Hant-HK','ko','ko-KR')][string]$Language,
    [string]$VisePath,
    [switch]$Yes,
    [switch]$DryRun,
    [switch]$ListRunners
)
$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false); $OutputEncoding = [Console]::OutputEncoding } catch {}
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
# Read-only runner discovery. No executable or launcher config is run.
# The VISE root is the directory with BOTH existing Windows markers.
$script:RunnerPattern = '(?i)(vodka|tequila|aura|larp|victory|bogdy|vesper|darner|hustler|macko|cointosser|dilih|jaxe|sousa|minixs|foxhound|oceandrive|anachronic|gimzzy|coroq|kelvaroq|pengvin|xmem|darlinglucia|justcity|clancy|kestrel|revive|lmb|vise|vice(?!port)|gta.?vi|gta.?6|americaslauncher|ignition|xsemu|vilauncher)'
$script:RunnerProcessPattern = '(?i)^(vodka|tequila|aura|larp|larpcity|cnf[-_]?larp|larpslop|larpsandwich|revictory|victory|vesper|darner|hustler2?|macko|cointosser|dilih|jaxe|sousa|minixs|foxhound|oceandrive|anachronic|gimzzy|coroq|kelvaroq|pengvin|xmem|darlinglucia|justcity|clancy|kestrel|revive|lmb|game_scarlett_master|GTA6|GTAVI|vise[-_]?runner)(?:[-_].*)?$'
$script:LayoutFolders = '(?i)^(bin|engine|runtime|native|amd|release|target|x86_64-pc-windows-msvc|x86_64-unknown-linux-gnu|versions|sources|runners?|launcher|mods|hooks?|script[-_ ]?hooks?|games?|gaming|launchers?|builds?|build|dist|installations?|applications?|apps|steamapps|common|program files(?: \(x86\))?)$'
function Get-LocalDiscoveryPath([string]$Value,[string]$RelativeBase='') {
    if (-not $Value -or $Value.Length -gt 2048) { return }
    try {
        $v = [Environment]::ExpandEnvironmentVariables($Value.Trim().Trim('"').Trim("'"))
        if (-not [IO.Path]::IsPathRooted($v)) {
            if (-not $RelativeBase) { return }
            $v = Join-Path $RelativeBase $v
        }
        $v = [IO.Path]::GetFullPath($v)
        # Avoid network shares, device paths, and non-filesystem providers.
        if ($v -notmatch '^[A-Za-z]:[\\/]') { return }
        if (Test-Path -LiteralPath $v -PathType Leaf -ErrorAction SilentlyContinue) { $v = Split-Path -Parent $v }
        if (Test-Path -LiteralPath $v -PathType Container -ErrorAction SilentlyContinue) {
            if ($v -match '^[A-Za-z]:[\\/]$') { return $v }
            return ([IO.DirectoryInfo]$v).FullName.TrimEnd([char[]]@('\','/'))
        }
    } catch {}
}
function Test-DiscoveryDirectory([string]$Dir) {
    try {
        $cur = [IO.DirectoryInfo]$Dir
        while ($null -ne $cur) {
            if (-not $cur.Exists -or ($cur.Attributes -band [IO.FileAttributes]::ReparsePoint)) { return $false }
            $cur = $cur.Parent
        }
        return $true
    } catch { return $false }
}
function Get-ConfigPathHints($Node,[string]$Base,[int]$Depth=0) {
    if ($null -eq $Node -or $Depth -gt 12) { return }
    if ($Node -is [string]) {
        # Only path-shaped values; ignore URLs, plain labels and CLI commands.
        if ($Node -match '[\\/]' -and $Node -notmatch '://') { Get-LocalDiscoveryPath $Node $Base }
    } elseif ($Node -is [System.Collections.IDictionary]) {
        foreach ($v in $Node.Values) { Get-ConfigPathHints $v $Base ($Depth+1) }
    } elseif ($Node -is [array]) {
        foreach ($v in $Node) { Get-ConfigPathHints $v $Base ($Depth+1) }
    } elseif ($Node -is [pscustomobject]) {
        foreach ($prop in $Node.PSObject.Properties) { Get-ConfigPathHints $prop.Value $Base ($Depth+1) }
    }
}
function Get-RunnerLabel([string]$Root) {
    if (Test-Path -LiteralPath (Join-Path $Root 'vise_kelvaroq_hook.dll') -PathType Leaf) {
        if ($Root -match '(?i)coroq') { return 'Coroq (script hook)' }
        if ($Root -match '(?i)kelvaroq') { return 'Kelvaroq (script hook)' }
        return 'Coroq / Kelvaroq (script hook)'
    }
    $names = @((Get-ChildItem -LiteralPath $Root -File -Filter '*.exe' -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name))
    $probe = $Root + ' ' + ($names -join ' ')
    $labels = [ordered]@{'Bogdy'='bogdy';'VODKA RDNA'='vodka.*rdna';'VODKA'='vodka';'Tequila'='tequila';'Aura'='aura';'ReVIctory'='revictory';'VIctory'='victory';'LarpSandwich'='larpsandwich';'LARPSLOP'='larpslop';'CNF-Larp'='cnf[-_ ]?larp';'Larp-AMD'='larp[-_ ]?amd';'LarpCity'='larpcity';'Larp'='larp';'Darner / Hustler'='darner|hustler';'Macko'='macko';'CoinTosser'='cointosser';'Vesper'='vesper';'DILIH'='dilih';'Jaxe'='jaxe';'Sousa'='sousa';'MiniXS'='minixs';'Foxhound'='foxhound';'OceanDrive'='oceandrive';'Anachronic'='anachronic';'GIMZZY'='gimzzy';'PengVIn'='pengvin';'xmem'='xmem';'DarlingLucia'='darlinglucia';'JustCity'='justcity';'Clancy'='clancy';'Kestrel'='kestrel';'Project ReVIve'='revive';'LMB'='lmb'}
    foreach ($k in $labels.Keys) { if ($probe -match $labels[$k]) { return $k } }
    return 'Custom / unknown runner'
}
function Search-ViseRoots {
    param([string[]]$Seeds,[string[]]$ConfigFiles=@(),[int]$MaxDepth=6,[int]$MaxDirectories=4500,[switch]$Explicit)
    $queue = New-Object 'System.Collections.Generic.Queue[object]'
    $visited = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    $found = New-Object 'System.Collections.Generic.List[object]'
    $queued = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    foreach ($file in $ConfigFiles) {
        try {
            if (Test-Path -LiteralPath $file -PathType Leaf) {
                $fi = Get-Item -LiteralPath $file -Force
                if ($fi.Length -le 2097152 -and -not ($fi.Attributes -band [IO.FileAttributes]::ReparsePoint) -and (Test-DiscoveryDirectory $fi.DirectoryName)) {
                    $json = Get-Content -LiteralPath $file -Raw | ConvertFrom-Json
                    $Seeds += @(Get-ConfigPathHints $json $fi.DirectoryName)
                }
            }
        } catch { Write-Verbose "Skipped launcher config: $file" }
    }
    foreach ($seed in $Seeds) {
        $full = Get-LocalDiscoveryPath $seed
        if ($full -and (Test-DiscoveryDirectory $full) -and $queued.Add($full)) { $queue.Enqueue([pscustomobject]@{Path=$full;Depth=0}) }
    }
    $count=0
    while ($queue.Count -gt 0 -and $count -lt $MaxDirectories) {
        $entry=$queue.Dequeue()
        $dir=$entry.Path
        if (-not $visited.Add($dir)) { continue }
        $count++
        if (-not (Test-DiscoveryDirectory $dir)) { continue }
        if (Test-ViseRoot $dir) {
            $found.Add([pscustomobject]@{Path=$dir;Name=(Get-RunnerLabel $dir);Platform='Windows'})
            # The install itself owns assets/scripts; do not scan them.
            continue
        }
        if ((Test-Path -LiteralPath (Join-Path $dir 'libvise_core.so') -PathType Leaf) -and (Test-Path -LiteralPath (Join-Path $dir 'vise.ini') -PathType Leaf)) {
            $found.Add([pscustomobject]@{Path=$dir;Name='Native Linux VISE';Platform='Linux'})
            continue
        }
        # Report recognized runner executables without local Windows VISE as
        # informational only. A separate script-hook root may still exist.
        $leaf = Split-Path -Leaf $dir
        if ($entry.Depth -eq 0 -or $leaf -match $script:RunnerPattern -or $leaf -match $script:LayoutFolders) {
            $runnerExe = Get-ChildItem -LiteralPath $dir -File -Filter '*.exe' -ErrorAction SilentlyContinue | Where-Object {
                $_.BaseName -match $script:RunnerProcessPattern -and $_.BaseName -notmatch '(?i)launcher|^game_scarlett_master$|^GTA6$|^GTAVI$'
            } | Select-Object -First 1
            if ($runnerExe) { $found.Add([pscustomobject]@{Path=$dir;Name=(Get-RunnerLabel $dir);Platform='Needs VISE'}) }
        }
        if ($entry.Depth -ge $MaxDepth) { continue }
        # Search known layouts and runner folders; within container dirs accept
        # arbitrary version/name folders. Do not descend game data or mod assets.
        $leaf = Split-Path -Leaf $dir
        $allChildren = ($dir -match '^[A-Za-z]:[\\/]$') -or $leaf -match '(?i)^(versions|sources|runners?|games?|gaming|launchers?|builds?|build|dist|installations?|hooks?|script[-_ ]?hooks?|mods|common|downloads|desktop)$'
        foreach ($child in Get-ChildItem -LiteralPath $dir -Directory -ErrorAction SilentlyContinue) {
            if (($child.Attributes -band [IO.FileAttributes]::ReparsePoint) -or $child.Name -match '(?i)^(assets|fieldkit_assets|packages|scripts|profiles|plugins|cache|shadercache|shaders|node_modules|\.git|\.data|windows|users|programdata|recovery|system volume information|\$recycle\.bin|FieldKit_Backups)$') { continue }
            if ($child.Name -match $script:RunnerPattern -or $child.Name -match $script:LayoutFolders -or $allChildren -or ($Explicit -and $entry.Depth -lt 2)) {
                if ($queued.Count -lt ($MaxDirectories * 2) -and $queued.Add($child.FullName)) { $queue.Enqueue([pscustomobject]@{Path=$child.FullName;Depth=($entry.Depth+1)}) }
            }
        }
    }
    if ($queue.Count -gt 0 -or $queued.Count -ge ($MaxDirectories * 2)) { Write-Warning 'Runner discovery limit reached; use manual path for installations not listed.' }
    return $found.ToArray()
}
function Get-ViseDiscovery {
    $seeds=@((Get-Location).Path)
    $config=@()
    $parent=[IO.DirectoryInfo]$Package
    while ($parent) { $seeds += $parent.FullName; $parent=$parent.Parent }
    foreach ($base in @($env:LOCALAPPDATA,$env:APPDATA,$env:ProgramData,$env:ProgramFiles,${env:ProgramFiles(x86)},$env:USERPROFILE)) {
        if (-not $base) { continue }
        $seeds += $base
        foreach ($rel in @('Games','Desktop','Downloads','VISE','VIctoryBogdy\launcher\versions','AmericasLauncher\sources','Coroq\mods','Kelvaroq\mods','app.skuza.vodka','app.tequila.launcher')) { $seeds += (Join-Path $base $rel) }
        foreach ($rel in @('app.skuza.vodka\launcher-config.json','app.tequila.launcher\launcher-config.json','VIctoryBogdy\launcher\config.json','AmericasLauncher\config.json','Ignition\config.json','XSEmu\config.json','VILauncher\config.json','ViceLauncher\config.json','Coroq\settings\config.json','Kelvaroq\settings\config.json','VISE\config.json','VISE Manager\config.json')) { $config += (Join-Path $base $rel) }
    }
    foreach ($drive in [IO.DriveInfo]::GetDrives()) {
        try { if ($drive.IsReady -and $drive.DriveType -eq [IO.DriveType]::Fixed) { $seeds += $drive.RootDirectory.FullName } } catch {}
    }
    # Installed applications and running runner processes also reveal custom paths.
    foreach ($key in @('HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*')) {
        foreach ($app in Get-ItemProperty -Path $key -ErrorAction SilentlyContinue) {
            $name=$app.PSObject.Properties['DisplayName']; $loc=$app.PSObject.Properties['InstallLocation']
            if ($name -and $loc -and $name.Value -match $script:RunnerPattern -and $loc.Value) { $seeds += [string]$loc.Value }
        }
    }
    foreach ($proc in Get-Process -ErrorAction SilentlyContinue) {
        if ($proc.ProcessName -match $script:RunnerProcessPattern -or $proc.ProcessName -match $script:RunnerPattern) {
            try { if ($proc.Path) { $seeds += (Split-Path -Parent $proc.Path) } } catch {}
        }
    }
    # Include only known launcher settings folders; parse JSON as data, not code.
    foreach ($base in @($env:LOCALAPPDATA,$env:APPDATA)) {
        if (-not $base) { continue }
        foreach ($f in Get-ChildItem -LiteralPath $base -Directory -ErrorAction SilentlyContinue) {
            if ($f.Name -match $script:RunnerPattern -and -not ($f.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
                foreach ($sub in @($f.FullName,(Join-Path $f.FullName 'settings'),(Join-Path $f.FullName 'config'),(Join-Path $f.FullName 'launcher'))) {
                    if (Test-Path -LiteralPath $sub -PathType Container) {
                        $config += @(Get-ChildItem -LiteralPath $sub -File -Filter '*.json' -ErrorAction SilentlyContinue | Where-Object {$_.Name -match '(?i)config|settings|runner|launcher|mods|install'} | Select-Object -First 20 -ExpandProperty FullName)
                    }
                }
            }
        }
    }
    Search-ViseRoots -Seeds $seeds -ConfigFiles $config
}
function Select-ViseCandidate($Candidates) {
    $windows=@($Candidates | Where-Object {$_.Platform -eq 'Windows'} | Sort-Object Path)
    foreach ($linux in @($Candidates | Where-Object {$_.Platform -eq 'Linux'})) {
        Write-Warning ("Native Linux VISE: " + $linux.Path + ' — Windows FieldKit ASIs are not compatible; use a Windows/Wine VISE installation.')
    }
    foreach ($missing in @($Candidates | Where-Object {$_.Platform -eq 'Needs VISE'})) {
        Write-Host ("Runner without local VISE: " + $missing.Name + ' | ' + $missing.Path + ' — install VISE first or select its separate hook folder.') -ForegroundColor Yellow
    }
    if ($windows.Count -eq 0) { return }
    if ($windows.Count -eq 1) {
        Write-Host ((LocalText 'Detected VISE: ' '检测到 VISE：' 'Обнаружен VISE: ') + $windows[0].Name + ' | ' + $windows[0].Path) -ForegroundColor Green
        if ($Yes -or (Read-Host ($prompts[0])) -notmatch '^[NnQq]') { return $windows[0].Path }
        return
    }
    if ($Yes) { throw 'Multiple VISE installations detected. Supply -VisePath with the exact VISE root.' }
    Write-Host (LocalText 'Multiple VISE installations found. Choose the one used by your current vise.log.' '找到多个 VISE 安装。请选择当前 vise.log 使用的目录。' 'Найдено несколько установок VISE. Выберите папку текущего vise.log.')
    for ($i=0;$i -lt $windows.Count;$i++) { Write-Host ("  {0}. {1} | {2}" -f ($i+1),$windows[$i].Name,$windows[$i].Path) }
    $choice=Read-Host ($prompts[1])
    $n=0
    if ([int]::TryParse($choice,[ref]$n) -and $n -ge 1 -and $n -le $windows.Count) { return $windows[$n-1].Path }
}
function Find-ViseRoot {
    if ($VisePath) {
        $full=Get-FullPath $VisePath
        if (Test-ViseRoot $full) { return $full }
        $selected=Select-ViseCandidate @(Search-ViseRoots -Seeds @($full) -Explicit)
        if ($selected) { return $selected }
        if ($Yes) { throw 'No unique Windows VISE installation under -VisePath. Select the exact active VISE root.' }
    } else {
        Write-Host (LocalText 'Searching for installed VISE runners ...' '正在搜索已安装 VISE 的运行器…' 'Поиск установленных раннеров VISE…')
        $selected=Select-ViseCandidate @(Get-ViseDiscovery)
        if ($selected) { return $selected }
        if ($Yes) { throw 'Could not select one VISE installation. Supply -VisePath with the active folder.' }
    }
    while ($true) {
        $inputPath=Read-Host ($prompts[2])
        if ($inputPath -match '^[Qq]$' -or [string]::IsNullOrWhiteSpace($inputPath)) { return }
        try {
            $full=Get-FullPath $inputPath
            if (Test-ViseRoot $full) { return $full }
            $selected=Select-ViseCandidate @(Search-ViseRoots -Seeds @($full) -Explicit)
            if ($selected) { return $selected }
        } catch {}
        Write-Host (LocalText 'That folder is not a VISE installation.' '该目录不是 VISE 安装目录。' 'В этой папке нет VISE.') -ForegroundColor Yellow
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
function Assert-GameClosed([string]$SelectedRoot) {
    $running = @(Get-Process -ErrorAction SilentlyContinue | Where-Object {
        $hit=$_.ProcessName -match $script:RunnerProcessPattern
        if (-not $hit -and $SelectedRoot) {
            try { if ($_.Path) { $hit=Test-Within $_.Path $SelectedRoot } } catch {}
        }
        $hit
    })
    if ($running.Count -gt 0) { throw ('Close GTA VI and all active runners first. Running: ' + (($running | Select-Object -ExpandProperty ProcessName -Unique) -join ', ')) }
}
$script:HantMessages = @{
    'Searching for installed VISE runners ...' = '正在搜尋已安裝 VISE 的執行器…'
    'Detected VISE: ' = '偵測到 VISE：'
    'Use the detected VISE folder?' = '使用偵測到的 VISE 資料夾？'
    'That folder is not a VISE installation.' = '此資料夾不是 VISE 安裝目錄。'
    'Multiple VISE installations found. Choose the one used by your current vise.log.' = '找到多個 VISE 安裝目錄，請選擇目前 vise.log 所使用的目錄。'
    'Install / update / uninstall. Saves, settings and other mods are kept.' = '安裝、更新或解除安裝。保存存檔、設定及其他模組。'
    '  [1] Install FieldKit' = '  [1] 安裝 FieldKit'
    '  [2] Update existing FieldKit' = '  [2] 更新 FieldKit'
    '  [3] Uninstall FieldKit (keep all saved data)' = '  [3] 解除安裝 FieldKit（保留存檔）'
    '  [Q] Quit' = '  [Q] 離開'
    'Select an option' = '選擇操作'
    'Cancelled.' = '已取消。'
    'Operation : ' = '操作：'
    'Plugins   : ' = '外掛程式：'
    'Scripts   : ' = '指令碼：'
    'Packages  : ' = '套件：'
    'Checking the release manifest and installed files ...' = '正在驗證發行清單及已安裝檔案…'
    'Preserving your local soundtrack in slot 01.' = '保留第 01 槽的自訂音樂。'
    'Dry run complete. Nothing was written or removed.' = '模擬完成，未寫入或移除任何檔案。'
    'Nothing to change.' = '無須變更。'
    'Existing files that will change are backed up. Game saves and scripts/.data are excluded.' = '將備份會變更的檔案；遊戲存檔及 scripts/.data 不受影響。'
    'Backup: ' = '備份：'
    'Setup failed; restoring changed files: ' = '安裝失敗，正在復原變更的檔案：'
}
$script:KoreanMessages = @{
    'Searching for installed VISE runners ...' = '설치된 VISE 러너 검색 중...'
    'Detected VISE: ' = 'VISE 감지: '
    'Use the detected VISE folder?' = '감지된 VISE 폴더를 사용하시겠습니까?'
    'That folder is not a VISE installation.' = '해당 폴더는 VISE 설치 폴더가 아닙니다.'
    'Multiple VISE installations found. Choose the one used by your current vise.log.' = '여러 VISE 설치가 발견되었습니다. 현재 vise.log에서 사용하는 설치 폴더를 선택하세요.'
    'Install / update / uninstall. Saves, settings and other mods are kept.' = '설치 / 업데이트 / 제거. 저장 데이터, 설정 및 다른 모드는 유지됩니다.'
    '  [1] Install FieldKit' = '  [1] FieldKit 설치'
    '  [2] Update existing FieldKit' = '  [2] 기존 FieldKit 업데이트'
    '  [3] Uninstall FieldKit (keep all saved data)' = '  [3] FieldKit 제거 (모든 저장 데이터 유지)'
    '  [Q] Quit' = '  [Q] 종료'
    'Select an option' = '옵션 선택'
    'Cancelled.' = '취소되었습니다.'
    'Operation : ' = '작업: '
    'Plugins   : ' = '플러그인: '
    'Scripts   : ' = '스크립트: '
    'Packages  : ' = '패키지: '
    'Checking the release manifest and installed files ...' = '릴리스 매니페스트 및 설치된 파일 확인 중...'
    'Preserving your local soundtrack in slot 01.' = '01번 슬롯의 로컬 사운드트랙을 유지합니다.'
    'Dry run complete. Nothing was written or removed.' = '모의 실행 완료. 파일을 쓰거나 제거하지 않았습니다.'
    'Nothing to change.' = '변경 사항이 없습니다.'
    'Existing files that will change are backed up. Game saves and scripts/.data are excluded.' = '변경되는 기존 파일을 백업합니다. 게임 저장 파일과 scripts/.data는 제외합니다.'
    'Backup: ' = '백업: '
    'Setup failed; restoring changed files: ' = '설치 실패; 변경된 파일을 복원 중: '
}
function LocalText([string]$English,[string]$Chinese,[string]$Russian) {
    if ($Language -in @('ko','ko-KR') -and $script:KoreanMessages.ContainsKey($English)) { return $script:KoreanMessages[$English] }
    if ($Language -eq 'ru') { return $Russian }
    if ($Language -in @('zh-CN','zh-Hans')) { return $Chinese }
    if ($Language -in @('zh-Hant','zh-Hant-TW','zh-Hant-HK')) {
        if ($script:HantMessages.ContainsKey($English)) { return $script:HantMessages[$English] }
    }
    return $English
}
$localeTemp = $null
$prompts = @('Use this folder? [Y/n]', 'Number, or press Enter to enter a different folder', 'Paste the folder containing vise_core.dll and vise.ini (or Q to cancel)', 'Continue? [y/N]', 'Setup complete. F6 opens Settings.')
try {
    Write-Host ''
    Write-Host ('FIELDKIT SETUP   v' + $Manifest.version) -ForegroundColor Green
    if ($ListRunners) {
        if ($VisePath) { $items=@(Search-ViseRoots -Seeds @((Get-FullPath $VisePath)) -Explicit) }
        else { $items=@(Get-ViseDiscovery) }
        if ($items.Count) { $items | Sort-Object Path | Format-Table Name,Platform,Path -AutoSize }
        else { Write-Host 'No existing VISE installations found. Supply the active folder manually.' }
        exit 0
    }
    if ($true) {
        $choices = @('keep','en','zh-Hans','de','es','fr','ru','zh-Hant-TW','zh-Hant-HK','ko-KR')
        if (-not $Language -and -not $Yes) {
            Write-Host 'FieldKit game language / 游戏语言 / Sprache / Idioma / Langue / Язык / 언어' -ForegroundColor Cyan
            Write-Host '[0] Keep current (English on first install) [Enter]'
            Write-Host '[1] English    [2] 简体中文 (zh-Hans)    [3] Deutsch'
            Write-Host '[4] Español    [5] Français    [6] Русский'
            Write-Host '[7] 繁體中文（台灣）    [8] 繁體中文（香港／澳門）    [9] 한국어    [Q] Cancel'
            do {
                $answer = ([string](Read-Host 'Language [0-9]')).Trim()
                if ($answer -eq 'q') { exit 0 }
                if ($answer -eq '') { $answer = '0' }
            } until ($answer -match '^[0-9]$')
            $Language = $choices[[int]$answer]
        }
        if (-not $Language) { $Language = 'keep' }
        $languageId = @{'keep'=0;'en'=1;'zh-CN'=2;'zh-Hans'=2;'de'=3;'es'=4;'fr'=5;'ru'=6;'zh-Hant'=7;'zh-Hant-TW'=7;'zh-Hant-HK'=8;'ko'=9;'ko-KR'=9}[$Language]
        if ($languageId -lt 0) { throw 'Invalid language' }
        switch ($languageId) {
            2 { $prompts=@('使用此文件夹？ [Y/n]','输入编号或按回车选择其他文件夹','输入包含 vise_core.dll 和 vise.ini 的文件夹路径，按 Q 取消','继续？ [y/N]','安装完成。按 F6 打开设置。') }
            3 { $prompts=@('Diesen Ordner verwenden? [Y/n]','Nummer oder Eingabetaste für einen anderen Ordner','Ordner mit vise_core.dll und vise.ini eingeben (Q zum Abbrechen)','Fortfahren? [y/N]','Fertig. F6 öffnet die Einstellungen.') }
            4 { $prompts=@('¿Usar esta carpeta? [Y/n]','Número o Intro para elegir otra carpeta','Carpeta con vise_core.dll y vise.ini (Q para cancelar)','¿Continuar? [y/N]','Instalación completa. F6 abre los ajustes.') }
            6 { $prompts=@('Использовать эту папку? [Y/n]','Номер или Enter для выбора другой папки','Введите путь к папке с vise_core.dll и vise.ini (Q — отмена)','Продолжить? [y/N]','Установка завершена. F6 открывает настройки.') }
            9 { $prompts=@('이 폴더를 사용하시겠습니까? [Y/n]','번호를 입력하거나 Enter로 다른 폴더를 선택하세요','vise_core.dll 및 vise.ini가 포함된 폴더 경로를 입력하세요 (Q로 취소)','계속하시겠습니까? [y/N]','설치가 완료되었습니다. F6으로 설정을 여세요.') }
            5 { $prompts=@('Utiliser ce dossier ? [Y/n]','Numéro ou Entrée pour choisir un autre dossier','Dossier contenant vise_core.dll et vise.ini (Q pour annuler)','Continuer ? [y/N]','Installation terminée. F6 ouvre les paramètres.') }
        }
        if ($languageId -eq 7) { $prompts=@('使用此資料夾？ [Y/n]','輸入編號或按 Enter 選取其他資料夾','輸入包含 vise_core.dll 及 vise.ini 的資料夾路徑，按 Q 取消','繼續？ [y/N]','安裝完成。按 F6 開啟設定。') }
        if ($languageId -eq 8) { $prompts=@('使用此資料夾？ [Y/n]','輸入編號或按 Enter 選擇其他資料夾','輸入包含 vise_core.dll 及 vise.ini 的資料夾路徑，按 Q 取消','繼續？ [y/N]','安裝完成。按 F6 開啟設定。') }
        Write-Host ("FieldKit language: " + $Language)
    }
    Write-Host (LocalText 'Install / update / uninstall. Saves, settings and other mods are kept.' '安装、更新或卸载。保留存档、设置和其他模组。' 'Установка, обновление или удаление. Сохранения, настройки и другие моды сохраняются.')
    if (-not $Action) {
        Write-Host ''
        Write-Host (LocalText '  [1] Install FieldKit' '  [1] 安装 FieldKit' '  [1] Установить FieldKit')
        Write-Host (LocalText '  [2] Update existing FieldKit' '  [2] 更新 FieldKit' '  [2] Обновить FieldKit')
        Write-Host (LocalText '  [3] Uninstall FieldKit (keep all saved data)' '  [3] 卸载 FieldKit（保留存档）' '  [3] Удалить FieldKit (сохранить данные)')
        Write-Host (LocalText '  [Q] Quit' '  [Q] 退出' '  [Q] Выход')
        switch (Read-Host (LocalText 'Select an option' '选择操作' 'Выберите действие')) {
            '1' {$Action='Install'}
            '2' {$Action='Update'}
            '3' {$Action='Uninstall'}
            default { Write-Host (LocalText 'Cancelled.' '已取消。' 'Отменено.'); exit 0 }
        }
    }
    $Root = Find-ViseRoot
    if (-not $Root) { Write-Host (LocalText 'Cancelled.' '已取消。' 'Отменено.'); exit 0 }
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
    Write-Host ((LocalText 'Operation : ' '操作：' 'Операция: ') + $Action)
    Write-Host ('Runner    : ' + (Get-RunnerLabel $Root))
    Write-Host ('VISE      : ' + $Root)
    Write-Host ((LocalText 'Plugins   : ' '插件：' 'Плагины: ') + $dirs.plugins)
    Write-Host ((LocalText 'Scripts   : ' '脚本：' 'Скрипты: ') + $dirs.scripts)
    Write-Host ((LocalText 'Packages  : ' '软件包：' 'Пакеты: ') + $dirs.packages)
    if (-not $DryRun) { Assert-GameClosed $Root }
    Write-Host (LocalText 'Checking the release manifest and installed files ...' '正在验证清单和已安装文件…' 'Проверка манифеста и установленных файлов…')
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
            Write-Host (LocalText 'Preserving your local soundtrack in slot 01.' '保留自定义音乐。' 'Локальная музыка в слоте 01 сохранена.')
            continue
        }
        if ($Action -eq 'Uninstall') {
            if ($exists) { $plan.Add([pscustomobject]@{Relative=$rel;Target=$dest;Source='';Kind='Remove';Existed=$true;OldHash=(Get-Hash $dest);NewHash=''}) }
        } else {
            $source = Join-Path $Package ($rel.Replace('/','\'))
            Assert-SafeFile $source
            if (-not (Test-Path -LiteralPath $source -PathType Leaf)) { throw "Missing payload file: $rel. Extract the entire archive." }
            if ((Get-Item -LiteralPath $source).Length -ne [long]$entry.bytes -or (Get-Hash $source) -ne $entry.sha256) { throw "Payload verification failed: $rel" }
            if ($rel -eq 'packages/fieldkit_inventory/scripts/lib/fieldkit_locale_request.luau') {
                if ($languageId -eq 0 -and $exists -and (Get-Item -LiteralPath $dest).Length -lt 100) {
                    $prior = [IO.File]::ReadAllText($dest).Trim()
                    if ($prior -cmatch '^return "[1-9]:[a-f0-9]{32}"$') { $unchanged++; continue }
                }
                if ($languageId -gt 0) {
                    $request = 'return "' + $languageId.ToString() + ':' + [guid]::NewGuid().ToString('N') + '"'
                    $localeTemp = [IO.Path]::GetTempFileName()
                    [IO.File]::WriteAllText($localeTemp, $request, [Text.Encoding]::ASCII)
                    $source = $localeTemp
                    $entry.sha256 = Get-Hash $source
                }
            }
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
    if ($DryRun) { Write-Host (LocalText 'Dry run complete. Nothing was written or removed.' '模拟完成，未写入或删除文件。' 'Проверка завершена. Файлы не изменены.') -ForegroundColor Green; exit 0 }
    if ($plan.Count -eq 0) { Write-Host (LocalText 'Nothing to change.' '无需更改。' 'Изменения не требуются.') -ForegroundColor Green; exit 0 }
    Write-Host (LocalText 'Existing files that will change are backed up. Game saves and scripts/.data are excluded.' '将备份修改的文件；游戏存档和 scripts/.data 不受影响。' 'Изменяемые файлы будут сохранены в резервной копии. Сохранения игры и scripts/.data исключены.')
    if (-not $Yes -and (Read-Host ($prompts[3])) -notmatch '^[Yy](es)?$') { Write-Host (LocalText 'Cancelled.' '已取消。' 'Отменено.'); exit 0 }
    Assert-GameClosed $Root
    $stamp = (Get-Date -Format 'yyyyMMdd-HHmmss') + '-' + [guid]::NewGuid().ToString('N').Substring(0,8)
    $backup = Join-Path $BackupBase ($stamp + '-' + $Action)
    Assert-SafeDirectory $backup
    [void][IO.Directory]::CreateDirectory($backup)
    $journal = Join-Path $backup 'transaction.json'
    $plan | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $journal -Encoding UTF8
    Write-Host ((LocalText 'Backup: ' '备份：' 'Резервная копия: ') + $backup)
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
    Assert-GameClosed $Root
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
        Write-Host ((LocalText 'Setup failed; restoring changed files: ' '安装失败；正在恢复修改的文件：' 'Ошибка установки; восстановление файлов: ') + $failure) -ForegroundColor Red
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
    Write-Host (LocalText "FieldKit $Action completed successfully." 'FieldKit 操作成功。' 'Операция FieldKit выполнена успешно.') -ForegroundColor Green
    Write-Host (LocalText 'Your saves, shared VISE settings and other mods were left unchanged.' '存档、VISE 设置和其他模组未更改。' 'Сохранения, общие настройки VISE и другие моды не изменены.')
    Write-Host ((LocalText 'Recovery backup: ' '恢复备份：' 'Резервная копия для восстановления: ') + $backup)
    if ($Action -ne 'Uninstall') { Write-Host ($prompts[4]); Write-Host (LocalText 'Launch Vodka and load Story Mode. Press B for Inventory or F6 for Settings.' '启动 Vodka 并进入故事模式。B 打开物品栏，F6 打开设置。' 'Запустите Vodka и загрузите сюжетный режим. B — инвентарь, F6 — настройки.') }
    exit 0
} catch {
    Write-Host ''
    Write-Host ((LocalText 'ERROR: ' '错误：' 'ОШИБКА: ') + $_.Exception.Message) -ForegroundColor Red
    exit 1
} finally {
    if ($localeTemp) { Remove-Item -LiteralPath $localeTemp -Force -ErrorAction SilentlyContinue }
}

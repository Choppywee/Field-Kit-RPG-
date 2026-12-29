#requires -Version 5.1
$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest
$setup=Join-Path (Split-Path -Parent $PSScriptRoot) 'installer\FieldKit_Setup.ps1'
$tokens=$null; $errors=$null
$ast=[System.Management.Automation.Language.Parser]::ParseFile($setup,[ref]$tokens,[ref]$errors)
if ($errors.Count) { throw ($errors | Out-String) }
# Reuse the production functions and data exactly, without running the setup.
foreach ($node in $ast.EndBlock.Statements) {
    if ($node -is [System.Management.Automation.Language.FunctionDefinitionAst] -or
        ($node -is [System.Management.Automation.Language.AssignmentStatementAst] -and $node.Left.Extent.Text -match '^\$script:(RunnerPattern|RunnerProcessPattern|LayoutFolders)$')) {
        . ([scriptblock]::Create($node.Extent.Text))
    }
}
$fixture=Join-Path ([IO.Path]::GetTempPath()) ('FieldKitRunnerTest-'+[guid]::NewGuid().ToString('N'))
function Check($condition,[string]$message) { if (-not $condition) { throw $message } }
function Put([string]$Path,[string]$Value='marker') { [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($Path)); [IO.File]::WriteAllText($Path,$Value) }
function Root([string]$Rel,[switch]$Linux,[switch]$Hook) {
    $p=Join-Path $fixture $Rel
    if ($Linux) { Put (Join-Path $p 'libvise_core.so') }
    else { Put (Join-Path $p 'vise_core.dll') }
    Put (Join-Path $p 'vise.ini') '[vise]'
    if ($Hook) { Put (Join-Path $p 'vise_kelvaroq_hook.dll') }
    $p
}
try {
    $windows=@(
        (Root 'Games\VODKA\bin'),
        (Root 'Games\LarpCity\Larp\bin'),
        (Root 'Games\AURA\engine'),
        (Root 'Games\Darner\native\amd'),
        (Root 'Games\Tequila'),
        (Root 'Games\Hustler\target\x86_64-pc-windows-msvc\release'),
        (Root 'VIctoryBogdy\launcher\versions\v16'),
        (Root 'AmericasLauncher\sources\ReVIctory\runtime\bin'),
        (Root 'Coroq\mods\my hook' -Hook),
        (Root 'Kelvaroq\script-hooks\vise' -Hook),
        (Root 'Custom\nested\build'),
        (Root 'Games\PengVIn\bin')
    )
    $linux=Root 'Games\xmem' -Linux
    Put (Join-Path $fixture 'Games\bogus-VODKA\vise_core.dll')
    Put (Join-Path $fixture 'Games\bogus-Vesper\vise.ini')
    Put (Join-Path $fixture 'Games\Vesper\vesper.exe')
    $custom=$windows[10]
    $config=Join-Path $fixture 'launcher-config.json'
    Put $config (@{runner=@{path=$custom};other=@('https://example.invalid/','not a folder')} | ConvertTo-Json -Depth 5)
    $results=@(Search-ViseRoots -Seeds @($fixture,(Join-Path $fixture 'Games'),$windows[0]) -ConfigFiles @($config))
    Check (@($results | Where-Object Platform -eq Windows).Count -eq $windows.Count) 'Expected Windows roots were not detected/deduplicated'
    Check (@($results | Where-Object Platform -eq Linux).Count -eq 1) 'Native Linux detection failed'
    Check (@($results | Where-Object Platform -eq 'Needs VISE').Count -eq 1) 'Runner without VISE was not identified'
    foreach ($p in $windows) { Check ($results.Path -contains $p) "Missing $p" }
    Check (@($results | Where-Object Name -like '*script hook*').Count -eq 2) 'Script hook labels missing'
    $manual=@(Search-ViseRoots -Seeds @((Join-Path $fixture 'Custom')) -Explicit)
    Check ($manual.Count -eq 1 -and $manual[0].Path -eq $custom) 'Manual parent resolution failed'
    Check (@(Search-ViseRoots -Seeds @($fixture) -MaxDepth 0).Count -eq 0) 'Depth bound ignored'
    $Yes=$true; $prompts=@('',''); $Language='en'
    $refused=$false
    try { Select-ViseCandidate $results | Out-Null } catch { $refused=$_.Exception.Message -match 'Multiple VISE' }
    Check $refused 'Unattended ambiguous selection was not blocked'
    Check ((Select-ViseCandidate @($results | Where-Object Path -eq $custom)) -eq $custom) 'Unique unattended selection failed'
    foreach($name in @('vodka','victory-amd','revictory','larp','darner-native','hustler2','coroq-cli','kelvaroq','tequila','aura','game_scarlett_master')) { Check ($name -match $script:RunnerProcessPattern) "Missing process guard $name" }
    Check (-not ('powershell' -match $script:RunnerProcessPattern)) 'Installer process would block itself'
    # Discovery and selection must not create mod payloads or backups.
    Check (@(Get-ChildItem -LiteralPath $fixture -Recurse -Directory | Where-Object Name -eq 'FieldKit_Backups').Count -eq 0) 'Read-only discovery wrote files'
    Write-Host 'PASS Windows runner discovery fixture'
} finally { if (Test-Path -LiteralPath $fixture) { Remove-Item -LiteralPath $fixture -Recurse -Force } }

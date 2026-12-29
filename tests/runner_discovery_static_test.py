"""Source-level checks only. Run runner_discovery_windows_test.ps1 for actual PowerShell."""
from pathlib import Path
import re
root=Path(__file__).resolve().parents[1]
raw=(root/'installer/FieldKit_Setup.ps1').read_bytes()
assert raw.startswith(b'\xef\xbb\xbf')
s=raw.decode('utf-8-sig')
def pattern(name):
    return re.compile(re.search(r"\$script:"+name+r" = '([^']+)'",s)[1])
r=pattern('RunnerPattern')
names='VODKA Tequila Aura LarpCity CNF-Larp Larp-AMD LarpSandwich LARPSLOP VIctory ReVIctory Bogdy Vesper Darner Hustler Macko CoinTosser DILIH Jaxe Sousa MiniXS Foxhound OceanDrive Anachronic GIMZZY Coroq Kelvaroq PengVIn xmem DarlingLucia JustCity Clancy Kestrel ReVIve'.split()
assert all(r.search(n) for n in names)
p=pattern('RunnerProcessPattern')
assert all(p.fullmatch(n) for n in ['vodka','victory-amd','revictory','larp','darner-native','hustler2','coroq-cli','kelvaroq','tequila','aura','game_scarlett_master'])
assert not p.fullmatch('powershell')
l=pattern('LayoutFolders')
assert all(l.fullmatch(n) for n in ['bin','engine','runtime','native','amd','target','release','x86_64-pc-windows-msvc','versions','sources','mods','script-hooks'])
assert "Platform='Needs VISE'" in s
assert 'Test-ViseRoot $dir' in s and 'libvise_core.so' in s and "Platform='Linux'" in s
assert "$Candidates | Where-Object {$_.Platform -eq 'Windows'}" in s
assert 'Multiple VISE installations detected. Supply -VisePath' in s
assert '$Root = Find-ViseRoot' in s and '-ListRunners' in (root/'installer/README.txt').read_text()
assert 'ReparsePoint' in s and '$MaxDirectories' in s and '$MaxDepth' in s
assert 'Get-ItemProperty -Path $key' in s and 'Get-ConfigPathHints $json' in s
assert s.count('Assert-GameClosed $Root')==3
assert 'Get-ViseDirectories $Root' in s and 'Assert-PackageBudget $fieldkitPackageRoot $plan' in s
assert 'Assert-SafeDirectory $Root' in s
assert 'invoke-expression' not in s.lower()
print(f'PASS runner detection static coverage: {len(names)} names, process/layout patterns, selection and existing write safety. Windows execution not performed.')

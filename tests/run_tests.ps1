# Runs LuemPlian.ahk --test against tests/test_cases.tsv
param([string]$Ahk = "")
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
if (-not $Ahk) {
    $Ahk = @("$env:ProgramFiles\AutoHotkey\v2\AutoHotkey64.exe",
             "$env:LOCALAPPDATA\Programs\AutoHotkey\v2\AutoHotkey64.exe") |
        Where-Object { Test-Path $_ } | Select-Object -First 1
}
if (-not $Ahk) { Write-Host "AutoHotkey v2 not found. Use -Ahk <path to AutoHotkey64.exe>"; exit 2 }

$utf8 = New-Object System.Text.UTF8Encoding($false)
$lines = [IO.File]::ReadAllLines((Join-Path $PSScriptRoot "test_cases.tsv"), $utf8)
$cases = @($lines | Select-Object -Skip 1 | Where-Object { $_ } | ForEach-Object { ,($_.Split("`t")) })
# Run a copy from a temp folder: LuemPlian.ahk uses #SingleInstance Force, so running
# the original would close the LuemPlian that is already open.
$tmp = Join-Path ([IO.Path]::GetTempPath()) ("LuemPlian-test-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $tmp | Out-Null
$in  = Join-Path $tmp "input.txt"
$out = Join-Path $tmp "output.txt"
try {
    foreach ($f in "LuemPlian.ahk", "th_words.txt", "en_words.txt", "tech_words.txt") {
        Copy-Item -LiteralPath (Join-Path $root $f) -Destination $tmp
    }
    [IO.File]::WriteAllText($in, (($cases | ForEach-Object { $_[1] }) -join "`n"), $utf8)
    $script = Join-Path $tmp "LuemPlian.ahk"
    $p = Start-Process -FilePath $Ahk -ArgumentList "/ErrorStdOut `"$script`" --test `"$in`" `"$out`"" -Wait -PassThru
    if ($p.ExitCode -ne 0) { Write-Host "Script failed, exit code $($p.ExitCode)"; exit 2 }
    $got = [IO.File]::ReadAllText($out, $utf8).Split("`n")
} finally { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }

$bad = 0; $known = 0
for ($i = 0; $i -lt $cases.Count; $i++) {
    $c = $cases[$i]
    if ([string]::Equals($got[$i], $c[2], [StringComparison]::Ordinal)) { continue }
    if ($c[0] -eq "known-limit") { $known++; continue }
    $bad++; Write-Host "[$($c[0])] $($c[1]) => $($got[$i]) (expected $($c[2]))"
}
Write-Host "$($cases.Count) cases, $bad failed, $known known limits"
exit ([int]($bad -gt 0))

# Reverts Enable-PrintScreenTakeover.ps1: Win+Shift+S goes back to Windows Snip.
$roots = "$env:LOCALAPPDATA\ShareXg", "$env:USERPROFILE\Documents\ShareX"
$root = $roots | Where-Object { Test-Path "$_\HotkeysConfig.json" } | Select-Object -First 1
$proc = Get-Process ShareX -ErrorAction SilentlyContinue | Select-Object -First 1
$exe = if ($proc) { $proc.Path } else { $null }
if ($proc) { Stop-Process -Id $proc.Id -Force; Start-Sleep 1 }
if ($root) {
  $cfg = "$root\HotkeysConfig.json"
  $j = Get-Content $cfg -Raw | ConvertFrom-Json
  $j.Hotkeys = @($j.Hotkeys | Where-Object { -not ($_.HotkeyInfo.Hotkey -eq 'S, Shift' -and $_.HotkeyInfo.Win) })
  $j | ConvertTo-Json -Depth 50 | Set-Content $cfg -Encoding UTF8
}
Remove-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' DisabledHotkeys -ErrorAction SilentlyContinue
Stop-Process -Name explorer -Force
Start-Sleep 3
if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) { Start-Process explorer.exe }
if ($exe) { Start-Sleep 2; Start-Process $exe -ArgumentList '-silent' }
'Undone. Win+Shift+S opens Windows Snip again. (Print Screen key setting left off; turn it on in Settings > Accessibility > Keyboard if wanted.)'

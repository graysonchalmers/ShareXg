# Makes Print Screen and Win+Shift+S both run ShareX region capture.
# Some laptops (Lenovo Fn lock) send Win+Shift+S from the Print Screen key, which Windows routes to Snip.
# Undo: Disable-PrintScreenTakeover.ps1
$ErrorActionPreference = 'Stop'
$roots = "$env:LOCALAPPDATA\ShareXg", "$env:USERPROFILE\Documents\ShareX"
$root = $roots | Where-Object { Test-Path "$_\HotkeysConfig.json" } | Select-Object -First 1
if (-not $root) { throw "HotkeysConfig.json not found in: $($roots -join ', '). Run ShareX once first." }
$cfg = "$root\HotkeysConfig.json"
$bak = "$root\HotkeysConfig.before-printscreen-takeover.json"
$proc = Get-Process ShareX -ErrorAction SilentlyContinue | Select-Object -First 1
$exe = if ($proc) { $proc.Path } else { $null }

# 1. Windows: stop the Print Screen key opening Snipping Tool, and free Win+Shift+S
Set-ItemProperty 'HKCU:\Control Panel\Keyboard' PrintScreenKeyForSnippingEnabled 0 -Type DWord
Set-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' DisabledHotkeys 'S' -Type String

# 2. ShareX: stop it (so it can't overwrite the config on exit), then add the hotkey
if ($proc) { Stop-Process -Id $proc.Id -Force; Start-Sleep 1 }
if (-not (Test-Path $bak)) { Copy-Item $cfg $bak }
$j = Get-Content $cfg -Raw | ConvertFrom-Json
if (-not ($j.Hotkeys | Where-Object { $_.HotkeyInfo.Hotkey -eq 'S, Shift' -and $_.HotkeyInfo.Win })) {
  $tpl = $j.Hotkeys | Where-Object { $_.TaskSettings.Job -eq 'RectangleRegion' } | Select-Object -First 1
  if (-not $tpl) { throw 'No RectangleRegion hotkey to copy. Add a region capture hotkey in ShareX first.' }
  $new = $tpl | ConvertTo-Json -Depth 50 | ConvertFrom-Json
  $new.HotkeyInfo.Hotkey = 'S, Shift'; $new.HotkeyInfo.Win = $true
  $j.Hotkeys += $new
  $j | ConvertTo-Json -Depth 50 | Set-Content $cfg -Encoding UTF8
}

# 3. Explorer re-reads DisabledHotkeys only on restart
Stop-Process -Name explorer -Force
Start-Sleep 3
if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) { Start-Process explorer.exe }
if ($exe) { Start-Sleep 2; Start-Process $exe -ArgumentList '-silent' }
"Done. Print Screen and Win+Shift+S now run ShareX region capture. Config: $cfg"

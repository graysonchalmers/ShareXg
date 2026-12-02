# Print Screen takeover

Makes **Print Screen** and **Win+Shift+S** both run ShareX region capture.

Why: on some laptops (Lenovo with Fn lock on) the Print Screen key does not send Print Screen. It sends Win+Shift+S, which Windows routes to Snipping Tool. ShareX can't register Win+Shift+S while Windows owns it.

What `Enable-PrintScreenTakeover.ps1` does (current user only, no admin):
1. Turns off "Use the Print screen key to open screen capture".
2. Frees Win+Shift+S from Windows (`HKCU\...\Explorer\Advanced\DisabledHotkeys = S`), restarting Explorer.
3. Adds a Win+Shift+S hotkey to ShareX that copies your Region capture hotkey, and restarts ShareX. Backs up `HotkeysConfig.json` first.

Works with ShareXg (`%LOCALAPPDATA%\ShareXg`) and stock ShareX (`Documents\ShareX`).

```powershell
powershell -NoProfile -File .\Enable-PrintScreenTakeover.ps1
```

Undo:

```powershell
powershell -NoProfile -File .\Disable-PrintScreenTakeover.ps1
```

Side effect: while enabled, Win+Shift+S never opens Windows Snip (that's the point). Explorer restarts briefly when you run either script.

# CLAUDE.md: ShareXg

Slim public GPL-3 fork of ShareX (C#, WinForms + Avalonia). Read `HANDOFF.md` first: it has the North Star, current state and rules.

- **Build:** `dotnet build ShareX/ShareX.csproj -c Release -r win-x64 -maxcpucount:1` (.NET 11 SDK, Windows). There are no test projects; the gate is the build plus the off-screen harnesses in HANDOFF (`ShareX.exe -multi -sandbox -silent -NoHotkeys -RenderMain <dir>` etc.).
- **Public repo:** no personal paths, emails, hostnames or screenshots in commits.
- **GitHub:** `gh` defaults to upstream ShareX/ShareX. Always pass `-R graysonchalmers/ShareXg`. Work lands by PR; never push to `main`.
- **Upstream sync:** `Scripts/Sync-Upstream.ps1` merges into `sync/<date>` and aborts on conflict. Keep ShareXg-only changes small so merges stay cheap.
- **`.agents/skills/` are upstream's** and target ShareX/ShareX, not this fork.
- **Do not run** the live harness `-TestRegionOverlay` or any recording/keypress test on a screen someone is using without asking.

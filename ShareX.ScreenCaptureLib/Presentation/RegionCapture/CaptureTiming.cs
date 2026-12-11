#nullable enable
using System;
using System.Diagnostics;

namespace ShareX.ScreenCaptureLib.Presentation.RegionCapture;

/// <summary>
/// ShareXg debug: hotkey-to-overlay timing. Written only while %LOCALAPPDATA%\ShareXg\capture-timing.txt exists
/// (create an empty file to turn it on, delete it to turn it off). Each line is ms since the last <see cref="Start"/>.
/// </summary>
public static class CaptureTiming
{
    private const long MaxBytes = 1024 * 1024;
    private static readonly string LogPath = System.IO.Path.Combine(
        Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "ShareXg", "capture-timing.txt");
    private static readonly Stopwatch Clock = new();
    private static bool _enabled;

    /// <summary>Begin a new run (hotkey pressed). Re-checks the switch file once per run.</summary>
    public static void Start(string what)
    {
        try
        {
            System.IO.FileInfo file = new(LogPath);
            _enabled = file.Exists && file.Length < MaxBytes;
        }
        catch
        {
            _enabled = false;
        }

        Clock.Restart();
        Mark("---- " + what);
    }

    public static void Mark(string what)
    {
        if (!_enabled)
        {
            return;
        }

        try
        {
            System.IO.File.AppendAllText(LogPath,
                $"{DateTime.Now:HH:mm:ss.fff} +{Clock.Elapsed.TotalMilliseconds,7:F1}ms {what}{Environment.NewLine}");
        }
        catch
        {
        }
    }
}

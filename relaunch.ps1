# VPX VR Launcher - start a table and bring the launcher back afterwards.
#
# Called hidden by the launcher:
#   powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File relaunch.ps1 `
#       -VpxExe "...\VPinballX_BGFX64.exe" -Table "...\tables\X.vpx" or "...\tables\X (Maker 1991)\X.vpx" -Launcher "...\VPX_VR_Launcher.exe" [-ProjDir "..."]
#       [-StartBat "...\tables\X (Maker 1991)\X.bat"]
#
# Start file: if the table has a .bat with the same name next to the .vpx (e.g. written by
# Spike2Vpx), the launcher passes it as -StartBat. It has priority: the .bat is started instead
# of VPX and decides itself which VPX program and options it uses. This script then waits for
# the VPX process the .bat opens, watches it like its own (dialogs, focus guard, editor) and,
# after VPX has closed, waits for the .bat to finish its own clean-up. The .bat is never ended.
#
# Steps:
#   1. Start VPX with the table (program from the launcher, options from launcher_settings.ini:
#      vpx_args_a..d for the table's VPX variant; older files: vpx_arguments)
#   2. Wait until VPX closes. If VPX stays open in its editor after the table
#      (VPX 10.8 without -minimized), close it (close_vpx_editor=true)
#       While VPX runs, every new VPX dialog (e.g. a VBScript "Script Runtime Error")
#       is written to the log with its text. Nothing is closed: someone is playing.
#       Focus guard: when the table window appears it is brought to the front, and for the
#       first vpx_focus_seconds (default 20) VPX gets the focus back whenever a window of
#       another program (B2S, PinUP, desktop windows ...) takes it.
#   2b. End helper programs the table left running (PinUP, B2S: helper_processes).
#       Only instances that were started during the table, never ones running before
#   3. Wait a moment so the VR runtime releases the headset
#   4. Start the launcher
#   5. Bring the launcher window to the front and CHECK that it stays there (with retries)
#
# Every run writes relaunch.log into this folder (for troubleshooting).
# Keep this file pure ASCII (Windows PowerShell 5.1 reads it without BOM).

param(
    [string]$VpxExe = "",
    [string]$StartBat = "",
    [string]$Variant = "A",
    [Parameter(Mandatory = $true)][string]$Table,
    [Parameter(Mandatory = $true)][string]$Launcher,
    [string]$ProjDir = "",
    [int]$SettleMs = 1000,
    [string]$WindowTitle = "VPX_VR_Launcher"
)

$log = Join-Path $PSScriptRoot "relaunch.log"
Set-Content -Path $log -Value "" -Encoding UTF8
# relaunch_history.log keeps all runs (renamed to relaunch_history.old.log at 1 MB), so a rare
# problem can still be read after more tables were played.
$historyLog = Join-Path $PSScriptRoot "relaunch_history.log"
try {
    if ((Test-Path -LiteralPath $historyLog) -and (Get-Item -LiteralPath $historyLog).Length -gt 1MB) {
        Move-Item -LiteralPath $historyLog -Destination (Join-Path $PSScriptRoot "relaunch_history.old.log") -Force
    }
    Add-Content -Path $historyLog -Value ("==== {0} ====" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss")) -Encoding UTF8
} catch { }
function Log([string]$msg) {
    $line = "{0}  {1}" -f (Get-Date -Format "HH:mm:ss.fff"), $msg
    Add-Content -Path $log -Value $line -Encoding UTF8
    try { Add-Content -Path $historyLog -Value $line -Encoding UTF8 } catch { }
}

# --- Settings from launcher_settings.ini (same folder) --------------------------
$VpxArgs = "-minimized -play"
$Variant = $Variant.Trim().ToUpper()
if ($Variant -notmatch '^[A-D]$') { $Variant = "A" }
$argsKey = "vpx_args_" + $Variant.ToLower()
$legacyArgs = ""
$variantArgs = ""
$CloseEditor = $true
$FocusSeconds = 20
$HelperList = "B2SBackglassServerEXE, PinUpDisplay, PinUpPlayer"
$VpxExeNames = @{}   # process names of the configured VPX programs (for a start file's VPX)
$ini = Join-Path $PSScriptRoot "launcher_settings.ini"
if (Test-Path -LiteralPath $ini) {
    foreach ($line in [System.IO.File]::ReadAllLines($ini)) {
        $l = $line.Trim()
        if ($l -match '^vpx_arguments\s*=(.*)$') {
            $legacyArgs = $Matches[1].Trim().Trim('"').Trim()
        } elseif ($l -match ('^' + $argsKey + '\s*=(.*)$')) {
            $variantArgs = $Matches[1].Trim().Trim('"').Trim()
        } elseif ($l -match '^vpx_exe(_[a-d])?\s*=(.*)$') {
            $v = $Matches[2].Trim().Trim('"').Trim()
            if ($v) { $VpxExeNames[[System.IO.Path]::GetFileNameWithoutExtension($v).ToLower()] = $true }
        } elseif ($l -match '^helper_processes\s*=(.*)$') {
            $HelperList = $Matches[1].Trim().Trim('"')
        } elseif ($l -match '^vpx_focus_seconds\s*=(.*)$') {
            $n = 0
            if ([int]::TryParse($Matches[1].Trim().Trim('"'), [ref]$n)) { $FocusSeconds = [Math]::Max(0, $n) }
        } elseif ($l -match '^close_vpx_editor\s*=(.*)$') {
            $CloseEditor = @('true', '1', 'yes', 'ja') -contains $Matches[1].Trim().Trim('"').ToLower()
        }
    }
}
# Options of the variant; variant A also accepts the older key vpx_arguments
if ($variantArgs -ne "") { $VpxArgs = $variantArgs }
elseif ($Variant -eq "A" -and $legacyArgs -ne "") { $VpxArgs = $legacyArgs }
# Helper names: comma separated, ".exe" optional, empty list = feature off
$HelperNames = @($HelperList.Split(',') | ForEach-Object { ($_.Trim() -replace '(?i)\.exe$', '').Trim() } | Where-Object { $_ -ne '' })
if ($StartBat) {
    Log "Start file (has priority, chooses VPX program and options itself): $StartBat"
} else {
    Log "VPX variant: $Variant  |  program: $VpxExe"
}
Log "VPX arguments: $VpxArgs  |  close_vpx_editor: $CloseEditor  |  vpx_focus_seconds: $FocusSeconds"
Log ("Helper programs to end after the table: {0}" -f $(if ($HelperNames.Count) { $HelperNames -join ', ' } else { '(none)' }))

function Get-HelperProcesses {
    if ($HelperNames.Count -eq 0) { return @() }
    return @(Get-Process -Name $HelperNames -ErrorAction SilentlyContinue)
}

try {
Add-Type -ErrorAction Stop @"
using System;
using System.Text;
using System.Collections.Generic;
using System.Runtime.InteropServices;
public static class LauncherFocus {
    public delegate bool EnumProc(IntPtr h, IntPtr l);
    [DllImport("user32.dll")] static extern bool EnumWindows(EnumProc cb, IntPtr l);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder sb, int max);
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetClassName(IntPtr h, StringBuilder sb, int max);
    [DllImport("user32.dll")] static extern bool EnumChildWindows(IntPtr parent, EnumProc cb, IntPtr l);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr SendMessageTimeout(IntPtr h, uint msg, IntPtr wParam, StringBuilder lParam, uint flags, uint timeout, out IntPtr result);
    [DllImport("kernel32.dll")] static extern uint GetCurrentThreadId();
    [DllImport("user32.dll")] static extern bool AttachThreadInput(uint a, uint b, bool attach);
    [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] static extern bool SetForegroundWindow(IntPtr hWnd);
    [DllImport("user32.dll")] static extern bool BringWindowToTop(IntPtr hWnd);
    [DllImport("user32.dll")] static extern IntPtr SetActiveWindow(IntPtr hWnd);
    [DllImport("user32.dll")] static extern IntPtr SetFocus(IntPtr hWnd);
    [DllImport("user32.dll")] static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
    [DllImport("user32.dll")] static extern bool IsIconic(IntPtr hWnd);
    [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr hWnd, out RECT r);
    [DllImport("user32.dll")] static extern bool SetCursorPos(int x, int y);
    [DllImport("user32.dll")] static extern void mouse_event(uint f, uint dx, uint dy, uint d, UIntPtr e);
    [DllImport("user32.dll")] static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
    [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }

    // Titles of all visible windows of a process
    public static string[] WindowTitles(int pid) {
        var list = new List<string>();
        EnumWindows(delegate (IntPtr h, IntPtr l) {
            uint p;
            GetWindowThreadProcessId(h, out p);
            if (p == (uint)pid && IsWindowVisible(h)) {
                var sb = new StringBuilder(256);
                GetWindowText(h, sb, 256);
                if (sb.Length > 0) list.Add(sb.ToString());
            }
            return true;
        }, IntPtr.Zero);
        return list.ToArray();
    }

    // Visible top-level window with a title that belongs to this process.
    // Prefers a window whose title contains 'want' (the Godot window is "VPX_VR_Launcher...").
    public static IntPtr FindProcessWindow(int pid, string want) {
        IntPtr best = IntPtr.Zero, any = IntPtr.Zero;
        EnumWindows(delegate (IntPtr h, IntPtr l) {
            uint p;
            GetWindowThreadProcessId(h, out p);
            if (p == (uint)pid && IsWindowVisible(h)) {
                var sb = new StringBuilder(256);
                GetWindowText(h, sb, 256);
                if (sb.Length > 0) {
                    if (any == IntPtr.Zero) any = h;
                    if (sb.ToString().IndexOf(want, StringComparison.OrdinalIgnoreCase) >= 0) { best = h; return false; }
                }
            }
            return true;
        }, IntPtr.Zero);
        return best != IntPtr.Zero ? best : any;
    }

    // Text of a control in another process (GetWindowText does not work across processes)
    static string ControlText(IntPtr h) {
        var sb = new StringBuilder(2048);
        IntPtr r;
        SendMessageTimeout(h, 0x000D /*WM_GETTEXT*/, (IntPtr)2048, sb, 0x0002 /*SMTO_ABORTIFHUNG*/, 200, out r);
        return sb.ToString();
    }

    // Dialog windows of a process: standard dialogs (class #32770) or titles with "Script".
    // Returns "handle|title|text of the static controls" per dialog.
    public static string[] Dialogs(int pid) {
        var list = new List<string>();
        EnumWindows(delegate (IntPtr h, IntPtr l) {
            uint p;
            GetWindowThreadProcessId(h, out p);
            if (p == (uint)pid && IsWindowVisible(h)) {
                var cls = new StringBuilder(64);
                GetClassName(h, cls, 64);
                var tb = new StringBuilder(256);
                GetWindowText(h, tb, 256);
                string title = tb.ToString();
                if (cls.ToString() == "#32770" || title.IndexOf("Script", StringComparison.OrdinalIgnoreCase) >= 0) {
                    var text = new StringBuilder();
                    EnumChildWindows(h, delegate (IntPtr c, IntPtr l2) {
                        var cc = new StringBuilder(64);
                        GetClassName(c, cc, 64);
                        string cn = cc.ToString();
                        if (cn == "Static" || cn == "Edit" || cn == "RichEdit20W") {
                            string t = ControlText(c).Trim();
                            if (t.Length > 0) { if (text.Length > 0) text.Append(" / "); text.Append(t); }
                        }
                        return true;
                    }, IntPtr.Zero);
                    list.Add(h.ToInt64() + "|" + title + "|" + text.ToString().Replace("\r", " ").Replace("\n", " "));
                }
            }
            return true;
        }, IntPtr.Zero);
        return list.ToArray();
    }

    public static bool IsForeground(IntPtr h) { return GetForegroundWindow() == h; }

    // The VPX table window ("Visual Pinball Player"), not the editor ("Visual Pinball - [table]")
    public static IntPtr FindPlayerWindow(int pid) {
        IntPtr found = IntPtr.Zero;
        EnumWindows(delegate (IntPtr h, IntPtr l) {
            uint p;
            GetWindowThreadProcessId(h, out p);
            if (p == (uint)pid && IsWindowVisible(h)) {
                var sb = new StringBuilder(256);
                GetWindowText(h, sb, 256);
                string t = sb.ToString();
                if ((t.IndexOf("Player", StringComparison.OrdinalIgnoreCase) >= 0 || t.IndexOf("Desktop Display", StringComparison.OrdinalIgnoreCase) >= 0) && !t.StartsWith("Visual Pinball - ")) {
                    found = h;
                    return false;
                }
            }
            return true;
        }, IntPtr.Zero);
        return found;
    }

    // Process id of the window that has the keyboard focus
    public static int ForegroundPid() {
        uint p;
        GetWindowThreadProcessId(GetForegroundWindow(), out p);
        return (int)p;
    }

    public static string ForegroundTitle() {
        var sb = new StringBuilder(256);
        GetWindowText(GetForegroundWindow(), sb, 256);
        return sb.ToString();
    }

    // 1. Tapping Alt lifts the Windows foreground lock for this process.
    // 2. Attaching to the input of the current foreground thread lets us hand the
    //    keyboard focus over directly (SetForegroundWindow alone is sometimes refused).
    public static bool Bring(IntPtr h) {
        if (IsIconic(h)) ShowWindow(h, 9); // SW_RESTORE
        keybd_event(0x12, 0, 0, UIntPtr.Zero);
        keybd_event(0x12, 0, 2, UIntPtr.Zero);
        uint dummy;
        uint me = GetCurrentThreadId();
        uint fgThread = GetWindowThreadProcessId(GetForegroundWindow(), out dummy);
        uint target = GetWindowThreadProcessId(h, out dummy);
        bool a1 = fgThread != 0 && fgThread != me && AttachThreadInput(me, fgThread, true);
        bool a2 = target != 0 && target != me && AttachThreadInput(me, target, true);
        BringWindowToTop(h);
        SetForegroundWindow(h);
        SetActiveWindow(h);
        SetFocus(h);
        if (a1) AttachThreadInput(me, fgThread, false);
        if (a2) AttachThreadInput(me, target, false);
        return IsForeground(h);
    }

    // Title and rectangle of a window, for the log
    public static string Describe(IntPtr h) {
        var sb = new StringBuilder(256);
        GetWindowText(h, sb, 256);
        RECT r;
        GetWindowRect(h, out r);
        return string.Format("'{0}' at {1},{2} - {3},{4}", sb, r.Left, r.Top, r.Right, r.Bottom);
    }

    // Click into the window center, like the user would (the launcher ignores mouse clicks)
    public static void ClickCenter(IntPtr h) {
        RECT r;
        if (!GetWindowRect(h, out r)) return;
        SetCursorPos((r.Left + r.Right) / 2, (r.Top + r.Bottom) / 2);
        mouse_event(0x0002, 0, 0, 0, UIntPtr.Zero);
        mouse_event(0x0004, 0, 0, 0, UIntPtr.Zero);
    }
}
"@
} catch {
    Log "ERROR compiling the window helper: $($_.Exception.Message)"
}

function Test-PlayerWindow([string[]]$titles) {
    # The table window is "Visual Pinball Player"; the editor is "Visual Pinball - [table]"
    foreach ($t in $titles) {
        # VPX 10.9 (BGFX/VR): the table window is "Visual Pinball Desktop Display"
        if (($t -match 'Player' -or $t -match 'Desktop Display') -and $t -notmatch '^Visual Pinball - ') { return $true }
    }
    return $false
}

# --- 1./2. Start VPX and wait ---------------------------------------------------
# Snapshot of helper programs that already run (e.g. a PinUP Popper frontend): never touched
$helpersBefore = @{}
foreach ($p in (Get-HelperProcesses)) { $helpersBefore[$p.Id] = $true }
if ($helpersBefore.Count) { Log ("Helper programs already running before the table (left alone): {0}" -f (($helpersBefore.Keys | ForEach-Object { $_ }) -join ', ')) }

# VPX processes (any VPinball*.exe or a configured VPX program): to find the VPX a start file opens
function Get-VpxProcesses {
    return @(Get-Process -ErrorAction SilentlyContinue | Where-Object {
        $_.ProcessName -like 'VPinball*' -or $VpxExeNames.ContainsKey($_.ProcessName.ToLower()) })
}

$starter = $null
try {
    Log "Starting VPX: $Table"
    # The table may sit in its own sub folder (VPX 10.9 layout); VPX gets the full path and finds
    # .ini, .vbs, .directb2s etc. next to the .vpx itself.
    Log ("Table: {0} | folder: {1}" -f [System.IO.Path]::GetFileName($Table), [System.IO.Path]::GetDirectoryName($Table))
    if (-not (Test-Path -LiteralPath $Table -PathType Leaf)) { Log "WARNING: table file not found (VPX is started anyway): $Table" }
    $vpx = $null
    if ($StartBat) {
        # Start file instead of VPX (hidden console), then wait for the VPX process it opens.
        # No time limit and nothing is ended: the .bat may first start an emulator or similar.
        $vpxBefore = @{}
        foreach ($p in (Get-VpxProcesses)) { $vpxBefore[$p.Id] = $true }
        $batStart = Get-Date
        $starter = Start-Process -FilePath $env:ComSpec `
                                 -ArgumentList ('/d /c ""{0}""' -f $StartBat) `
                                 -WorkingDirectory (Split-Path -Parent $StartBat) `
                                 -WindowStyle Hidden -PassThru -ErrorAction Stop
        $null = $starter.Handle
        Log ("Start file started (cmd PID {0}), waiting for VPX ..." -f $starter.Id)
        $nextNote = 15
        while ($null -eq $vpx -and -not $starter.HasExited) {
            $vpx = Get-VpxProcesses | Where-Object { -not $vpxBefore.ContainsKey($_.Id) } | Select-Object -First 1
            if ($null -eq $vpx) {
                Start-Sleep -Milliseconds 500
                $secs = ((Get-Date) - $batStart).TotalSeconds
                if ($secs -ge $nextNote) { Log ("Still waiting for VPX from the start file ({0:N0} s)" -f $secs); $nextNote += 15 }
            }
        }
        if ($null -eq $vpx) {
            Log ("Start file ended after {0:N1} s WITHOUT opening VPX (exit code {1})" -f ((Get-Date) - $batStart).TotalSeconds, $starter.ExitCode)
        } else {
            Log ("VPX opened by the start file after {0:N1} s: {1} (PID {2}) {3}" -f ((Get-Date) - $batStart).TotalSeconds, $vpx.ProcessName, $vpx.Id, $(try { $vpx.Path } catch { "" }))
        }
    } else {
        $vpx = Start-Process -FilePath $VpxExe `
                             -ArgumentList ('{0} "{1}"' -f $VpxArgs, $Table) `
                             -WorkingDirectory (Split-Path -Parent $VpxExe) `
                             -PassThru -ErrorAction Stop
    }
    if ($null -ne $vpx) { $null = $vpx.Handle }   # otherwise ExitCode is empty after waiting (PowerShell quirk)

    # Poll instead of WaitForExit: we also want to notice when VPX falls back to its
    # editor after the table. (Start-Process -Wait would also wait for B2S child processes.)
    $seenPlayer = $false
    $noPlayerSince = $null
    $lastTitles = ""
    $seenDialogs = @{}
    $scriptErrors = 0
    $playerSince = $null      # when the table window appeared (focus guard)
    $focusTakes = 0
    $vpxClicked = $false
    while ($null -ne $vpx -and -not $vpx.HasExited) {
        $titles = @()
        try { $titles = [LauncherFocus]::WindowTitles($vpx.Id) } catch { }
        $joined = $titles -join " | "
        if ($joined -ne $lastTitles) { Log "VPX windows: $joined"; $lastTitles = $joined }

        # Log every new VPX dialog once (script errors are only logged, never closed)
        $dialogs = @()
        try { $dialogs = [LauncherFocus]::Dialogs($vpx.Id) } catch { }
        foreach ($d in $dialogs) {
            $parts = $d.Split([char[]]@('|'), 3)
            if ($parts.Count -lt 3 -or $seenDialogs.ContainsKey($parts[0])) { continue }
            $seenDialogs[$parts[0]] = $true
            $text = $parts[2]
            if ($text.Length -gt 500) { $text = $text.Substring(0, 500) + " ..." }
            if (("{0} {1}" -f $parts[1], $text) -match 'Script|VBScript') {
                $scriptErrors++
                Log ("SCRIPT ERROR in the table: '{0}': {1}" -f $parts[1], $text)
            } else {
                Log ("VPX dialog: '{0}': {1}" -f $parts[1], $text)
            }
        }

        # Focus guard: keep the keyboard focus on VPX during the first seconds of the table
        if ($FocusSeconds -gt 0) {
            $ph = [IntPtr]::Zero
            try { $ph = [LauncherFocus]::FindPlayerWindow($vpx.Id) } catch { }
            if ($ph -ne [IntPtr]::Zero) {
                if ($null -eq $playerSince) {
                    $playerSince = Get-Date
                    Log ("Table window: {0}" -f [LauncherFocus]::Describe($ph))
                }
                if (((Get-Date) - $playerSince).TotalSeconds -le $FocusSeconds) {
                    # VPX 10.9 has several own windows (Virtual DMD, ...): the table window itself
                    # must have the focus, not just any window of the VPX process
                    if (-not [LauncherFocus]::IsForeground($ph)) {
                        $focusTakes++
                        if ($focusTakes -le 10) {
                            Log ("VPX does not have the focus ('{0}' has it) -> bringing VPX to the front" -f [LauncherFocus]::ForegroundTitle())
                        }
                        [void][LauncherFocus]::Bring($ph)
                        if ($focusTakes -ge 3 -and -not $vpxClicked -and -not [LauncherFocus]::IsForeground($ph)) {
                            Log "Still no focus -> clicking into the VPX table window"
                            [LauncherFocus]::ClickCenter($ph)
                            $vpxClicked = $true
                        }
                    }
                }
            }
        }

        if (Test-PlayerWindow $titles) {
            $seenPlayer = $true
            $noPlayerSince = $null
        } elseif ($seenPlayer -and $CloseEditor) {
            if ($null -eq $noPlayerSince) {
                $noPlayerSince = Get-Date
            } elseif (((Get-Date) - $noPlayerSince).TotalSeconds -ge 3) {
                Log "Table closed but VPX is still open -> closing VPX"
                [void]$vpx.CloseMainWindow()
                if (-not $vpx.WaitForExit(8000)) {
                    Log "VPX did not close -> stopping it"
                    Stop-Process -Id $vpx.Id -Force -ErrorAction SilentlyContinue
                    [void]$vpx.WaitForExit(5000)
                }
                break
            }
        }
        Start-Sleep -Milliseconds 500
    }
    if ($null -ne $vpx) { Log "VPX closed (exit code $($vpx.ExitCode))" }
    if ($focusTakes) { Log "Focus guard brought VPX back $focusTakes time(s)" }
    if ($scriptErrors) { Log "Script errors during this table: $scriptErrors (see above)" }
} catch {
    Log "ERROR starting VPX: $($_.Exception.Message)"
}

# The start file usually still cleans up after VPX (e.g. stops its emulator, restores settings):
# wait for it (up to 2 minutes, only watched - never ended)
if ($null -ne $starter -and -not $starter.HasExited) {
    Log "Waiting for the start file to finish ..."
    $endWait = Get-Date
    while (-not $starter.HasExited -and ((Get-Date) - $endWait).TotalSeconds -lt 120) { Start-Sleep -Milliseconds 500 }
    if ($starter.HasExited) { Log ("Start file finished after {0:N1} s (exit code {1})" -f ((Get-Date) - $endWait).TotalSeconds, $starter.ExitCode) }
    else { Log "Start file still running after 120 s - launcher is started anyway (the start file is left alone)" }
}

# --- 2b. End helper programs the table left running ------------------------------
function Get-NewHelpers {
    return @(Get-HelperProcesses | Where-Object { -not $helpersBefore.ContainsKey($_.Id) })
}
$left = Get-NewHelpers
if ($left.Count) {
    Log ("Helper programs still running after VPX: {0}" -f (($left | ForEach-Object { "$($_.ProcessName) (PID $($_.Id))" }) -join ', '))
    # give them up to 3 s to close by themselves
    for ($i = 0; $i -lt 6 -and $left.Count; $i++) {
        Start-Sleep -Milliseconds 500
        $left = Get-NewHelpers
    }
    foreach ($p in $left) {
        try {
            Stop-Process -Id $p.Id -Force -ErrorAction Stop
            [void]$p.WaitForExit(2000)
            Log ("Still running after VPX: {0} (PID {1}) -> ended" -f $p.ProcessName, $p.Id)
        } catch {
            Log ("ERROR ending {0} (PID {1}): {2}" -f $p.ProcessName, $p.Id, $_.Exception.Message)
        }
    }
    if (-not $left.Count) { Log "Helper programs closed by themselves" }
}

# --- 3. Give the VR runtime time ---------------------------------------------
Start-Sleep -Milliseconds $SettleMs

# --- 4. Start the launcher ----------------------------------------------------
try {
    if ([string]::IsNullOrWhiteSpace($ProjDir)) {
        $app = Start-Process -FilePath $Launcher -PassThru -ErrorAction Stop
    } else {
        $app = Start-Process -FilePath $Launcher -ArgumentList ('--path "{0}"' -f $ProjDir) -PassThru -ErrorAction Stop
    }
    $null = $app.Handle   # keep the handle, so the exit code can be read later
    $launcherStart = Get-Date
    Log "Launcher started (PID $($app.Id))"
} catch {
    Log "ERROR starting the launcher: $($_.Exception.Message)"
    exit 1
}

# --- 5a. Find the window ------------------------------------------------------
# Only windows of the launcher process count. (Searching by title alone once picked an
# Explorer window showing the folder "VPX_VR_Launcher".)
$hwnd = [IntPtr]::Zero
$deadline = (Get-Date).AddSeconds(30)
while ((Get-Date) -lt $deadline -and $hwnd -eq [IntPtr]::Zero) {
    Start-Sleep -Milliseconds 200
    $app.Refresh()
    if ($app.HasExited) { Log ("Launcher ENDED before its window appeared, after {0:N1} s, exit code {1}" -f ((Get-Date) - $launcherStart).TotalSeconds, $app.ExitCode); exit 1 }
    $h = [LauncherFocus]::FindProcessWindow($app.Id, $WindowTitle)
    if ($h -ne [IntPtr]::Zero) {
        $title = [LauncherFocus]::Describe($h)
        # take a window with the launcher title at once, any other window of the process only after 10 s
        if ($title -like "*$WindowTitle*" -or ((Get-Date) -gt $deadline.AddSeconds(-20))) { $hwnd = $h }
    }
}
if ($hwnd -eq [IntPtr]::Zero) { Log "No launcher window found"; exit 1 }
Log ("Window found: {0}" -f [LauncherFocus]::Describe($hwnd))

# --- 5b. Activate the window with a real click ------------------------------------
# Windows may report the launcher as foreground while Godot still ignores the keyboard
# (seen with VPX 10.8). A real mouse click activates it reliably, exactly like the
# manual click. Wait until Godot and OpenXR are up, then bring it to the front and click.
Start-Sleep -Milliseconds 1500
Log ("Before click: foreground is '{0}'" -f [LauncherFocus]::ForegroundTitle())
[void][LauncherFocus]::Bring($hwnd)
[LauncherFocus]::ClickCenter($hwnd)
Log "Clicked into the launcher window"
Log ("After click: foreground is '{0}'" -f [LauncherFocus]::ForegroundTitle())

# --- 5c. Check that the focus STAYS ------------------------------------------------
# Success only counts when the launcher has been in front for 2.5 s without a break
# (the VR runtime or VPX leftovers can still take the focus shortly after the start).
Start-Sleep -Milliseconds 300
$deadline = (Get-Date).AddSeconds(15)
$stableSince = $null
$attempt = 0
$clicked = $false
$ok = $false
while ((Get-Date) -lt $deadline) {
    if ([LauncherFocus]::IsForeground($hwnd)) {
        if ($null -eq $stableSince) { $stableSince = Get-Date }
        elseif (((Get-Date) - $stableSince).TotalSeconds -ge 2.5) { $ok = $true; break }
    } else {
        $stableSince = $null
        $attempt++
        if ($attempt -le 10) { Log ("Attempt {0}: foreground is '{1}'" -f $attempt, [LauncherFocus]::ForegroundTitle()) }
        if ($attempt -eq 4 -and -not $clicked) {
            Log "Focus lost again -> clicking into the launcher window once more"
            [LauncherFocus]::ClickCenter($hwnd)
            $clicked = $true
        }
        [void][LauncherFocus]::Bring($hwnd)
    }
    Start-Sleep -Milliseconds 250
}

if ($ok) { Log "Launcher has the focus (after $attempt attempts)" } else { Log "WARNING: focus could not be set reliably" }

# --- 6. Watch (only log, never act) --------------------------------------------------
# If the launcher ends by itself within its first 60 seconds, note when and with which exit
# code (0 = it quit normally, see launcher.log for the reason; large numbers like
# 0xC0000005 = crash). Nothing is restarted or closed here.
# Also note when Windows reports the launcher as "not responding" (frozen picture in the
# headset) and when it responds again - only logged.
$watchEnd = $launcherStart.AddSeconds(60)
$hungSince = $null
while ((Get-Date) -lt $watchEnd) {
    $app.Refresh()
    if (-not $app.HasExited) {
        $resp = $true
        try { $resp = $app.Responding } catch { }
        if (-not $resp -and $null -eq $hungSince) {
            $hungSince = Get-Date
            Log ("Launcher NOT RESPONDING (Windows) since {0:N1} s after its start" -f ($hungSince - $launcherStart).TotalSeconds)
        } elseif ($resp -and $null -ne $hungSince) {
            Log ("Launcher responds again after {0:N1} s" -f ((Get-Date) - $hungSince).TotalSeconds)
            $hungSince = $null
        }
    }
    if ($app.HasExited) {
        $code = $app.ExitCode
        $hex = if ($null -ne $code) { "0x{0:X8}" -f ([int64]$code -band 0xFFFFFFFF) } else { "unknown" }
        Log ("Launcher ENDED after {0:N1} s, exit code {1} ({2})" -f ((Get-Date) - $launcherStart).TotalSeconds, $code, $hex)
        break
    }
    Start-Sleep -Milliseconds 500
}
if (-not $app.HasExited) {
    if ($null -ne $hungSince) { Log ("Launcher still NOT RESPONDING after 60 s (since {0:N1} s)" -f ((Get-Date) - $hungSince).TotalSeconds) }
    else { Log "Launcher still running after 60 s - OK" }
}

# claude-code-buddy — Claude usage ở khay hệ thống (system tray) trên Windows.
# Đọc số liệu chính thức mà Claude Code gửi cho status line (rate_limits),
# do statusline.ps1 ghi ra %USERPROFILE%\.claude-buddy\usage-latest.json. Không cần cookie hay đăng nhập.
# Biểu tượng hiện % đã dùng của phiên 5 giờ; màu theo mức cao nhất (xanh < 50, cam < 80, đỏ).
$ErrorActionPreference = 'SilentlyContinue'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type @"
using System;
using System.Runtime.InteropServices;
public static class BuddyIcon {
    [DllImport("user32.dll")] public static extern bool DestroyIcon(IntPtr handle);
}
"@

# Chỉ cho phép một bản chạy cùng lúc
$created = $false
$script:mutex = New-Object System.Threading.Mutex($true, 'Local\ClaudeCodeBuddyUsageTray', [ref]$created)
if (-not $created) { exit 0 }

$root = Split-Path $PSScriptRoot -Parent
$dataPath = Join-Path $root 'usage-latest.json'

$tray = New-Object System.Windows.Forms.NotifyIcon
$tray.Visible = $true
$script:hIcon = [IntPtr]::Zero
$script:details = 'Chưa có dữ liệu'

function Get-Window($rl, [string]$key) {
    $w = $rl.$key
    if ($null -eq $w -or $null -eq $w.used_percentage) { return $null }
    $reset = $null
    if ($w.resets_at) { $reset = [DateTimeOffset]::FromUnixTimeSeconds([int64]$w.resets_at).LocalDateTime }
    if ($reset -and $reset -lt (Get-Date)) { return @{ pct = 0.0; reset = $null } }
    return @{ pct = [double]$w.used_percentage; reset = $reset }
}

function Format-Left([datetime]$t) {
    $s = [int][Math]::Max(0, ($t - (Get-Date)).TotalSeconds)
    $d = [int][Math]::Floor($s / 86400); $h = [int][Math]::Floor(($s % 86400) / 3600); $m = [int][Math]::Floor(($s % 3600) / 60)
    if ($d -gt 0) { return "còn $d ngày ${h}g" }
    if ($h -gt 0) { return ("còn {0}g{1:00}p" -f $h, $m) }
    return "còn ${m}p"
}

function Set-TrayIcon([string]$text, [System.Drawing.Color]$color) {
    $bmp = New-Object System.Drawing.Bitmap 32, 32
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'
    $g.TextRenderingHint = 'AntiAliasGridFit'
    $g.Clear([System.Drawing.Color]::Transparent)
    $brush = New-Object System.Drawing.SolidBrush $color
    $g.FillEllipse($brush, 0, 0, 31, 31)
    $px = if ($text.Length -ge 3) { 13 } else { 17 }
    $font = New-Object System.Drawing.Font('Segoe UI', $px, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
    $sf = New-Object System.Drawing.StringFormat
    $sf.Alignment = 'Center'; $sf.LineAlignment = 'Center'
    $g.DrawString($text, $font, [System.Drawing.Brushes]::White, (New-Object System.Drawing.RectangleF(0, 1, 32, 32)), $sf)
    $g.Dispose()
    $h = $bmp.GetHicon()
    $tray.Icon = [System.Drawing.Icon]::FromHandle($h)
    if ($script:hIcon -ne [IntPtr]::Zero) { [void][BuddyIcon]::DestroyIcon($script:hIcon) }
    $script:hIcon = $h
    $bmp.Dispose()
}

$menu = New-Object System.Windows.Forms.ContextMenuStrip
function Update-Usage {
    $five = $null; $week = $null; $updated = $null
    if (Test-Path $dataPath) {
        $updated = (Get-Item $dataPath).LastWriteTime
        try {
            $d = Get-Content $dataPath -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($d.rate_limits) {
                $five = Get-Window $d.rate_limits 'five_hour'
                $week = Get-Window $d.rate_limits 'seven_day'
            }
        } catch {}
    }

    $lines = @()
    if ($five) {
        $s = 'Phiên 5 giờ: {0}%' -f [Math]::Round($five.pct)
        if ($five.reset) { $s += ' · reset {0} ({1})' -f $five.reset.ToString('HH:mm'), (Format-Left $five.reset) }
        $lines += $s
    }
    if ($week) {
        $s = 'Tuần (7 ngày): {0}%' -f [Math]::Round($week.pct)
        if ($week.reset) { $s += ' · reset {0} ({1})' -f $week.reset.ToString('ddd HH:mm', [Globalization.CultureInfo]'vi-VN'), (Format-Left $week.reset) }
        $lines += $s
    }

    if (-not $five -and -not $week) {
        Set-TrayIcon '–' ([System.Drawing.Color]::Gray)
        $tray.Text = 'Claude usage: chưa có dữ liệu'
        $lines += 'Chưa có dữ liệu: mở Claude Code và gửi 1 lệnh'
    } else {
        $worst = [Math]::Max($(if ($five) { $five.pct } else { 0 }), $(if ($week) { $week.pct } else { 0 }))
        $color = if ($worst -ge 80) { [System.Drawing.Color]::FromArgb(220, 53, 69) } elseif ($worst -ge 50) { [System.Drawing.Color]::FromArgb(230, 126, 34) } else { [System.Drawing.Color]::FromArgb(40, 167, 69) }
        $main = if ($five) { $five.pct } else { $week.pct }
        Set-TrayIcon ([string][int][Math]::Round($main)) $color
        $tip = 'Claude'
        if ($five) { $tip += (' 5h {0}%' -f [Math]::Round($five.pct)) }
        if ($week) { $tip += (' | 7d {0}%' -f [Math]::Round($week.pct)) }
        $tray.Text = $tip.Substring(0, [Math]::Min(63, $tip.Length))
    }
    if ($updated) {
        $mins = [int][Math]::Floor(((Get-Date) - $updated).TotalMinutes)
        $lines += ('Cập nhật {0} ({1} phút trước, từ Claude Code)' -f $updated.ToString('HH:mm'), $mins)
    }
    $script:details = $lines -join "`n"

    $menu.Items.Clear()
    foreach ($l in $lines) { $it = $menu.Items.Add($l); $it.Enabled = $false }
    [void]$menu.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator))
    $web = $menu.Items.Add('Mở trang Usage trên claude.ai')
    $web.Add_Click({ Start-Process 'https://claude.ai/settings/usage' })
    $rf = $menu.Items.Add('Làm mới')
    $rf.Add_Click({ Update-Usage })
    $q = $menu.Items.Add('Thoát')
    $q.Add_Click({
        $tray.Visible = $false
        if ($script:hIcon -ne [IntPtr]::Zero) { [void][BuddyIcon]::DestroyIcon($script:hIcon) }
        [System.Windows.Forms.Application]::Exit()
    })
}

$tray.ContextMenuStrip = $menu
$tray.Add_MouseClick({
    param($s, $e)
    if ($e.Button -eq [System.Windows.Forms.MouseButtons]::Left) {
        Update-Usage
        $tray.ShowBalloonTip(6000, 'Claude usage', $script:details, [System.Windows.Forms.ToolTipIcon]::Info)
    }
})

$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = 15000
$timer.Add_Tick({ Update-Usage })
$timer.Start()

Update-Usage
[System.Windows.Forms.Application]::Run((New-Object System.Windows.Forms.ApplicationContext))
$tray.Visible = $false

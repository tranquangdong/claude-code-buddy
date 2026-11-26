# claude-code-buddy — trình phát animation nền trong suốt cho Windows.
# Phát chuỗi ảnh PNG (frames\0001.png…) + audio.wav ở góc màn hình,
# luôn nằm trên cùng, click xuyên qua, không hiện trên thanh taskbar.
#
# Dùng: player.ps1 -AnimDir <thư mục> [-Size 360] [-Position bottom-right] [-Delay 0] [-Mute] [-Loop]
param(
    [Parameter(Mandatory = $true)][string]$AnimDir,
    [int]$Size = 360,
    [string]$Position = 'bottom-right',
    [int]$Delay = 0,
    [switch]$Mute,
    [switch]$Loop
)

if ($Delay -gt 0) { Start-Sleep -Seconds $Delay }

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
Add-Type @"
using System;
using System.Runtime.InteropServices;
public static class BuddyWin32 {
    [DllImport("user32.dll")] public static extern int GetWindowLong(IntPtr hWnd, int nIndex);
    [DllImport("user32.dll")] public static extern int SetWindowLong(IntPtr hWnd, int nIndex, int dwNewLong);
}
"@

$fps = 20.0
$metaPath = Join-Path $AnimDir 'anim.json'
if (Test-Path $metaPath) {
    $meta = Get-Content $metaPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($meta.fps) { $fps = [double]$meta.fps }
}
$frames = @(Get-ChildItem (Join-Path $AnimDir 'frames') -Filter '*.png' | Sort-Object Name | ForEach-Object { $_.FullName })
if ($frames.Count -eq 0) { exit 1 }

function Load-Frame([string]$path) {
    $b = New-Object System.Windows.Media.Imaging.BitmapImage
    $b.BeginInit()
    $b.CacheOption = [System.Windows.Media.Imaging.BitmapCacheOption]::OnLoad
    $b.UriSource = New-Object System.Uri($path)
    $b.EndInit()
    $b.Freeze()
    return $b
}

$first = Load-Frame $frames[0]
$height = [int]($Size * $first.PixelHeight / [Math]::Max(1, $first.PixelWidth))

$win = New-Object System.Windows.Window
$win.WindowStyle = 'None'
$win.AllowsTransparency = $true
$win.Background = [System.Windows.Media.Brushes]::Transparent
$win.Topmost = $true
$win.ShowInTaskbar = $false
$win.ShowActivated = $false
$win.ResizeMode = 'NoResize'
$win.WindowStartupLocation = 'Manual'
$win.Width = $Size
$win.Height = $height

$wa = [System.Windows.SystemParameters]::WorkArea
$m = 16
switch ($Position) {
    'bottom-left' { $win.Left = $wa.Left + $m;               $win.Top = $wa.Bottom - $height - $m }
    'top-right'   { $win.Left = $wa.Right - $Size - $m;      $win.Top = $wa.Top + $m }
    'top-left'    { $win.Left = $wa.Left + $m;               $win.Top = $wa.Top + $m }
    default       { $win.Left = $wa.Right - $Size - $m;      $win.Top = $wa.Bottom - $height - $m }
}

$img = New-Object System.Windows.Controls.Image
$img.Stretch = 'Uniform'
$img.Source = $first
[System.Windows.Media.RenderOptions]::SetBitmapScalingMode($img, [System.Windows.Media.BitmapScalingMode]::HighQuality)
$win.Content = $img

# Click xuyên qua + không giành focus + không hiện trong Alt-Tab
$win.Add_SourceInitialized({
    $hwnd = (New-Object System.Windows.Interop.WindowInteropHelper($win)).Handle
    $ex = [BuddyWin32]::GetWindowLong($hwnd, -20)
    $ex = $ex -bor 0x20 -bor 0x80000 -bor 0x80 -bor 0x08000000
    [void][BuddyWin32]::SetWindowLong($hwnd, -20, $ex)
})

$script:sound = $null
if (-not $Mute) {
    $wav = Join-Path $AnimDir 'audio.wav'
    if (Test-Path $wav) {
        $script:sound = New-Object System.Media.SoundPlayer($wav)
        $script:sound.Load()
    }
}

$script:clock = New-Object System.Diagnostics.Stopwatch
$script:last = 0
$timer = New-Object System.Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromMilliseconds(15)
$timer.Add_Tick({
    $idx = [int][Math]::Floor($script:clock.Elapsed.TotalSeconds * $fps)
    if ($idx -ge $frames.Count) {
        if ($Loop) {
            $script:clock.Restart()
            $idx = 0
            if ($script:sound) { $script:sound.Play() }
        } else {
            $timer.Stop()
            $win.Close()
            return
        }
    }
    if ($idx -ne $script:last) {
        $script:last = $idx
        $img.Source = Load-Frame $frames[$idx]
    }
})

$win.Add_ContentRendered({
    $script:clock.Restart()
    if ($script:sound) { $script:sound.Play() }
    $timer.Start()
})
$win.Add_Closed({ if ($script:sound) { $script:sound.Stop() } })

$app = New-Object System.Windows.Application
$app.ShutdownMode = 'OnMainWindowClose'
[void]$app.Run($win)

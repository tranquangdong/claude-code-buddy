# claude-code-buddy — biến video/GIF của bạn thành animation dùng được (Windows).
# Cần ffmpeg:  winget install Gyan.FFmpeg
#
#   powershell -ExecutionPolicy Bypass -File tools\make-animation.ps1 <video-hoặc-gif> <tên> [tuỳ chọn]
#     -Fps 20               số khung/giây (mặc định 20)
#     -Width 360            chiều ngang khung (mặc định 360)
#     -Chroma 00FF00        xoá nền màu (phông xanh): mã màu hex
#     -Similarity 0.25      độ "rộng" khi xoá nền màu (0.01–1)
#     -Rembg                tách nền tự động bằng AI (cần: pip install "rembg[cpu,cli]")
#     -Use working|done     đặt luôn làm animation "đang làm" hoặc "xong việc"
#     -Out <thư mục>        nơi lưu (mặc định %USERPROFILE%\.claude-buddy\animations)
param(
    [Parameter(Mandatory = $true, Position = 0)][string]$InputFile,
    [Parameter(Mandatory = $true, Position = 1)][string]$Name,
    [int]$Fps = 20,
    [int]$Width = 360,
    [string]$Chroma = '',
    [double]$Similarity = 0.25,
    [switch]$Rembg,
    [ValidateSet('', 'working', 'done')][string]$Use = '',
    [string]$Out = (Join-Path $env:USERPROFILE '.claude-buddy\animations')
)
$ErrorActionPreference = 'Stop'
if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) { throw 'Cần ffmpeg: winget install Gyan.FFmpeg (mở lại PowerShell sau khi cài)' }
if (-not (Test-Path $InputFile)) { throw "Không thấy file: $InputFile" }

$dir = Join-Path $Out $Name
if (Test-Path $dir) { Remove-Item $dir -Recurse -Force }
New-Item -ItemType Directory -Force -Path (Join-Path $dir 'frames') | Out-Null

$dec = @()
if ($InputFile -match '\.webm$') { $dec = @('-c:v', 'libvpx-vp9') }
$vf = "fps=$Fps,scale=${Width}:-2:flags=lanczos"
if ($Chroma) { $vf += (",colorkey=0x{0}:{1}:0.08" -f $Chroma.TrimStart('#'), $Similarity.ToString([Globalization.CultureInfo]::InvariantCulture)) }
& ffmpeg -loglevel error -y @dec -i $InputFile -vf "$vf,format=rgba" (Join-Path $dir 'frames\%04d.png')
if ($LASTEXITCODE -ne 0) { throw 'ffmpeg lỗi khi tách khung hình' }
if ($Rembg) {
    if (-not (Get-Command rembg -ErrorAction SilentlyContinue)) { throw 'Cần rembg: pip install "rembg[cpu,cli]"' }
    Write-Host 'Đang tách nền bằng AI (lần đầu sẽ tải model, hơi lâu)…'
    $tmpd = Join-Path $env:TEMP ("buddy-rembg-" + [guid]::NewGuid())
    New-Item -ItemType Directory -Path $tmpd | Out-Null
    & rembg p (Join-Path $dir 'frames') $tmpd
    if ($LASTEXITCODE -ne 0) { throw 'rembg lỗi khi tách nền' }
    Move-Item -Path (Join-Path $tmpd '*.png') -Destination (Join-Path $dir 'frames') -Force
    Remove-Item $tmpd -Recurse -Force
}
& ffmpeg -loglevel error -y -i $InputFile -vn -ac 1 -ar 22050 -c:a pcm_s16le (Join-Path $dir 'audio.wav') 2>$null
if ($LASTEXITCODE -ne 0) { Remove-Item (Join-Path $dir 'audio.wav') -ErrorAction SilentlyContinue }

$n = @(Get-ChildItem (Join-Path $dir 'frames') -Filter '*.png').Count
$meta = [ordered]@{ name = $Name; fps = $Fps; frames = $n } | ConvertTo-Json
[System.IO.File]::WriteAllText((Join-Path $dir 'anim.json'), $meta, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "Đã tạo $dir ($n khung)" -ForegroundColor Green

if ($Use) {
    $cfgPath = Join-Path $env:USERPROFILE '.claude-buddy\config.json'
    $cfg = Get-Content $cfgPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $key = if ($Use -eq 'done') { 'done_animation' } else { 'working_animation' }
    $cfg.$key = $Name
    [System.IO.File]::WriteAllText($cfgPath, ($cfg | ConvertTo-Json), (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "   Đã đặt $key = $Name trong $cfgPath"
}

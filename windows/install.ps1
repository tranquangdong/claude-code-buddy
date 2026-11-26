# claude-code-buddy — cài đặt cho Windows.
# Chạy từ thư mục repo:
#   powershell -ExecutionPolicy Bypass -File .\windows\install.ps1
#   tuỳ chọn: -NoUsageTray  -NoStatusLine
param([switch]$NoUsageTray, [switch]$NoStatusLine)
$ErrorActionPreference = 'Stop'

function Say([string]$t) { Write-Host "> $t" -ForegroundColor Yellow }

$src  = Split-Path $PSScriptRoot -Parent
$dest = Join-Path $env:USERPROFILE '.claude-buddy'
$claudeDir = Join-Path $env:USERPROFILE '.claude'
$settingsPath = Join-Path $claudeDir 'settings.json'
$destFwd = $dest -replace '\\', '/'

Say 'Dọn bản cũ đang chạy'
Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" -ErrorAction SilentlyContinue |
    Where-Object { $_.CommandLine -match 'claude-buddy[\\/]windows[\\/](usage-tray|player)\.ps1' } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }

Say "Chép file vào $dest"
New-Item -ItemType Directory -Force -Path $dest, (Join-Path $dest 'windows'), (Join-Path $dest 'animations'), (Join-Path $dest 'tools'), $claudeDir | Out-Null
if ((Resolve-Path $src).Path -ne (Resolve-Path $dest).Path) {
    Copy-Item -Path (Join-Path $src 'animations\*') -Destination (Join-Path $dest 'animations') -Recurse -Force
    Copy-Item -Path (Join-Path $src 'windows\*.ps1') -Destination (Join-Path $dest 'windows') -Force
    Copy-Item -Path (Join-Path $src 'tools\*.ps1') -Destination (Join-Path $dest 'tools') -Force -ErrorAction SilentlyContinue
}
$cfgPath = Join-Path $dest 'config.json'
if (-not (Test-Path $cfgPath)) { Copy-Item (Join-Path $src 'config.example.json') $cfgPath }
Get-ChildItem $dest -Recurse -Filter '*.ps1' | Unblock-File -ErrorAction SilentlyContinue

# --- Cấu hình Claude Code (PowerShell 5.1 không có -AsHashtable nên tự chuyển đổi)
function ConvertTo-Dict($o) {
    if ($null -eq $o) { return $null }
    if ($o -is [System.Management.Automation.PSCustomObject]) {
        $h = [ordered]@{}
        foreach ($p in $o.PSObject.Properties) { $h[$p.Name] = ConvertTo-Dict $p.Value }
        return $h
    }
    if ($o -is [System.Collections.IEnumerable] -and $o -isnot [string]) {
        $arr = @()
        foreach ($i in $o) { $arr += , (ConvertTo-Dict $i) }
        return , $arr
    }
    return $o
}

Say 'Cấu hình Claude Code (settings.json)'
$s = [ordered]@{}
if (Test-Path $settingsPath) {
    Copy-Item $settingsPath "$settingsPath.claude-buddy.bak" -Force
    $s = ConvertTo-Dict (Get-Content $settingsPath -Raw -Encoding UTF8 | ConvertFrom-Json)
    if ($null -eq $s) { $s = [ordered]@{} }
}
if (-not $s.Contains('hooks') -or $null -eq $s['hooks']) { $s['hooks'] = [ordered]@{} }
$ps = 'powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File'
foreach ($pair in @(@('UserPromptSubmit', 'start'), @('Stop', 'stop'))) {
    $ev = $pair[0]; $arg = $pair[1]
    $list = @()
    if ($s['hooks'].Contains($ev)) {
        foreach ($e in @($s['hooks'][$ev])) {
            $j = ConvertTo-Json $e -Depth 20 -Compress
            if ($j -notmatch 'claude-buddy|nguoique') { $list += , $e }
        }
    }
    $cmd = "$ps `"$destFwd/windows/hook.ps1`" $arg"
    $list += , ([ordered]@{ hooks = @([ordered]@{ type = 'command'; command = $cmd }) })
    $s['hooks'][$ev] = $list
}
if (-not $NoStatusLine) {
    if ($s.Contains('statusLine') -and $null -ne $s['statusLine']) {
        $old = ConvertTo-Json $s['statusLine'] -Depth 20
        if ($old -notmatch 'claude-buddy') {
            [System.IO.File]::WriteAllText((Join-Path $dest 'previous-statusline.json'), $old, (New-Object System.Text.UTF8Encoding($false)))
            Write-Host '   (status line cũ được lưu ở .claude-buddy\previous-statusline.json)'
        }
    }
    $s['statusLine'] = [ordered]@{ type = 'command'; command = "$ps `"$destFwd/windows/statusline.ps1`""; padding = 0 }
}
$json = $s | ConvertTo-Json -Depth 50
[System.IO.File]::WriteAllText($settingsPath, $json, (New-Object System.Text.UTF8Encoding($false)))
Write-Host '   OK (bản sao lưu: settings.json.claude-buddy.bak)'

# --- Biểu tượng usage ở khay hệ thống, tự chạy khi đăng nhập
if (-not $NoUsageTray) {
    Say 'Cài biểu tượng usage ở khay hệ thống (tự chạy khi đăng nhập)'
    $trayArgs = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$dest\windows\usage-tray.ps1`""
    $startup = [Environment]::GetFolderPath('Startup')
    $wsh = New-Object -ComObject WScript.Shell
    $lnk = $wsh.CreateShortcut((Join-Path $startup 'Claude Code Buddy Usage.lnk'))
    $lnk.TargetPath = (Get-Command powershell.exe).Source
    $lnk.Arguments = $trayArgs
    $lnk.WindowStyle = 7
    $lnk.Description = 'Claude usage tray (claude-code-buddy)'
    $lnk.Save()
    Start-Process powershell.exe -ArgumentList $trayArgs -WindowStyle Hidden
}

Say "Chạy thử animation 'xong việc'"
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$dest\windows\hook.ps1" test-done

Write-Host ''
Write-Host 'Cài xong!' -ForegroundColor Green
Write-Host "  Cấu hình:   $cfgPath"
Write-Host "  Animation:  $dest\animations\"
Write-Host "  Thử lại:    powershell -ExecutionPolicy Bypass -File `"$dest\windows\hook.ps1`" test-working"
Write-Host '  Gỡ cài đặt: powershell -ExecutionPolicy Bypass -File .\windows\uninstall.ps1'
Write-Host 'Mở lại Claude Code để hook có hiệu lực.'

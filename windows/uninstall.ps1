# claude-code-buddy — gỡ cài đặt trên Windows.
#   powershell -ExecutionPolicy Bypass -File .\windows\uninstall.ps1
$ErrorActionPreference = 'SilentlyContinue'
$dest = Join-Path $env:USERPROFILE '.claude-buddy'
$settingsPath = Join-Path $env:USERPROFILE '.claude\settings.json'

Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" |
    Where-Object { $_.CommandLine -match 'claude-buddy[\\/]windows[\\/]' } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force }
Remove-Item (Join-Path ([Environment]::GetFolderPath('Startup')) 'Claude Code Buddy Usage.lnk') -Force

if (Test-Path $settingsPath) {
    $s = Get-Content $settingsPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($s.hooks) {
        foreach ($p in @($s.hooks.PSObject.Properties)) {
            $kept = @($p.Value | Where-Object { (ConvertTo-Json $_ -Depth 20 -Compress) -notmatch 'claude-buddy' })
            if ($kept.Count -eq 0) { $s.hooks.PSObject.Properties.Remove($p.Name) }
            else { $s.hooks.($p.Name) = $kept }
        }
        if (@($s.hooks.PSObject.Properties).Count -eq 0) { $s.PSObject.Properties.Remove('hooks') }
    }
    if ($s.statusLine -and ((ConvertTo-Json $s.statusLine -Compress) -match 'claude-buddy')) {
        $prev = Join-Path $dest 'previous-statusline.json'
        if (Test-Path $prev) { $s.statusLine = (Get-Content $prev -Raw -Encoding UTF8 | ConvertFrom-Json) }
        else { $s.PSObject.Properties.Remove('statusLine') }
    }
    [System.IO.File]::WriteAllText($settingsPath, ($s | ConvertTo-Json -Depth 50), (New-Object System.Text.UTF8Encoding($false)))
    Write-Host 'Đã gỡ hook và status line khỏi settings.json'
}

$yn = Read-Host "Xoá luôn thư mục $dest (gồm config và animation tự tạo)? [y/N]"
if ($yn -match '^[yY]$') { Remove-Item $dest -Recurse -Force; Write-Host "Đã xoá $dest" }
Write-Host 'Gỡ xong.'

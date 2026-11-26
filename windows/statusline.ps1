# claude-code-buddy — status line cho Claude Code (Windows).
# Lưu số liệu usage chính thức (rate_limits) ra %USERPROFILE%\.claude-buddy\usage-latest.json
# để biểu tượng ở khay hệ thống đọc, đồng thời in một dòng trạng thái ngắn.
$ErrorActionPreference = 'SilentlyContinue'
[Console]::InputEncoding = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$raw = [Console]::In.ReadToEnd()
$root = Split-Path $PSScriptRoot -Parent
if ($raw -match 'rate_limits') {
    $f = Join-Path $root 'usage-latest.json'
    [System.IO.File]::WriteAllText("$f.tmp", $raw, (New-Object System.Text.UTF8Encoding($false)))
    Move-Item -Force "$f.tmp" $f
}
try {
    $d = $raw | ConvertFrom-Json
    $model = if ($d.model.display_name) { $d.model.display_name } else { 'Claude' }
    $parts = @()
    if ($null -ne $d.rate_limits.five_hour.used_percentage) { $parts += ('5h {0}%' -f [Math]::Round($d.rate_limits.five_hour.used_percentage)) }
    if ($null -ne $d.rate_limits.seven_day.used_percentage) { $parts += ('7d {0}%' -f [Math]::Round($d.rate_limits.seven_day.used_percentage)) }
    if ($null -ne $d.context_window.used_percentage) { $parts += ('ctx {0}%' -f [Math]::Round($d.context_window.used_percentage)) }
    Write-Output ("[{0}] {1}" -f $model, ($parts -join ' | '))
} catch {
    Write-Output 'Claude'
}

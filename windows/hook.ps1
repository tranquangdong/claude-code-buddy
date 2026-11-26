# claude-code-buddy — hook cho Claude Code (Windows).
#   hook.ps1 start : khi gửi lệnh  -> sau working_delay_seconds mà Claude chưa xong thì hiện animation "đang làm"
#   hook.ps1 stop  : khi Claude xong -> tắt animation "đang làm"; nếu việc kéo dài >= done_min_seconds
#                    thì hiện animation "xong việc"
# Mọi tuỳ chỉnh nằm trong %USERPROFILE%\.claude-buddy\config.json
param([Parameter(Position = 0)][string]$Action)
$ErrorActionPreference = 'SilentlyContinue'

$root = Split-Path $PSScriptRoot -Parent
$cfg = $null
$cfgPath = Join-Path $root 'config.json'
if (Test-Path $cfgPath) { $cfg = Get-Content $cfgPath -Raw -Encoding UTF8 | ConvertFrom-Json }
function Get-Cfg([string]$name, $default) {
    if ($cfg -and $null -ne $cfg.$name) { return $cfg.$name }
    return $default
}

$tmp = $env:TEMP
$wpid = Join-Path $tmp 'claude-buddy-working.pid'
$dpid = Join-Path $tmp 'claude-buddy-done.pid'
$tsf  = Join-Path $tmp 'claude-buddy.start'

function Stop-FromPidFile([string]$file) {
    if (Test-Path $file) {
        $id = Get-Content $file
        if ($id) { Stop-Process -Id ([int]$id) -Force -ErrorAction SilentlyContinue }
        Remove-Item $file -Force -ErrorAction SilentlyContinue
    }
}

function Start-Animation([string]$anim, [int]$delay, [bool]$loop, [string]$pidFile) {
    $dir = Join-Path (Join-Path $root 'animations') $anim
    if (-not (Test-Path $dir)) { return }
    $a = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-WindowStyle', 'Hidden',
           '-File', "`"$PSScriptRoot\player.ps1`"",
           '-AnimDir', "`"$dir`"",
           '-Size', (Get-Cfg 'size' 360),
           '-Position', (Get-Cfg 'position' 'bottom-right'),
           '-Delay', $delay)
    if (Get-Cfg 'mute' $false) { $a += '-Mute' }
    if ($loop) { $a += '-Loop' }
    $p = Start-Process -FilePath 'powershell.exe' -ArgumentList $a -WindowStyle Hidden -PassThru
    if ($p) { Set-Content -Path $pidFile -Value $p.Id }
}

$now = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
switch ($Action) {
    'start' {
        Stop-FromPidFile $wpid
        Stop-FromPidFile $dpid
        Set-Content -Path $tsf -Value $now
        $w = Get-Cfg 'working_animation' 'robot-working'
        if ($w -ne 'none') {
            Start-Animation $w ([int](Get-Cfg 'working_delay_seconds' 20)) ([bool](Get-Cfg 'loop_working' $false)) $wpid
        }
    }
    'stop' {
        Stop-FromPidFile $wpid
        if (Test-Path $tsf) {
            $elapsed = $now - [int64](Get-Content $tsf)
            Remove-Item $tsf -Force
            $d = Get-Cfg 'done_animation' 'robot-done'
            if ($d -ne 'none' -and $elapsed -ge [int](Get-Cfg 'done_min_seconds' 20)) {
                Start-Animation $d 0 $false $dpid
            }
        }
    }
    'test-working' { Start-Animation (Get-Cfg 'working_animation' 'robot-working') 0 $false $wpid }
    'test-done'    { Start-Animation (Get-Cfg 'done_animation' 'robot-done') 0 $false $dpid }
}
exit 0

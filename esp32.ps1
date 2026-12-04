param(
    [ValidateSet('build', 'upload', 'monitor')]
    [string]$action = 'monitor',
    [string]$port = 'COM6'
)

Set-Location -LiteralPath $PSScriptRoot
New-Item -ItemType Directory -Path build -Force | Out-Null
$projectPath = $PSScriptRoot.Replace('\', '/')
@"
board_manager:
  additional_urls:
    - https://espressif.github.io/arduino-esp32/package_esp32_index.json
directories:
  data: $projectPath/tools/arduino
  downloads: $projectPath/tools/downloads
  user: $projectPath/esp32
"@ | Set-Content -LiteralPath build/arduinoCli.yaml -Encoding ascii
$cliPath = Join-Path $env:LOCALAPPDATA 'Programs\Arduino IDE\resources\app\lib\backend\resources\arduino-cli.exe'
$board = 'esp32:esp32:esp32c6:CDCOnBoot=cdc'
$cliArguments = @('--config-file', 'build/arduinoCli.yaml')
switch ($action) {
    'build' {
        $cliArguments += @('compile', '--fqbn', $board, '--build-path', 'build/esp32', 'esp32/buttonReceiver')
    }
    'upload' {
        $cliArguments += @('upload', '--fqbn', $board, '--port', $port, '--input-dir', 'build/esp32', 'esp32/buttonReceiver')
    }
    'monitor' {
        Write-Host 'Type l then Enter for packet loopback, or ? for status. Center transmits, right monitors the mic, up plays a tone. Ctrl+C stops the monitor.'
        $cliArguments += @('monitor', '--port', $port, '--config', 'baudrate=115200')
    }
}
& $cliPath @cliArguments
if ($LASTEXITCODE -ne 0) { throw "ESP32 $action failed" }

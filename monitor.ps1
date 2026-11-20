Set-Location -LiteralPath $PSScriptRoot
$Host.UI.RawUI.WindowTitle = "Nexys and ESP32 - COM6"
Write-Host "Type l then Enter for packet loopback, or ? for status. Center transmits, right monitors the mic, up plays a tone. Ctrl+C stops the monitor."
& "C:\Users\Jacob\AppData\Local\Programs\Arduino IDE\resources\app\lib\backend\resources\arduino-cli.exe" --config-file arduinoCli.yaml monitor --port COM6 --config baudrate=115200 | Tee-Object -FilePath "build/serial.log"

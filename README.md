# FPGA walkie-talkie

The copied CPU uses word-addressed memory-mapped I/O to move unsigned 8-bit, 8 kHz mono audio. Both units use identical FPGA and ESP32 firmware. ESP-NOW broadcasts 80-sample packets on Wi-Fi channel 1; playback starts after buffering 128 samples.

Power both boards through USB. Connect Nexys JA1 to ESP32 GPIO20, JA2 to GPIO21, and JA5 to GND. Leave the power pins unconnected. Plug headphones into the Nexys audio jack.

- Center: hold to transmit microphone audio
- Right: hold for local microphone playback
- Up: hold for the quiet test tone
- Released: listen for received audio
- CPU reset: the Nexys CPU reset button

The lower five LEDs show buttons; the upper eight show the last audio sample. With one ESP32, run monitor.ps1 and type l then Enter to enable packet loopback, then hold center and speak. Type ? for counters. Type l again to return to wireless mode. Loopback resets to off when the ESP32 restarts. Right tests the local microphone without the ESP32; up tests playback.

Run commands in this folder:
```powershell
& 'C:\Xilinx\Vivado\2022.2\bin\vivado.bat' -mode batch -source build.tcl -log build\vivado.log -nojournal -notrace
& 'C:\Xilinx\Vivado\2022.2\bin\vivado.bat' -mode batch -source program.tcl -log build\program.log -nojournal -notrace
$cli = 'C:\Users\Jacob\AppData\Local\Programs\Arduino IDE\resources\app\lib\backend\resources\arduino-cli.exe'
& $cli --config-file arduinoCli.yaml compile --fqbn esp32:esp32:esp32c6:CDCOnBoot=cdc --build-path build\esp32 esp32\buttonReceiver
& $cli --config-file arduinoCli.yaml upload --fqbn esp32:esp32:esp32c6:CDCOnBoot=cdc --port COM6 --input-dir build\esp32 esp32\buttonReceiver
```

The build regenerates buttons.mem from buttons.s. Replace COM6 with the ESP32's current port if it changes; close the monitor before uploading. FPGA loading is volatile and must be repeated after power cycling.

| Word address | Function |
| --- | --- |
| 4097 | Read buttons, center at bit 0 |
| 4098 | Read/write LEDs |
| 4100 | UART status: bit 0 receive ready, bit 1 transmit ready |
| 4101 / 4102 | Read received byte / store to pop it |
| 4103 | Store a byte to transmit when ready |
| 4104 | Mic status: bit 0 sample ready, bit 1 full, count at bits 16:8 |
| 4105 / 4106 | Read mic sample / store to pop it |
| 4107 | Playback status: bit 0 space, bit 1 empty, bit 2 primed, count at bits 16:8 |
| 4108 | Store a playback sample when space is available |
| 4109 | Audio control: bit 0 capture, bit 1 playback, bit 2 tone |
| 4110 | Store to clear both audio buffers |

For two units, load both identically, leave loopback off, and hold center on one unit at a time. A tx counter records packet submissions, not confirmed wireless delivery. Wireless voice requires a second unit and a physical listening check.

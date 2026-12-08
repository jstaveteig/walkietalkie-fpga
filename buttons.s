addi $r20, $r0, 4096    # io base
addi $r4, $r0, 2
addi $r5, $r0, 1
addi $r11, $r0, 32768   # mic avg starts at 128 scaled by 256
addi $r18, $r0, 6
addi $r19, $r0, 3
addi $r21, $r0, 128
addi $r23, $r0, 255
addi $r24, $r0, 254

readPtt:
lw $r1, 1($r20)        # ptt status
and $r10, $r1, $r5     # just the tx bit
bne $r10, $r0, showMeter
addi $r15, $r0, 0
addi $r16, $r0, 0
addi $r17, $r0, 0
sll $r7, $r6, 8       # last rx byte on upper leds
j updateStatus
showMeter:
sll $r7, $r15, 8
updateStatus:
or $r7, $r7, $r10
sw $r7, 2($r20)        # led output
or $r8, $r4, $r10     # speaker on and mic if pressed
sw $r8, 13($r20)      # mic and speaker enable bits
lw $r2, 4($r20)       # uart ready bits
and $r7, $r2, $r5
bne $r7, $r0, readSerial
j checkMic
readSerial:
lw $r8, 11($r20)      # room in playback fifo?
and $r8, $r8, $r5
bne $r8, $r0, copySerial
j checkMic
copySerial:
lw $r6, 5($r20)       # rx byte
sw $r0, 6($r20)       # clear rx ready
sw $r6, 12($r20)      # push byte to playback fifo
checkMic:
lw $r8, 8($r20)       # mic fifo status
and $r8, $r8, $r5
bne $r8, $r0, routeMic
j readPtt
routeMic:
bne $r10, $r0, checkTransmit
sw $r0, 10($r20)      # pop stale mic sample
j readPtt
checkTransmit:
and $r2, $r2, $r4     # uart tx ready bit
bne $r2, $r0, processMic
j readPtt

processMic:
lw $r12, 9($r20)      # oldest mic sample
sw $r0, 10($r20)      # pop mic fifo
blt $r12, $r5, centerSample  # clipped sample skip avg update
blt $r24, $r12, centerSample
sll $r13, $r12, 8     # scale sample to match avg
sub $r13, $r13, $r11
bne $r17, $r0, trackDuringSpeech
addi $r13, $r13, 128
sra $r13, $r13, 8
j updateOffset
trackDuringSpeech:
addi $r13, $r13, 512
sra $r13, $r13, 10    # slower avg during speech
updateOffset:
add $r11, $r11, $r13
centerSample:
addi $r13, $r11, 128
sra $r13, $r13, 8
sub $r12, $r12, $r13  # subtract rounded mic avg
blt $r12, $r0, negativeSample
add $r14, $r12, $r0
j selectMeter
negativeSample:
sub $r14, $r0, $r12   # abs value for meter

selectMeter:
addi $r7, $r0, 0
addi $r8, $r0, 3
addi $r9, $r0, 3
meterBar:
blt $r14, $r8, updatePeak
sll $r7, $r7, 1
or $r7, $r7, $r5      # light one more led
bne $r7, $r23, nextBar
j updatePeak
nextBar:
add $r8, $r8, $r9
addi $r9, $r9, 2
j meterBar
updatePeak:
blt $r7, $r15, decayPeak
add $r15, $r7, $r0
addi $r16, $r0, 1200  # hold peak for 150 ms
j applyGate
decayPeak:
addi $r16, $r16, -1
bne $r16, $r0, applyGate
sra $r15, $r15, 1     # drop peak one led
addi $r16, $r0, 600

applyGate:
bne $r17, $r0, gateOpen
blt $r14, $r18, sendSilence  # gate opens at 6
j resetGateHold
gateOpen:
blt $r14, $r19, countGateHold  # lower threshold while gate is open
resetGateHold:
addi $r17, $r0, 640   # hold gate for 80 ms
j encodeSample
countGateHold:
addi $r17, $r17, -1
bne $r17, $r0, encodeSample
sendSilence:
add $r12, $r21, $r0
j sendAudio
encodeSample:
add $r12, $r12, $r21  # back to unsigned audio
blt $r12, $r0, clampLow
blt $r23, $r12, clampHigh
j sendAudio
clampLow:
addi $r12, $r0, 0
j sendAudio
clampHigh:
addi $r12, $r0, 255
sendAudio:
sw $r12, 7($r20)      # write sample to uart tx
j readPtt

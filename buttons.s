addi $r20, $r0, 4096
addi $r4, $r0, 2
addi $r5, $r0, 1
addi $r9, $r0, 8
readButtons:
lw $r1, 1($r20)
sll $r7, $r6, 8
or $r7, $r7, $r1
sw $r7, 2($r20)
and $r13, $r1, $r9
and $r10, $r1, $r5
and $r8, $r1, $r4
bne $r8, $r0, enableTone
or $r8, $r13, $r10
bne $r8, $r0, enableCapture
addi $r8, $r0, 2
j setAudio
enableCapture:
addi $r8, $r0, 3
j setAudio
enableTone:
addi $r8, $r0, 6
setAudio:
sw $r8, 13($r20)
lw $r2, 4($r20)
and $r7, $r2, $r5
bne $r7, $r0, readSerial
j checkMic
readSerial:
lw $r8, 11($r20)
and $r8, $r8, $r5
bne $r8, $r0, copySerial
j checkMic
copySerial:
lw $r6, 5($r20)
sw $r0, 6($r20)
sw $r6, 12($r20)
checkMic:
lw $r8, 8($r20)
and $r8, $r8, $r5
bne $r8, $r0, routeMic
j readButtons
routeMic:
bne $r13, $r0, checkPlayback
bne $r10, $r0, checkTransmit
sw $r0, 10($r20)
j readButtons
checkTransmit:
and $r2, $r2, $r4
bne $r2, $r0, sendAudio
j readButtons
sendAudio:
lw $r6, 9($r20)
sw $r0, 10($r20)
sw $r6, 7($r20)
j readButtons
checkPlayback:
lw $r8, 11($r20)
and $r8, $r8, $r5
bne $r8, $r0, copyAudio
j readButtons
copyAudio:
lw $r6, 9($r20)
sw $r0, 10($r20)
sw $r6, 12($r20)
j readButtons

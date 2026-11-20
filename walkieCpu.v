module walkieCpu(
    input clock,
    input reset,
    input [4:0] buttons,
    input serialRx,
    input micData,
    output [15:0] leds,
    output serialTx,
    output micClock,
    output micSelect,
    output audioEnable,
    output audioOut
);
    wire registerWriteEnable, memoryWriteEnable;
    wire [4:0] writeRegister, readRegisterA, readRegisterB;
    wire [31:0] instructionAddress, instructionData;
    wire [31:0] registerWriteData, registerDataA, registerDataB;
    wire [31:0] memoryAddress, memoryWriteData, memoryReadData;

    processor cpuCore(
        .clock(clock),
        .reset(reset),
        .address_imem(instructionAddress),
        .q_imem(instructionData),
        .address_dmem(memoryAddress),
        .data(memoryWriteData),
        .wren(memoryWriteEnable),
        .q_dmem(memoryReadData),
        .ctrl_writeEnable(registerWriteEnable),
        .ctrl_writeReg(writeRegister),
        .ctrl_readRegA(readRegisterA),
        .ctrl_readRegB(readRegisterB),
        .data_writeReg(registerWriteData),
        .data_readRegA(registerDataA),
        .data_readRegB(registerDataB)
    );

    regfile registerFile(
        .clock(clock),
        .ctrl_reset(reset),
        .ctrl_writeEnable(registerWriteEnable),
        .ctrl_writeReg(writeRegister),
        .ctrl_readRegA(readRegisterA),
        .ctrl_readRegB(readRegisterB),
        .data_writeReg(registerWriteData),
        .data_readRegA(registerDataA),
        .data_readRegB(registerDataB)
    );

    ROM #(.MEMFILE("buttons.mem")) instructionMemory(
        .clk(clock),
        .addr(instructionAddress[11:0]),
        .dataOut(instructionData)
    );

    memoryMap memoryBus(
        .clock(clock),
        .reset(reset),
        .address(memoryAddress),
        .writeData(memoryWriteData),
        .writeEnable(memoryWriteEnable),
        .buttons(buttons),
        .serialRx(serialRx),
        .readData(memoryReadData),
        .leds(leds),
        .serialTx(serialTx),
        .micData(micData),
        .micClock(micClock),
        .micSelect(micSelect),
        .audioEnable(audioEnable),
        .audioOut(audioOut)
    );
endmodule

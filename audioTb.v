`timescale 1ns / 1ps
module audioTb;
    reg clock = 1'b0, reset = 1'b1, micBit = 1'b0, writeEnable = 1'b0;
    wire micData;
    reg [3:0] address = 4'd0;
    reg [31:0] writeData = 32'd0;
    wire [31:0] readData;
    wire micClock, micSelect, audioEnable, audioOut;
    integer index, highCount = 32'd0;
    audioIo device(
        .clock(clock),
        .reset(reset),
        .micData(micData),
        .address(address),
        .writeEnable(writeEnable),
        .writeData(writeData),
        .readData(readData),
        .micClock(micClock),
        .micSelect(micSelect),
        .audioEnable(audioEnable),
        .audioOut(audioOut)
    );
    always #50 clock = ~clock;
    assign micData = micClock === micSelect ? micBit : 1'bz;
    always @(micClock) if (micClock === micSelect) micBit <= ~micBit;
    task writeRegister(input [3:0] registerAddress, input [31:0] registerData);
        begin
            @(negedge clock);
            address = registerAddress;
            writeData = registerData;
            writeEnable = 1'b1;
            @(negedge clock);
            writeEnable = 1'b0;
        end
    endtask
    initial begin
        repeat (3) @(negedge clock);
        reset = 1'b0;
        writeRegister(4'd13, 32'd2);
        repeat (128) writeRegister(4'd12, 32'd192);
        wait (device.playSample == 8'd192);
        repeat (2) @(negedge clock);
        for (index = 32'd0; index < 32'd256; index = index + 32'd1) begin
            @(negedge clock);
            if (audioOut === 1'bz) highCount = highCount + 32'd1;
            else if (audioOut !== 1'b0) $fatal(1, "Audio output must drive low or float");
        end
        if (highCount != 32'd192 || !audioEnable) $fatal(1, "Playback density failed");
        repeat (5000) @(negedge clock);
        writeRegister(4'd13, 32'd3);
        wait (!device.micEmpty);
        address = 4'd9; #1;
        if (readData !== 32'd127 && readData !== 32'd128) $fatal(1, "Microphone silence conversion failed");
        writeRegister(4'd10, 32'd0);
        #1;
        if (device.micCount != 9'd0) $fatal(1, "Microphone pop failed");
        $display("PASS: microphone conversion, sample buffering, playback, open-drain output");
        $finish;
    end
    initial begin
        #2000000;
        $fatal(1, "Audio simulation timed out");
    end
endmodule

module audioCpuTb;
    reg clock = 1'b0, reset = 1'b1, micBit = 1'b0;
    wire micData;
    reg [4:0] buttons = 5'd1;
    wire [7:0] transmittedSample;
    wire transmittedReady;
    reg serialRx = 1'b1;
    integer receivedCount = 0;
    uartRx sampleReceiver(.clock(clock), .reset(reset), .serialRx(serialTx),
        .pop(transmittedReady), .readData(transmittedSample), .ready(transmittedReady));
    always @(posedge clock) if (!reset && device.memoryBus.audioDevice.playBuffer.takePush) begin
        if (device.memoryBus.audioDevice.playBuffer.writeData !== 8'd192) $fatal(1, "Received sample changed");
        receivedCount = receivedCount + 1;
    end
    reg [1:0] micPhase = 2'd0;
    wire [15:0] leds;
    wire serialTx, micClock, micSelect, audioEnable, audioOut;
    walkieCpu device(
        .clock(clock), .reset(reset),
        .buttons(buttons), .serialRx(serialRx), .micData(micData),
        .leds(leds), .serialTx(serialTx),
        .micClock(micClock), .micSelect(micSelect),
        .audioEnable(audioEnable), .audioOut(audioOut)
    );
    always #50 clock = ~clock;
    assign micData = micClock === micSelect ? micBit : 1'bz;
    always @(micClock) begin
        if (micClock === micSelect) begin
            micPhase <= micPhase + 2'd1;
            micBit <= micPhase != 2'd0;
        end
    end
    initial begin
        repeat (3) @(negedge clock);
        reset = 1'b0;
        wait (transmittedReady && transmittedSample == 8'd255);
        if (!audioEnable || !leds[0]) $fatal(1, "CPU transmit failed");
        buttons = 5'd0;
        repeat (200) @(negedge clock);
        repeat (160) begin
            serialRx = 1'b0; repeat (20) @(negedge clock);
            for (integer bitIndex = 0; bitIndex < 8; bitIndex = bitIndex + 1) begin
                serialRx = (8'd192 >> bitIndex) & 1'b1;
                repeat (20) @(negedge clock);
            end
            serialRx = 1'b1; repeat (20) @(negedge clock);
        end
        repeat (200) @(negedge clock);
        if (receivedCount != 160 || !device.memoryBus.audioDevice.playReady)
            $fatal(1, "CPU receive or playback priming failed");
        wait (device.memoryBus.audioDevice.playSample == 8'd192);
        buttons = 5'd2;
        wait (device.memoryBus.audioDevice.playSample == 8'd120 ||
              device.memoryBus.audioDevice.playSample == 8'd136);
        $display("PASS: CPU mic to UART, 160 received samples, buffered playback, tone");
        $finish;
    end
    initial begin
        #10000000;
        $fatal(1, "CPU audio simulation timed out");
    end
endmodule

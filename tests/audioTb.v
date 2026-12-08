`timescale 1ns / 1ps
module audioTb;
    reg clock = 1'b0, reset = 1'b1, micBit = 1'b0, writeEnable = 1'b0;
    reg [3:0] address = 4'd0;
    reg [31:0] writeData = 32'd0;
    wire [31:0] readData;
    wire micClock, audioEnable, audioOut;
    integer highCount = 0;

    audioIo device(.clock(clock), .reset(reset), .micData(micBit),
        .address(address), .writeEnable(writeEnable), .writeData(writeData),
        .readData(readData), .micClock(micClock),
        .audioEnable(audioEnable), .audioOut(audioOut));

    always #50 clock = ~clock;
    always @(posedge micClock) micBit <= ~micBit;

    task writeRegister(input [3:0] offset, input [31:0] value);
        begin
            @(negedge clock);
            address = offset;
            writeData = value;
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
        @(negedge clock);
        repeat (256) begin
            @(negedge clock);
            if (audioOut === 1'bz) highCount = highCount + 1;
            else if (audioOut !== 1'b0) $fatal(1, "invalid audio output");
        end
        if (highCount != 192 || !audioEnable) $fatal(1, "bad playback density");

        repeat (5000) @(negedge clock);
        writeRegister(4'd13, 32'd3);
        wait (!device.micEmpty);
        address = 4'd9;
        #1;
        if (readData !== 32'd127 && readData !== 32'd128) $fatal(1, "wrong mic midpoint");
        writeRegister(4'd10, 32'd0);
        if (!device.micEmpty) $fatal(1, "mic sample did not go pop");
        $display("correct audio conversion and buffering");
        $finish;
    end

    initial #2000000 $fatal(1, "timed out");
endmodule

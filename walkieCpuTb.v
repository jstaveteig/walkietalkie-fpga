`timescale 1ns / 1ps
module walkieCpuTb;
    reg clock = 1'b0;
    reg reset = 1'b1;
    reg [4:0] buttons = 5'd0;
    wire [15:0] leds;
    integer buttonPattern;

    walkieCpu device(
        .clock(clock),
        .reset(reset),
        .buttons(buttons),
        .leds(leds)
    );

    always #5 clock = ~clock;

    initial begin
        repeat (3) @(negedge clock);
        #1;
        device.memoryBus.dataMemory.MemoryArray[2] = 32'd21930;
        reset = 1'b0;
        for (buttonPattern = 0; buttonPattern < 32; buttonPattern = buttonPattern + 1) begin
            buttons = buttonPattern;
            repeat (40) @(negedge clock);
            #1;
            if (leds !== {11'd0, buttons})
                $fatal(1, "Button pattern %0d produced LEDs %h", buttonPattern, leds);
        end
        if (device.memoryBus.dataMemory.MemoryArray[2] !== 32'd21930)
            $fatal(1, "LED writes corrupted RAM address 2");
        force device.memoryAddress = 32'd69634;
        force device.memoryWriteData = 32'd4660;
        force device.memoryWriteEnable = 1'b1;
        @(negedge clock);
        #1;
        if (leds !== 16'd31 || device.memoryBus.dataMemory.MemoryArray[2] !== 32'd21930)
            $fatal(1, "Unmapped write changed LEDs or RAM");
        if (device.memoryReadData !== 32'd0)
            $fatal(1, "Unmapped address did not return zero");
        release device.memoryWriteData;
        force device.memoryAddress = 32'd2;
        force device.memoryWriteEnable = 1'b0;
        @(negedge clock);
        #1;
        if (device.memoryReadData !== 32'd21930)
            $fatal(1, "RAM read returned incorrect data");
        force device.memoryAddress = 32'd4096;
        @(negedge clock);
        #1;
        if (device.memoryReadData !== 32'd1464554545)
            $fatal(1, "Device ID read returned incorrect data");
        release device.memoryAddress;
        release device.memoryWriteEnable;
        reset = 1'b1;
        repeat (3) @(negedge clock);
        #1;
        if (leds !== 16'd0)
            $fatal(1, "Reset did not clear LEDs");
        $display("PASS: all 32 button patterns, RAM isolation, unmapped access, RAM reads, device ID, reset");
        $finish;
    end
endmodule

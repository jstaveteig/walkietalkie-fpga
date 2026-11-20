`timescale 1ns / 1ps
module walkieTopTb;
    reg clock100 = 1'b0;
    reg resetN = 1'b0;
    reg [4:0] buttons = 5'd0;
    wire [15:0] leds;
    realtime previousEdge;
    integer clockSample;

    walkieTop device(
        .clock100(clock100),
        .resetN(resetN),
        .buttons(buttons),
        .leds(leds)
    );

    always #5 clock100 = ~clock100;

    initial begin
        repeat (3) @(negedge device.cpuClock);
        #1;
        resetN = 1'b1;
        repeat (4) @(negedge device.cpuClock);
        for (clockSample = 0; clockSample < 8; clockSample = clockSample + 1) begin
            previousEdge = $realtime;
            @(negedge device.cpuClock);
            if ($realtime - previousEdge != 100.0)
                $fatal(1, "CPU clock period is not 100 ns");
        end
        buttons = 5'b10101;
        repeat (40) @(negedge device.cpuClock);
        #1;
        if (leds !== 16'd21)
            $fatal(1, "Buttons did not reach LEDs");
        resetN = 1'b0;
        #1;
        if (device.cpuReset !== 1'b1)
            $fatal(1, "Reset did not assert immediately");
        repeat (3) @(negedge device.cpuClock);
        #1;
        if (leds !== 16'd0)
            $fatal(1, "Reset did not clear LEDs");
        resetN = 1'b1;
        buttons = 5'b01010;
        repeat (40) @(negedge device.cpuClock);
        #1;
        if (leds !== 16'd10)
            $fatal(1, "CPU did not restart after reset");
        $display("PASS: 10 MHz CPU clock, button mapping, reset, restart");
        $finish;
    end

    initial begin
        #100000;
        $fatal(1, "Simulation timed out");
    end
endmodule

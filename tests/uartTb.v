`timescale 1ns / 1ps
module uartTb;
    reg clock = 1'b0, reset = 1'b1, start = 1'b0;
    wire serial, txReady;

    uartTx tx(.clock(clock), .reset(reset), .start(start),
        .writeData(8'd166), .serialTx(serial), .ready(txReady));

    always #50 clock = ~clock;

    initial begin
        repeat (2) @(negedge clock);
        reset = 1'b0;
        start = 1'b1;
        @(negedge clock);
        start = 1'b0;
        if (serial !== 1'b0 || txReady !== 1'b0) $fatal(1, "No start bit");

        repeat (219) @(negedge clock);
        if (txReady !== 1'b0 || serial !== 1'b1) $fatal(1, "Missing idle bit");
        @(negedge clock);
        if (txReady !== 1'b1 || serial !== 1'b1) $fatal(1, "Wrong frame timing");
        $display("correct uart timing");
        $finish;
    end
endmodule

`timescale 1ns / 1ps
module uartTb;
    reg clock = 1'b0;
    reg reset = 1'b1;
    reg [4:0] buttons = 5'd0;
    wire [15:0] leds;
    wire serialTx;
    reg serialRx = 1'b1;
    integer receiveBit;

    walkieCpu device(
        .clock(clock),
        .reset(reset),
        .buttons(buttons),
        .serialRx(serialRx),
        .leds(leds),
        .serialTx(serialTx)
    );

    always #50 clock = ~clock;

    task checkByte(input [7:0] expectedValue);
        integer bitIndex;
        begin
            @(negedge serialTx);
            #1000;
            if (serialTx !== 1'b0) $fatal(1, "Invalid start bit");
            for (bitIndex = 0; bitIndex < 8; bitIndex = bitIndex + 1) begin
                #2000;
                if (serialTx !== expectedValue[bitIndex])
                    $fatal(1, "Wrong data bit %0d for byte %0d", bitIndex, expectedValue);
            end
            #2000;
            if (serialTx !== 1'b1) $fatal(1, "Invalid stop bit");
        end
    endtask

    initial begin
        repeat (3) @(negedge clock);
        #1;
        reset = 1'b0;
        checkByte(8'd0);
        buttons = 5'd21;
        checkByte(8'd21);
        repeat (300) begin
            @(negedge clock);
            if (serialTx !== 1'b1) $fatal(1, "Unchanged buttons retransmitted");
        end
        buttons = 5'd10;
        checkByte(8'd10);
        @(negedge clock);
        serialRx = 1'b0;
        #2000;
        for (receiveBit = 0; receiveBit < 8; receiveBit = receiveBit + 1) begin
            serialRx = (8'd166 >> receiveBit) & 1'b1;
            #2000;
        end
        serialRx = 1'b1;
        #10000;
        if (leds !== 16'd42506) $fatal(1, "Received byte did not reach CPU LEDs");
        reset = 1'b1;
        repeat (3) @(negedge clock);
        #1;
        if (serialTx !== 1'b1 || leds !== 16'd0) $fatal(1, "Reset failed");
        reset = 1'b0;
        checkByte(8'd10);
        $display("PASS: CPU MMIO, 500000 baud, receive to LEDs, change detection, reset");
        $finish;
    end

    initial begin
        #200000;
        $fatal(1, "Simulation timed out");
    end
endmodule

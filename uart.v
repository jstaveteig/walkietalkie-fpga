module uartTx(
    input clock,
    input reset,
    input start,
    input [7:0] writeData,
    output serialTx,
    output ready
);
    reg [9:0] shiftData;
    reg [4:0] cycleCount;
    reg [3:0] bitCount;
    reg busy;

    assign serialTx = shiftData[0];
    assign ready = !busy;

    always @(posedge clock) begin
        if (reset) begin
            shiftData <= 10'b1111111111;
            cycleCount <= 5'd0;
            bitCount <= 4'd0;
            busy <= 1'b0;
        end else if (!busy) begin
            if (start) begin
                shiftData <= {1'b1, writeData, 1'b0};
                cycleCount <= 5'd0;
                bitCount <= 4'd0;
                busy <= 1'b1;
            end
        end else if (cycleCount == 5'd19) begin
            cycleCount <= 5'd0;
            shiftData <= {1'b1, shiftData[9:1]};
            if (bitCount == 4'd9)
                busy <= 1'b0;
            else
                bitCount <= bitCount + 4'd1;
        end else begin
            cycleCount <= cycleCount + 5'd1;
        end
    end
endmodule

module uartRx(
    input clock,
    input reset,
    input serialRx,
    input pop,
    output reg [7:0] readData,
    output reg ready
);
    (* ASYNC_REG = "TRUE" *) reg [1:0] rxStages;
    reg [4:0] cycleCount;
    reg [3:0] bitCount;
    reg [7:0] shiftData;
    reg busy;

    always @(posedge clock) begin
        if (reset) begin
            rxStages <= 2'b11;
            cycleCount <= 5'd0;
            bitCount <= 4'd0;
            shiftData <= 8'd0;
            readData <= 8'd0;
            ready <= 1'b0;
            busy <= 1'b0;
        end else begin
            rxStages <= {rxStages[0], serialRx};
            if (pop) ready <= 1'b0;
            if (!busy) begin
                if (!rxStages[1]) begin
                    busy <= 1'b1;
                    bitCount <= 4'd0;
                    cycleCount <= 5'd9;
                end
            end else if (cycleCount != 5'd0) begin
                cycleCount <= cycleCount - 5'd1;
            end else begin
                cycleCount <= 5'd19;
                if (bitCount == 4'd0) begin
                    if (rxStages[1]) busy <= 1'b0;
                    else bitCount <= 4'd1;
                end else if (bitCount < 4'd9) begin
                    shiftData[bitCount - 4'd1] <= rxStages[1];
                    bitCount <= bitCount + 4'd1;
                end else begin
                    busy <= 1'b0;
                    if (rxStages[1] && (!ready || pop)) begin
                        readData <= shiftData;
                        ready <= 1'b1;
                    end
                end
            end
        end
    end
endmodule

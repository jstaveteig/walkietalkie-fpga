module walkieTop(
    input clock100,
    input resetN,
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
    reg [2:0] clockCount = 3'd0;
    reg dividedClock = 1'b0;
    wire cpuClock;
    wire cpuReset;
    (* ASYNC_REG = "TRUE" *) reg [1:0] resetStages = 2'b11;

    always @(posedge clock100) begin
        if (clockCount == 3'd4) begin
            clockCount <= 3'd0;
            dividedClock <= ~dividedClock;
        end else begin
            clockCount <= clockCount + 3'd1;
        end
    end

    BUFG cpuClockBuffer(
        .I(dividedClock),
        .O(cpuClock)
    );

    always @(posedge cpuClock or negedge resetN) begin
        if (!resetN)
            resetStages <= 2'b11;
        else
            resetStages <= {resetStages[0], 1'b0};
    end

    assign cpuReset = resetStages[1];

    walkieCpu cpuSystem(
        .clock(cpuClock),
        .reset(cpuReset),
        .buttons(buttons),
        .serialRx(serialRx),
        .leds(leds),
        .serialTx(serialTx),
        .micData(micData),
        .micClock(micClock),
        .micSelect(micSelect),
        .audioEnable(audioEnable),
        .audioOut(audioOut)
    );
endmodule

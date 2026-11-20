module audioIo(
    input clock,
    input reset,
    input micData,
    input [3:0] address,
    input writeEnable,
    input [31:0] writeData,
    output reg [31:0] readData,
    output reg micClock,
    output micSelect,
    output audioEnable,
    output audioOut
);
    reg [2:0] micClockCount;
    (* ASYNC_REG = "TRUE" *) reg [1:0] micStages;
    reg [6:0] sampleCount;
    reg signed [31:0] integralOne, integralTwo, integralThree;
    reg signed [31:0] delayOne, delayTwo, delayThree;
    wire signed [31:0] combOne, combTwo, combThree, scaledSample;
    reg [2:0] audioControl;
    reg [2:0] tonePhase;
    reg [7:0] playSample;
    reg playReady;
    reg [8:0] audioSum;
    wire [7:0] micSample, micFront, playFront;
    wire [8:0] micCount, playCount;
    wire micEmpty, micFull, playEmpty, playFull, sampleTick, clearBuffers;

    assign micSelect = 1'b1;
    assign audioEnable = audioControl[1];
    assign audioOut = audioSum[8] ? 1'bz : 1'b0;
    assign sampleTick = micClock && micClockCount == 3'd3 && sampleCount == 7'd124;
    assign clearBuffers = reset || (writeEnable && address == 4'd14);
    assign combOne = integralThree - delayOne;
    assign combTwo = combOne - delayTwo;
    assign combThree = combTwo - delayThree;
    assign scaledSample = combThree >>> 6'd10;
    assign micSample = scaledSample < -32'sd128 ? 8'd0 :
                       scaledSample > 32'sd127 ? 8'd255 : scaledSample[7:0] + 8'd128;

    audioBuffer micBuffer(
        .clock(clock), .reset(clearBuffers),
        .push(sampleTick && audioControl[0]),
        .pop(writeEnable && address == 4'd10),
        .writeData(micSample), .readData(micFront),
        .count(micCount), .empty(micEmpty), .full(micFull)
    );

    audioBuffer playBuffer(
        .clock(clock), .reset(clearBuffers),
        .push(writeEnable && address == 4'd12),
        .pop(sampleTick && audioControl[1] && !audioControl[2] && playReady && !playEmpty),
        .writeData(writeData[7:0]), .readData(playFront),
        .count(playCount), .empty(playEmpty), .full(playFull)
    );

    always @* begin
        case (address)
            4'd8: readData = {15'd0, micCount, 6'd0, micFull, !micEmpty};
            4'd9: readData = {24'd0, micFront};
            4'd11: readData = {15'd0, playCount, 5'd0, playReady, playEmpty, !playFull};
            4'd13: readData = {29'd0, audioControl};
            default: readData = 32'd0;
        endcase
    end

    always @(posedge clock) begin
        if (reset) begin
            micClockCount <= 3'd0;
            micClock <= 1'b0;
            micStages <= 2'b00;
            sampleCount <= 7'd0;
            integralOne <= 32'sd0;
            integralTwo <= 32'sd0;
            integralThree <= 32'sd0;
            delayOne <= 32'sd0;
            delayTwo <= 32'sd0;
            delayThree <= 32'sd0;
            audioControl <= 3'b000;
            tonePhase <= 3'd0;
            playSample <= 8'd128;
            playReady <= 1'b0;
            audioSum <= 9'd0;
        end else begin
            micStages <= {micStages[0], micData};
            if (clearBuffers || playEmpty) playReady <= 1'b0;
            else if (playCount >= 9'd128) playReady <= 1'b1;
            audioSum <= {1'b0, audioSum[7:0]} + {1'b0, playSample};
            if (writeEnable && address == 4'd13) audioControl <= writeData[2:0];
            if (micClockCount == 3'd4) begin
                micClockCount <= 3'd0;
                micClock <= ~micClock;
            end else micClockCount <= micClockCount + 3'd1;
            if (micClock && micClockCount == 3'd3) begin
                integralOne <= integralOne + (micStages[1] ? 32'sd1 : -32'sd1);
                integralTwo <= integralTwo + integralOne;
                integralThree <= integralThree + integralTwo;
                if (sampleCount == 7'd124) begin
                    sampleCount <= 7'd0;
                    delayOne <= integralThree;
                    delayTwo <= combOne;
                    delayThree <= combTwo;
                    tonePhase <= tonePhase + 3'd1;
                    playSample <= audioControl[2] ? (tonePhase[2] ? 8'd136 : 8'd120) :
                                  audioControl[1] && playReady && !playEmpty ? playFront : 8'd128;
                end else sampleCount <= sampleCount + 7'd1;
            end
            if (clearBuffers) playSample <= 8'd128;
        end
    end
endmodule

module audioBuffer(
    input clock, reset, push, pop,
    input [7:0] writeData,
    output [7:0] readData,
    output reg [8:0] count,
    output empty, full
);
    reg [7:0] samples [0:255];
    reg [7:0] readIndex, writeIndex;
    wire takePop, takePush;
    assign empty = count == 9'd0;
    assign full = count == 9'd256;
    assign readData = empty ? 8'd128 : samples[readIndex];
    assign takePop = pop && !empty;
    assign takePush = push && (!full || takePop);

    always @(posedge clock) begin
        if (reset) begin
            readIndex <= 8'd0;
            writeIndex <= 8'd0;
            count <= 9'd0;
        end else begin
            if (takePush) begin
                samples[writeIndex] <= writeData;
                writeIndex <= writeIndex + 8'd1;
            end
            if (takePop) readIndex <= readIndex + 8'd1;
            case ({takePush, takePop})
                2'b10: count <= count + 9'd1;
                2'b01: count <= count - 9'd1;
            endcase
        end
    end
endmodule

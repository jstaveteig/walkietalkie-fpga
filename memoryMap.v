module memoryMap(
    input clock,
    input reset,
    input [31:0] address,
    input [31:0] writeData,
    input writeEnable,
    input touchPtt,
    input serialRx,
    input micData,
    output [31:0] readData,
    output reg [15:0] leds,
    output serialTx,
    output micClock,
    output micSelect,
    output audioEnable,
    output audioOut
);
    wire ramAddress;
    wire [31:0] ramReadData;
    reg ramSelected;
    reg [31:0] ioReadData;
    (* ASYNC_REG = "TRUE" *) reg [1:0] touchStages;
    wire txReady, rxReady;
    wire [7:0] rxData;
    wire [31:0] audioReadData;

    assign ramAddress = address[31:12] == 20'd0;
    assign readData = ramSelected ? ramReadData : ioReadData;

    RAM dataMemory(
        .clk(clock),
        .wEn(writeEnable && ramAddress && !reset),
        .addr(address[11:0]),
        .dataIn(writeData),
        .dataOut(ramReadData)
    );

    audioIo audioDevice(
        .clock(clock),
        .reset(reset),
        .micData(micData),
        .address(address[3:0]),
        .writeEnable(writeEnable && address[31:4] == 28'd256 && !reset),
        .writeData(writeData),
        .readData(audioReadData),
        .micClock(micClock),
        .micSelect(micSelect),
        .audioEnable(audioEnable),
        .audioOut(audioOut)
    );

    uartTx transmitter(
        .clock(clock),
        .reset(reset),
        .start(writeEnable && address == 32'd4103 && !reset),
        .writeData(writeData[7:0]),
        .serialTx(serialTx),
        .ready(txReady)
    );

    uartRx receiver(
        .clock(clock),
        .reset(reset),
        .serialRx(serialRx),
        .pop(writeEnable && address == 32'd4102 && !reset),
        .readData(rxData),
        .ready(rxReady)
    );

    always @(posedge clock) begin
        if (reset) begin
            touchStages <= 2'b00;
            ramSelected <= 1'b0;
            ioReadData <= 32'd0;
            leds <= 16'd0;
        end else begin
            touchStages <= {touchStages[0], touchPtt};
            ramSelected <= ramAddress;

            case (address)
                32'd4096: ioReadData <= 32'd1464554545;
                32'd4097: ioReadData <= {31'd0, touchStages[1]};
                32'd4098: ioReadData <= {16'd0, leds};
                32'd4100: ioReadData <= {30'd0, txReady, rxReady};
                32'd4101: ioReadData <= {24'd0, rxData};
                32'd4104, 32'd4105, 32'd4107, 32'd4109: ioReadData <= audioReadData;
                default: ioReadData <= 32'd0;
            endcase

            if (writeEnable && address == 32'd4098)
                leds <= writeData[15:0];
        end
    end
endmodule

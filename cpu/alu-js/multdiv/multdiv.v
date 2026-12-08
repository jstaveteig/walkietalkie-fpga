module multdiv(
	data_operandA, data_operandB, 
	ctrl_MULT, ctrl_DIV, 
	clock, 
	data_result, data_exception, data_resultRDY);

    input [31:0] data_operandA, data_operandB;
    input ctrl_MULT, ctrl_DIV, clock;

    output [31:0] data_result;
    output data_exception, data_resultRDY;

    wire [31:0] data_operandAReg, data_operandBReg;
    wire [63:0] multResult;
    wire [31:0] divResult;
    wire divExeception, divComplete;
    wire multStart, multPending, multComplete, multException, multReady;

    assign multStart = ctrl_MULT & ~ctrl_DIV;
    assign multComplete = multPending & ~(ctrl_MULT | ctrl_DIV);
    assign multException = |(multResult[63:32] ^ {32{multResult[31]}});


    assign data_result = whichOperation ? divResult : multResult[31:0];

    assign data_exception = whichOperation ? divExeception :
                            (multException & multReady);

    assign data_resultRDY = whichOperation ? divComplete : multReady;

    wire whichOperation; // 0 is mult 1 is div
    dffe_ref whichOperationRegister(
        .q(whichOperation),
        .d(ctrl_DIV),
        .clk(clock),
        .en(ctrl_DIV | ctrl_MULT),
        .clr(1'b0)
    );

    reg32bit operandARegister(
        .d(data_operandA),
        .clk(clock),
        .clr(1'b0),
        .en(multStart),
        .q(data_operandAReg)
    );

    reg32bit operandBRegister(
        .d(data_operandB),
        .clk(clock),
        .clr(1'b0),
        .en(multStart),
        .q(data_operandBReg)
    );

    mult mainMult(
        .data_operandA(data_operandAReg),
        .data_operandB(data_operandBReg),
        .data_result(multResult)
    );

    div mainDiv(
        .data_operandA(data_operandA),
        .data_operandB(data_operandB),
        .data_result(divResult),
        .ctrl_DIV(ctrl_DIV),
        .ctrl_MULT(ctrl_MULT),
        .clock(clock),
        .data_exception(divExeception),
        .data_resultRDY(divComplete)
    );

    dffe_ref multPendingRegister(
        .q(multPending),
        .d(multStart),
        .clk(clock),
        .en(1'b1),
        .clr(1'b0)
    );

    dffe_ref resultRDYRegister(
        .q(multReady),
        .d(multComplete),
        .clk(clock),
        .en(1'b1),
        .clr(1'b0)
    );

endmodule

module div(
    data_operandA,
    data_operandB,
    ctrl_MULT, ctrl_DIV,
    clock,
    data_result, data_exception, data_resultRDY
);

    input [31:0] data_operandA, data_operandB;
    input ctrl_MULT, ctrl_DIV, clock;

    output [31:0] data_result;
    output data_exception, data_resultRDY;

    wire RQEnable;
    wire [63:0] RQInput;

    assign RQEnable = ctrl_DIV | divPending;
    assign RQInput = ctrl_DIV ? RQInitial : RQNext;

    wire [5:0] divCountNext, divCount;
    wire [31:0] data_operandBReg;

    wire [31:0] magnitudeA, magnitudeB;
    wire [31:0] negA, negB;
    wire [63:0] RQInitial;
    wire [63:0] RQNext;
    wire [63:0] RQCurrent;

    wire originalInputSignWNext, originalInputSignW;
    assign originalInputSignWNext = data_operandA[31] ^ data_operandB[31];

    wire divideByZeroAreWeNext, divideByZeroAreWe;
    assign divideByZeroAreWeNext = (&(~magnitudeB[31:0]));

    assign data_exception = (divideByZeroAreWe | divOverflow) & data_resultRDY;

    wire divDone;
    wire divPending, divPendingNext;

    assign divPendingNext = ctrl_DIV ? 1'b1 :
                            (ctrl_MULT | divDone) ? 1'b0 :
                            divPending;

    add_sub addAndSub0(
        .data_operandA(32'b0),
        .data_operandB(data_operandA),
        .ctrl_ALUopcode(5'b00001),
        .data_result(negA),
        .overflow(),
        .isNotEqual(),
        .isLessThan()
    );

    add_sub addAndSub1(
        .data_operandA(32'b0),
        .data_operandB(data_operandB),
        .ctrl_ALUopcode(5'b00001),
        .data_result(negB),
        .overflow(),
        .isNotEqual(),
        .isLessThan()
    );

    assign magnitudeA = data_operandA[31] ? negA : data_operandA;
    assign magnitudeB = data_operandB[31] ? negB : data_operandB;

    assign RQInitial = {32'b0, magnitudeA};

    wire [63:0] RQNextStage0;
    wire msbR;

    assign msbR = RQCurrent[63];

    wire [31:0] RQMinus, RQPlus;

    add_sub addAndSub2(
        .data_operandA(RQCurrent[62:31]),
        .data_operandB(data_operandBReg),
        .ctrl_ALUopcode(5'b00001),
        .data_result(RQMinus),
        .overflow(),
        .isNotEqual(),
        .isLessThan()
    );

    add_sub addAndSub3(
        .data_operandA(RQCurrent[62:31]),
        .data_operandB(data_operandBReg),
        .ctrl_ALUopcode(5'b00000),
        .data_result(RQPlus),
        .overflow(),
        .isNotEqual(),
        .isLessThan()
    );

    wire [31:0] whichStage0;

    assign whichStage0 = msbR ? RQPlus : RQMinus;
    assign RQNextStage0 = {
        whichStage0, RQCurrent[30:0], ~whichStage0[31]
    };

    assign RQNext = RQNextStage0;

    wire [31:0] negativeRQCurrent;
    assign data_result = divideByZeroAreWe ? 32'b0 :
                        originalInputSignW ? negativeRQCurrent :
                        RQCurrent[31:0];

    add_sub addAndSub4(
        .data_operandA(32'b0),
        .data_operandB(RQCurrent[31:0]),
        .ctrl_ALUopcode(5'b00001),
        .data_result(negativeRQCurrent),
        .overflow(),
        .isNotEqual(),
        .isLessThan()
    );

    reg32bit #(.WIDTH(64)) RQRegister(
        .d(RQInput),
        .clk(clock),
        .clr(1'b0),
        .en(RQEnable),
        .q(RQCurrent)
    );

    reg32bit operandBRegister(
        .d(magnitudeB),
        .clk(clock),
        .clr(1'b0),
        .en(ctrl_DIV),
        .q(data_operandBReg)
    );

    reg32bit #(.WIDTH(6)) cycleCounter(
        .d(ctrl_DIV ? 6'b0 : divCountNext),
        .clk(clock),
        .clr(1'b0),
        .en(ctrl_DIV | divPending),
        .q(divCount)
    );

    dffe_ref originalInputSign(
        .q(originalInputSignW),
        .d(originalInputSignWNext),
        .clk(clock),
        .en(ctrl_DIV),
        .clr(1'b0)
    );

    dffe_ref divPendingReg(
        .q(divPending),
        .d(divPendingNext),
        .clk(clock),
        .en(1'b1),
        .clr(1'b0)
    );

    dffe_ref resultRDYRegister(
        .q(data_resultRDY),
        .d(divDone & divPending & ~(ctrl_MULT | ctrl_DIV)),
        .clk(clock),
        .en(1'b1),
        .clr(1'b0)
    );

    dffe_ref divideByZeroRegister(
        .q(divideByZeroAreWe),
        .d(divideByZeroAreWeNext),
        .clk(clock),
        .en(ctrl_DIV),
        .clr(1'b0)
    );
    wire divOverflowNext, divOverflow; // edge case where -1/-2^31

    assign divOverflowNext = data_operandA[31] &
                            (~|data_operandA[30:0]) &
                            (&data_operandB);

    dffe_ref divOverflowRegister(
        .q(divOverflow),
        .d(divOverflowNext),
        .clk(clock),
        .en(ctrl_DIV),
        .clr(1'b0)
    );

    assign divCountNext[0] = ~divCount[0];
    assign divCountNext[1] = divCount[1] ^ divCount[0];
    assign divCountNext[2] = divCount[2] ^ (&divCount[1:0]);
    assign divCountNext[3] = divCount[3] ^ (&divCount[2:0]);
    assign divCountNext[4] = divCount[4] ^ (&divCount[3:0]);
    assign divCountNext[5] = divCount[5] ^ (&divCount[4:0]);

    assign divDone = divPending & (divCount[5] ? 1'b0 : (divCount[4] ? (divCount[3] ? (divCount[2] ? (divCount[1] ? divCount[0] : 1'b0) : 1'b0) : 1'b0) : 1'b0));


endmodule
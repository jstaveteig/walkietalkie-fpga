module add_sub(data_operandA, data_operandB, ctrl_ALUopcode, data_result, overflow, isNotEqual, isLessThan);
        
    input [31:0] data_operandA, data_operandB;
    input [4:0] ctrl_ALUopcode;

    output [31:0] data_result;
    output overflow, isNotEqual, isLessThan;

    wire[31:0] not_b;
    wire[31:0] input_b;
    wire[3:0] carry;
    wire [1:0] gatewire;

    assign input_b[0] = ctrl_ALUopcode[0] ? not_b[0] : data_operandB[0];
    assign input_b[1] = ctrl_ALUopcode[0] ? not_b[1] : data_operandB[1];
    assign input_b[2] = ctrl_ALUopcode[0] ? not_b[2] : data_operandB[2];
    assign input_b[3] = ctrl_ALUopcode[0] ? not_b[3] : data_operandB[3];
    assign input_b[4] = ctrl_ALUopcode[0] ? not_b[4] : data_operandB[4];
    assign input_b[5] = ctrl_ALUopcode[0] ? not_b[5] : data_operandB[5];
    assign input_b[6] = ctrl_ALUopcode[0] ? not_b[6] : data_operandB[6];
    assign input_b[7] = ctrl_ALUopcode[0] ? not_b[7] : data_operandB[7];
    assign input_b[8] = ctrl_ALUopcode[0] ? not_b[8] : data_operandB[8];
    assign input_b[9] = ctrl_ALUopcode[0] ? not_b[9] : data_operandB[9];
    assign input_b[10] = ctrl_ALUopcode[0] ? not_b[10] : data_operandB[10];
    assign input_b[11] = ctrl_ALUopcode[0] ? not_b[11] : data_operandB[11];
    assign input_b[12] = ctrl_ALUopcode[0] ? not_b[12] : data_operandB[12];
    assign input_b[13] = ctrl_ALUopcode[0] ? not_b[13] : data_operandB[13];
    assign input_b[14] = ctrl_ALUopcode[0] ? not_b[14] : data_operandB[14];
    assign input_b[15] = ctrl_ALUopcode[0] ? not_b[15] : data_operandB[15];
    assign input_b[16] = ctrl_ALUopcode[0] ? not_b[16] : data_operandB[16];
    assign input_b[17] = ctrl_ALUopcode[0] ? not_b[17] : data_operandB[17];
    assign input_b[18] = ctrl_ALUopcode[0] ? not_b[18] : data_operandB[18];
    assign input_b[19] = ctrl_ALUopcode[0] ? not_b[19] : data_operandB[19];
    assign input_b[20] = ctrl_ALUopcode[0] ? not_b[20] : data_operandB[20];
    assign input_b[21] = ctrl_ALUopcode[0] ? not_b[21] : data_operandB[21];
    assign input_b[22] = ctrl_ALUopcode[0] ? not_b[22] : data_operandB[22];
    assign input_b[23] = ctrl_ALUopcode[0] ? not_b[23] : data_operandB[23];
    assign input_b[24] = ctrl_ALUopcode[0] ? not_b[24] : data_operandB[24];
    assign input_b[25] = ctrl_ALUopcode[0] ? not_b[25] : data_operandB[25];
    assign input_b[26] = ctrl_ALUopcode[0] ? not_b[26] : data_operandB[26];
    assign input_b[27] = ctrl_ALUopcode[0] ? not_b[27] : data_operandB[27];
    assign input_b[28] = ctrl_ALUopcode[0] ? not_b[28] : data_operandB[28];
    assign input_b[29] = ctrl_ALUopcode[0] ? not_b[29] : data_operandB[29];
    assign input_b[30] = ctrl_ALUopcode[0] ? not_b[30] : data_operandB[30];
    assign input_b[31] = ctrl_ALUopcode[0] ? not_b[31] : data_operandB[31];


    not not_b0(not_b[0], data_operandB[0]);
    not not_b1(not_b[1], data_operandB[1]);
    not not_b2(not_b[2], data_operandB[2]);
    not not_b3(not_b[3], data_operandB[3]);
    not not_b4(not_b[4], data_operandB[4]);
    not not_b5(not_b[5], data_operandB[5]);
    not not_b6(not_b[6], data_operandB[6]);
    not not_b7(not_b[7], data_operandB[7]);
    not not_b8(not_b[8], data_operandB[8]);
    not not_b9(not_b[9], data_operandB[9]);
    not not_b10(not_b[10], data_operandB[10]);
    not not_b11(not_b[11], data_operandB[11]);
    not not_b12(not_b[12], data_operandB[12]);
    not not_b13(not_b[13], data_operandB[13]);
    not not_b14(not_b[14], data_operandB[14]);
    not not_b15(not_b[15], data_operandB[15]);
    not not_b16(not_b[16], data_operandB[16]);
    not not_b17(not_b[17], data_operandB[17]);
    not not_b18(not_b[18], data_operandB[18]);
    not not_b19(not_b[19], data_operandB[19]);
    not not_b20(not_b[20], data_operandB[20]);
    not not_b21(not_b[21], data_operandB[21]);
    not not_b22(not_b[22], data_operandB[22]);
    not not_b23(not_b[23], data_operandB[23]);
    not not_b24(not_b[24], data_operandB[24]);
    not not_b25(not_b[25], data_operandB[25]);
    not not_b26(not_b[26], data_operandB[26]);
    not not_b27(not_b[27], data_operandB[27]);
    not not_b28(not_b[28], data_operandB[28]);
    not not_b29(not_b[29], data_operandB[29]);
    not not_b30(not_b[30], data_operandB[30]);
    not not_b31(not_b[31], data_operandB[31]);

    assign carry[0] = ctrl_ALUopcode[0];

    wire [3:0] p, g;
    wire [1:0] overflowChecker;

    look_ahead_8bit bit0to7adder(
        .data_operandA(data_operandA[7:0]),
        .data_operandB(input_b[7:0]),
        .Cin(carry[0]),
        .result(data_result[7:0]),
        .propagate(p[0]),
        .gen(g[0]),
        .lastCarries());

    look_ahead_8bit bit8to15adder(
        .data_operandA(data_operandA[15:8]),
        .data_operandB(input_b[15:8]),
        .Cin(carry[1]),
        .result(data_result[15:8]),
        .propagate(p[1]),
        .gen(g[1]),
        .lastCarries());

    look_ahead_8bit bit16to23adder(
        .data_operandA(data_operandA[23:16]),
        .data_operandB(input_b[23:16]),
        .Cin(carry[2]),
        .result(data_result[23:16]),
        .propagate(p[2]),
        .gen(g[2]),
        .lastCarries());

    look_ahead_8bit bit24to31adder(
        .data_operandA(data_operandA[31:24]),
        .data_operandB(input_b[31:24]),
        .Cin(carry[3]),
        .result(data_result[31:24]),
        .propagate(p[3]),
        .gen(g[3]),
        .lastCarries(overflowChecker[1:0]));

    ALUxor overflowCheckXOR(
        .a(overflowChecker[0]),
        .b(overflowChecker[1]),
        .result(overflow) );

    or isNotEqualGate0( gatewire[0], data_result[15], data_result[14], data_result[13], data_result[12], 
    data_result[11], data_result[10], data_result[9], data_result[8], data_result[7], 
    data_result[6], data_result[5], data_result[4], data_result[3], data_result[2], data_result[1], data_result[0]);

    or isNotEqualGate1( gatewire[1], data_result[16], data_result[17], data_result[18], data_result[19], 
    data_result[20], data_result[21], data_result[22], data_result[23], data_result[24], 
    data_result[25], data_result[26], data_result[27], data_result[28], data_result[29], data_result[30], data_result[31]);

    or isNotEqualGate2( isNotEqual, gatewire[1], gatewire[0]);

    ALUxor isLessThanGate( overflow, data_result[31], isLessThan);

    look_ahead_4bit abstractedAdder(
        .p(p[3:0]),
        .g(g[3:0]),
        .Cin(carry[0]),
        .carry(carry[3:1])
    );



endmodule
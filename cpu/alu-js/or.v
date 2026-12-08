module aluor(data_operandA, data_operandB, data_result);

    input [31:0] data_operandA, data_operandB;
    output [31:0] data_result;

    or orGate0(data_result[0], data_operandA[0], data_operandB[0]);
    or orGate1(data_result[1], data_operandA[1], data_operandB[1]);
    or orGate2(data_result[2], data_operandA[2], data_operandB[2]);
    or orGate3(data_result[3], data_operandA[3], data_operandB[3]);
    or orGate4(data_result[4], data_operandA[4], data_operandB[4]);
    or orGate5(data_result[5], data_operandA[5], data_operandB[5]);
    or orGate6(data_result[6], data_operandA[6], data_operandB[6]);
    or orGate7(data_result[7], data_operandA[7], data_operandB[7]);
    or orGate8(data_result[8], data_operandA[8], data_operandB[8]);
    or orGate9(data_result[9], data_operandA[9], data_operandB[9]);
    or orGate10(data_result[10], data_operandA[10], data_operandB[10]);
    or orGate11(data_result[11], data_operandA[11], data_operandB[11]);
    or orGate12(data_result[12], data_operandA[12], data_operandB[12]);
    or orGate13(data_result[13], data_operandA[13], data_operandB[13]);
    or orGate14(data_result[14], data_operandA[14], data_operandB[14]);
    or orGate15(data_result[15], data_operandA[15], data_operandB[15]);
    or orGate16(data_result[16], data_operandA[16], data_operandB[16]);
    or orGate17(data_result[17], data_operandA[17], data_operandB[17]);
    or orGate18(data_result[18], data_operandA[18], data_operandB[18]);
    or orGate19(data_result[19], data_operandA[19], data_operandB[19]);
    or orGate20(data_result[20], data_operandA[20], data_operandB[20]);
    or orGate21(data_result[21], data_operandA[21], data_operandB[21]);
    or orGate22(data_result[22], data_operandA[22], data_operandB[22]);
    or orGate23(data_result[23], data_operandA[23], data_operandB[23]);
    or orGate24(data_result[24], data_operandA[24], data_operandB[24]);
    or orGate25(data_result[25], data_operandA[25], data_operandB[25]);
    or orGate26(data_result[26], data_operandA[26], data_operandB[26]);
    or orGate27(data_result[27], data_operandA[27], data_operandB[27]);
    or orGate28(data_result[28], data_operandA[28], data_operandB[28]);
    or orGate29(data_result[29], data_operandA[29], data_operandB[29]);
    or orGate30(data_result[30], data_operandA[30], data_operandB[30]);
    or orGate31(data_result[31], data_operandA[31], data_operandB[31]);

endmodule
module look_ahead_8bit(data_operandA, data_operandB, Cin, result, propagate, gen, lastCarries);
        
    input [7:0] data_operandA, data_operandB;
    input Cin;
    output [7:0] result;
    output propagate, gen;
    output [1:0] lastCarries;

    wire [7:0] g, p;
    wire [8:0] carry;

    and g0and(g[0], data_operandA[0], data_operandB[0]);
    and g1and(g[1], data_operandA[1], data_operandB[1]);
    and g2and(g[2], data_operandA[2], data_operandB[2]);
    and g3and(g[3], data_operandA[3], data_operandB[3]);
    and g4and(g[4], data_operandA[4], data_operandB[4]);
    and g5and(g[5], data_operandA[5], data_operandB[5]);
    and g6and(g[6], data_operandA[6], data_operandB[6]);
    and g7and(g[7], data_operandA[7], data_operandB[7]);

    assign carry[0] = Cin;

    ALUxor p0xor(
        .a(data_operandA[0]),
        .b(data_operandB[0]),
        .result(p[0]) );

    ALUxor p1xor(
        .a(data_operandA[1]),
        .b(data_operandB[1]),
        .result(p[1]) );

    ALUxor p2xor(
        .a(data_operandA[2]),
        .b(data_operandB[2]),
        .result(p[2]) );

    ALUxor p3xor(
        .a(data_operandA[3]),
        .b(data_operandB[3]),
        .result(p[3]) );

    ALUxor p4xor(
        .a(data_operandA[4]),
        .b(data_operandB[4]),
        .result(p[4]) );

    ALUxor p5xor(
        .a(data_operandA[5]),
        .b(data_operandB[5]),
        .result(p[5]) );

    ALUxor p6xor(
        .a(data_operandA[6]),
        .b(data_operandB[6]),
        .result(p[6]) );

    ALUxor p7xor(
        .a(data_operandA[7]),
        .b(data_operandB[7]),
        .result(p[7]) );

    wire c1;
    and andc1_0(c1, carry[0], p[0]);

    wire [1:0] c2;
    and andc2_0(c2[0], g[0], p[1]);
    and andc2_1(c2[1], p[0], p[1], carry[0]);

    wire [2:0] c3;
    and andc3_0(c3[0], p[2], g[1]);
    and andc3_1(c3[1], p[2], p[1], g[0]);
    and andc3_2(c3[2], p[2], p[1], p[0], carry[0]);

    wire [3:0] c4;
    and andc4_0(c4[0], p[3], g[2]);
    and andc4_1(c4[1], p[3], p[2], g[1]);
    and andc4_2(c4[2], p[3], p[2], p[1], g[0]);
    and andc4_3(c4[3], p[3], p[2], p[1], p[0], carry[0]);

    wire [4:0] c5;
    and andc5_0(c5[0], p[4], g[3]);
    and andc5_1(c5[1], p[4], p[3], g[2]);
    and andc5_2(c5[2], p[4], p[3], p[2], g[1]);
    and andc5_3(c5[3], p[4], p[3], p[2], p[1], g[0]);
    and andc5_4(c5[4], p[4], p[3], p[2], p[1], p[0], carry[0]);

    wire [5:0] c6;
    and andc6_0(c6[0], p[5], g[4]);
    and andc6_1(c6[1], p[5], p[4], g[3]);
    and andc6_2(c6[2], p[5], p[4], p[3], g[2]);
    and andc6_3(c6[3], p[5], p[4], p[3], p[2], g[1]);
    and andc6_4(c6[4], p[5], p[4], p[3], p[2], p[1], g[0]);
    and andc6_5(c6[5], p[5], p[4], p[3], p[2], p[1], p[0], carry[0]);

    wire [6:0] c7;
    and andc7_0(c7[0], p[6], g[5]);
    and andc7_1(c7[1], p[6], p[5], g[4]);
    and andc7_2(c7[2], p[6], p[5], p[4], g[3]);
    and andc7_3(c7[3], p[6], p[5], p[4], p[3], g[2]);
    and andc7_4(c7[4], p[6], p[5], p[4], p[3], p[2], g[1]);
    and andc7_5(c7[5], p[6], p[5], p[4], p[3], p[2], p[1], g[0]);
    and andc7_6(c7[6], p[6], p[5], p[4], p[3], p[2], p[1], p[0], carry[0]);

    wire [7:0] c8;
    and andc8_0(c8[0], p[7], g[6]);
    and andc8_1(c8[1], p[7], p[6], g[5]);
    and andc8_2(c8[2], p[7], p[6], p[5], g[4]);
    and andc8_3(c8[3], p[7], p[6], p[5], p[4], g[3]);
    and andc8_4(c8[4], p[7], p[6], p[5], p[4], p[3], g[2]);
    and andc8_5(c8[5], p[7], p[6], p[5], p[4], p[3], p[2], g[1]);
    and andc8_6(c8[6], p[7], p[6], p[5], p[4], p[3], p[2], p[1], g[0]);
    and andc8_7(c8[7], p[7], p[6], p[5], p[4], p[3], p[2], p[1], p[0], carry[0]);

    or C1or(carry[1], g[0], c1);
    or C2or(carry[2], g[1], c2[0], c2[1]);
    or C3or(carry[3], g[2], c3[0], c3[1], c3[2]);
    or C4or(carry[4], g[3], c4[0], c4[1], c4[2], c4[3]);
    or C5or(carry[5], g[4], c5[0], c5[1], c5[2], c5[3], c5[4]);
    or C6or(carry[6], g[5], c6[0], c6[1], c6[2], c6[3], c6[4], c6[5]);
    or C7or(carry[7], g[6], c7[0], c7[1], c7[2], c7[3], c7[4], c7[5], c7[6]);
    or C8or(carry[8], g[7], c8[0], c8[1], c8[2], c8[3], c8[4], c8[5], c8[6], c8[7]);

    ALUxor sum0(
        .a(p[0]),
        .b(carry[0]),
        .result(result[0])
    );
    ALUxor sum1(
        .a(p[1]),
        .b(carry[1]),
        .result(result[1])
    );
    ALUxor sum2(
        .a(p[2]),
        .b(carry[2]),
        .result(result[2])
    );
    ALUxor sum3(
        .a(p[3]),
        .b(carry[3]),
        .result(result[3])
    );
    ALUxor sum4(
        .a(p[4]),
        .b(carry[4]),
        .result(result[4])
    );
    ALUxor sum5(
        .a(p[5]),
        .b(carry[5]),
        .result(result[5])
    );
    ALUxor sum6(
        .a(p[6]),
        .b(carry[6]),
        .result(result[6])
    );
    ALUxor sum7(
        .a(p[7]),
        .b(carry[7]),
        .result(result[7])
    );

    and gPropagate(propagate, p[7],p[6],p[5],p[4],p[3],p[2],p[1],p[0]);
    or gGenerate(gen, g[7], c8[0], c8[1], c8[2], c8[3], c8[4], c8[5], c8[6]);
    assign lastCarries[0] = carry[7];
    assign lastCarries[1] = carry[8];
    


endmodule
module mux_32_32( selectBit, addSub, bitShift, orOut, andOut, data_result );
    input [4:0] selectBit;
    input [31:0] addSub;
    input [31:0] bitShift;
    input [31:0] orOut;
    input [31:0] andOut;
    output [31:0] data_result;

    wire [31:0] inputOrder [31:0];
    
    wire [31:0] stage_0 [15:0];
    wire [31:0] stage_1 [7:0];
    wire [31:0] stage_2 [3:0];
    wire [31:0] stage_3 [1:0];


    assign inputOrder[0][31:0] = addSub;
    assign inputOrder[1][31:0] = addSub;
    assign inputOrder[2][31:0] = andOut;
    assign inputOrder[3][31:0] = orOut;
    assign inputOrder[4][31:0] = bitShift;
    assign inputOrder[5][31:0] = bitShift;
    assign inputOrder[6][31:0] = 32'b0;
    assign inputOrder[7][31:0] = 32'b0;
    assign inputOrder[8][31:0] = 32'b0;
    assign inputOrder[9][31:0] = 32'b0;
    assign inputOrder[10][31:0] = 32'b0;
    assign inputOrder[11][31:0] = 32'b0;
    assign inputOrder[12][31:0] = 32'b0;
    assign inputOrder[13][31:0] = 32'b0;
    assign inputOrder[14][31:0] = 32'b0;
    assign inputOrder[15][31:0] = 32'b0;
    assign inputOrder[16][31:0] = 32'b0;
    assign inputOrder[17][31:0] = 32'b0;
    assign inputOrder[18][31:0] = 32'b0;
    assign inputOrder[19][31:0] = 32'b0;
    assign inputOrder[20][31:0] = 32'b0;
    assign inputOrder[21][31:0] = 32'b0;
    assign inputOrder[22][31:0] = 32'b0;
    assign inputOrder[23][31:0] = 32'b0;
    assign inputOrder[24][31:0] = 32'b0;
    assign inputOrder[25][31:0] = 32'b0;
    assign inputOrder[26][31:0] = 32'b0;
    assign inputOrder[27][31:0] = 32'b0;
    assign inputOrder[28][31:0] = 32'b0;
    assign inputOrder[29][31:0] = 32'b0;
    assign inputOrder[30][31:0] = 32'b0;
    assign inputOrder[31][31:0] = 32'b0;

    mux2to1_32 mux_0_0(inputOrder[0], inputOrder[1], selectBit[0], stage_0[0]);

    mux2to1_32 mux_0_1(inputOrder[2], inputOrder[3], selectBit[0], stage_0[1]);

    mux2to1_32 mux_0_2(inputOrder[4], inputOrder[5], selectBit[0], stage_0[2]);

    mux2to1_32 mux_0_3(inputOrder[6], inputOrder[7], selectBit[0], stage_0[3]);

    mux2to1_32 mux_0_4(inputOrder[8], inputOrder[9], selectBit[0], stage_0[4]);

    mux2to1_32 mux_0_5(inputOrder[10], inputOrder[11], selectBit[0], stage_0[5]);

    mux2to1_32 mux_0_6(inputOrder[12], inputOrder[13], selectBit[0], stage_0[6]);

    mux2to1_32 mux_0_7(inputOrder[14], inputOrder[15], selectBit[0], stage_0[7]);

    mux2to1_32 mux_0_8(inputOrder[16], inputOrder[17], selectBit[0], stage_0[8]);

    mux2to1_32 mux_0_9(inputOrder[18], inputOrder[19], selectBit[0], stage_0[9]);

    mux2to1_32 mux_0_10(inputOrder[20], inputOrder[21], selectBit[0], stage_0[10]);

    mux2to1_32 mux_0_11(inputOrder[22], inputOrder[23], selectBit[0], stage_0[11]);

    mux2to1_32 mux_0_12(inputOrder[24], inputOrder[25], selectBit[0], stage_0[12]);

    mux2to1_32 mux_0_13(inputOrder[26], inputOrder[27], selectBit[0], stage_0[13]);

    mux2to1_32 mux_0_14(inputOrder[28], inputOrder[29], selectBit[0], stage_0[14]);

    mux2to1_32 mux_0_15(inputOrder[30], inputOrder[31], selectBit[0], stage_0[15]);


    mux2to1_32 mux_1_0(stage_0[0], stage_0[1], selectBit[1], stage_1[0]);

    mux2to1_32 mux_1_1(stage_0[2], stage_0[3], selectBit[1], stage_1[1]);

    mux2to1_32 mux_1_2(stage_0[4], stage_0[5], selectBit[1], stage_1[2]);

    mux2to1_32 mux_1_3(stage_0[6], stage_0[7], selectBit[1], stage_1[3]);

    mux2to1_32 mux_1_4(stage_0[8], stage_0[9], selectBit[1], stage_1[4]);

    mux2to1_32 mux_1_5(stage_0[10], stage_0[11], selectBit[1], stage_1[5]);

    mux2to1_32 mux_1_6(stage_0[12], stage_0[13], selectBit[1], stage_1[6]);

    mux2to1_32 mux_1_7(stage_0[14], stage_0[15], selectBit[1], stage_1[7]);


    mux2to1_32 mux_2_0(stage_1[0], stage_1[1], selectBit[2], stage_2[0]);

    mux2to1_32 mux_2_1(stage_1[2], stage_1[3], selectBit[2], stage_2[1]);

    mux2to1_32 mux_2_2(stage_1[4], stage_1[5], selectBit[2], stage_2[2]);

    mux2to1_32 mux_2_3(stage_1[6], stage_1[7], selectBit[2], stage_2[3]);


    mux2to1_32 mux_3_0(stage_2[0], stage_2[1], selectBit[3], stage_3[0]);

    mux2to1_32 mux_3_1(stage_2[2], stage_2[3], selectBit[3], stage_3[1]);

    mux2to1_32 mux_4_0(stage_3[0], stage_3[1], selectBit[4], data_result);

endmodule


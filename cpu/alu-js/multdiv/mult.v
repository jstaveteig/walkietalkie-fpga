module mult #(
    parameter WIDTH = 32
)(
    input [WIDTH-1:0] data_operandA, data_operandB,
    output [(2*WIDTH)-1:0] data_result);
    wire [(WIDTH*2)-1:0] shiftedFinalPartialProducts[(WIDTH/2)-1:0];

    genvar i;


    wire [(WIDTH+1):0] partialProductTemp;
    muxBoothDecoder #(
        .WIDTH(WIDTH)
    ) specialMuxBoothDecoder(
        .outputPP(partialProductTemp),
        .inputA(data_operandA),
        .inputCode({ data_operandB[1], data_operandB[0], 1'b0})
    );
    assign shiftedFinalPartialProducts[0] = { {(WIDTH-2){partialProductTemp[WIDTH+1]}}, partialProductTemp };

    generate
        for(i = 1; i<(WIDTH)/2; i = i + 1) begin : loopPartialProducts
            wire [2:0] code;
            assign code = { data_operandB[((2*i)+1)], data_operandB[(2*i)], data_operandB[((2*i)-1)] };
            wire [(WIDTH+1):0] partialProducts;
            muxBoothDecoder #(
                .WIDTH(WIDTH)
            ) generalMuxBoothDecoder(
                .outputPP(partialProducts),
                .inputA(data_operandA),
                .inputCode(code)
            );
            wire [(WIDTH*2)-1:0] extendedPP;
            assign extendedPP = { {(WIDTH-2){partialProducts[WIDTH+1]}}, partialProducts };
            assign shiftedFinalPartialProducts[i] = extendedPP << (2*i);
        end
    endgenerate


    wire [63:0] stage1[10:0];
    generate
        for(i = 0; i<((WIDTH/2)/3); i = i + 1) begin : stage1Loop
            carrysave3to2 stage1CarrySave(
                .inputA(shiftedFinalPartialProducts[3*i]),
                .inputB(shiftedFinalPartialProducts[3*i+1]),
                .inputC(shiftedFinalPartialProducts[3*i+2]),
                .sum(stage1[2*i]),
                .carry(stage1[2*i+1])
            );
        end
    endgenerate

    generate
        for(i = 0; i<((WIDTH/2)%3); i = i + 1) begin : stage1Special
            assign stage1[2 * ((WIDTH/2)/3) + i] = shiftedFinalPartialProducts[i+3 * ((WIDTH/2)/3)];
        end
    endgenerate

    // 11 -> 8
    wire [63:0] stage2[7:0];
    generate
        for(i = 0; i<(11/3); i = i + 1) begin : stage2Loop
            carrysave3to2 stage2CarrySave(
                .inputA(stage1[3*i]),
                .inputB(stage1[3*i+1]),
                .inputC(stage1[3*i+2]),
                .sum(stage2[2*i]),
                .carry(stage2[2*i+1])
            );
        end
    endgenerate

    generate
        for(i = 0; i<(11%3); i = i + 1) begin : stage2Special
            assign stage2[2 * (11/3) + i] = stage1[i+3 * (11/3)];
        end
    endgenerate

    // 8 -> 6
    wire [63:0] stage3[5:0];
    generate
        for(i = 0; i<(8/3); i = i + 1) begin : stage3Loop
            carrysave3to2 stage3CarrySave(
                .inputA(stage2[3*i]),
                .inputB(stage2[3*i+1]),
                .inputC(stage2[3*i+2]),
                .sum(stage3[2*i]),
                .carry(stage3[2*i+1])
            );
        end
    endgenerate

    generate
        for(i = 0; i<(8%3); i = i + 1) begin : stage3Special
            assign stage3[2 * (8/3) + i] = stage2[i+3 * (8/3)];
        end
    endgenerate

    // 6 -> 4
    wire [63:0] stage4[3:0];
    generate
        for(i = 0; i<(6/3); i = i + 1) begin : stage4Loop
            carrysave3to2 stage4CarrySave(
                .inputA(stage3[3*i]),
                .inputB(stage3[3*i+1]),
                .inputC(stage3[3*i+2]),
                .sum(stage4[2*i]),
                .carry(stage4[2*i+1])
            );
        end
    endgenerate

    generate
        for(i = 0; i<(6%3); i = i + 1) begin : stage4Special
            assign stage4[2 * (6/3) + i] = stage3[i+3 * (6/3)];
        end
    endgenerate


    // 4 -> 3
    wire [63:0] stage5[2:0];
    generate
        for(i = 0; i<(4/3); i = i + 1) begin : stage5Loop
            carrysave3to2 stage5CarrySave(
                .inputA(stage4[3*i]),
                .inputB(stage4[3*i+1]),
                .inputC(stage4[3*i+2]),
                .sum(stage5[2*i]),
                .carry(stage5[2*i+1])
            );
        end
    endgenerate

    generate
        for(i = 0; i<(4%3); i = i + 1) begin : stage5Special
            assign stage5[2 * (4/3) + i] = stage4[i+3 * (4/3)];
        end
    endgenerate

    // 3 -> 2
    wire [63:0] stage6[1:0];
    generate
        for(i = 0; i<(3/3); i = i + 1) begin : stage6Loop
            carrysave3to2 stage6CarrySave(
                .inputA(stage5[3*i]),
                .inputB(stage5[3*i+1]),
                .inputC(stage5[3*i+2]),
                .sum(stage6[2*i]),
                .carry(stage6[2*i+1])
            );
        end
    endgenerate

    adder64 finalAdder(
        .data_operandA(stage6[0]),
        .data_operandB(stage6[1]),
        .data_result(data_result)
    );

endmodule

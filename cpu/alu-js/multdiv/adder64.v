module adder64(data_operandA, data_operandB, data_result);
        
    input [63:0] data_operandA, data_operandB;
    output [63:0] data_result;
    wire [7:0] p, g, carry;

    assign carry[0] = 1'b0;

    genvar i;
    generate
        for (i=0; i < 8; i = i+1 ) begin : lookAheadLoop
            look_ahead_8bit bitAdder(
                .data_operandA(data_operandA[(8*i)+7:(8*i)]),
                .data_operandB(data_operandB[(8*i)+7:(8*i)]),
                .Cin(carry[i]),
                .result(data_result[(8*i)+7:(8*i)]),
                .propagate(p[i]),
                .gen(g[i]),
                .lastCarries());
        end
    endgenerate

    look_ahead_8bit_abstract carryLookAhead(
        .p(p[7:0]),
        .g(g[7:0]),
        .Cin(carry[0]),
        .carry(carry[7:1])
    );
endmodule
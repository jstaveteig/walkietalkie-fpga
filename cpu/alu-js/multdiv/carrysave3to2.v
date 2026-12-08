module carrysave3to2 #(
    parameter WIDTH = 64
)(
    input  [WIDTH-1:0] inputA,
    input  [WIDTH-1:0] inputB,
    input  [WIDTH-1:0] inputC,

    output [WIDTH-1:0] sum,
    output [WIDTH-1:0] carry
);

    wire [WIDTH-1:0] rawCarry;
    genvar i;
    generate
        for(i=0;i<WIDTH; i = i + 1) begin: mainFullAdderLoop
            fullAdder mainFullAdder(inputA[i], inputB[i], inputC[i], sum[i], rawCarry[i]); 
        end

    endgenerate

    // logical left shift
    assign carry[0] = 1'b0;
    assign carry[WIDTH-1:1] = rawCarry[WIDTH-2:0];

endmodule

module reg32bit #(
    parameter WIDTH = 32
)(
    input [WIDTH-1:0] d,
    input clk,clr,en,

    output [WIDTH-1:0] q
);
    genvar i;
    generate
        for(i = 0; i< WIDTH; i = i + 1) begin : mainRegLoop
            dffe_ref registerMain (
                    .d(d[i]),
                    .q(q[i]),
                    .clk(clk),
                    .clr(clr),
                    .en(en)
            );
        end
    endgenerate
endmodule
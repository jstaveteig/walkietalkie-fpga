module triStateBuffer(
    input [31:0] in,
    input enable,
    output [31:0] out);

    assign out = enable ? in : {32{1'bz}};
endmodule
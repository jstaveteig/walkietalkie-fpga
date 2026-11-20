module mux2to1_32(input0, input1, selectBit, outBit);

    input [31:0] input1, input0;
    input selectBit;
    output [31:0] outBit;

    assign outBit = selectBit ? input1 : input0;

endmodule
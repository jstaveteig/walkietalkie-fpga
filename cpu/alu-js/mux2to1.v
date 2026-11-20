module mux2to1(input0, input1, selectBit, outBit);

    input input1, input0, selectBit;
    output outBit;

    assign outBit = selectBit ? input1 : input0;

endmodule
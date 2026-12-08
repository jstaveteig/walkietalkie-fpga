module decoder32(
    input [4:0] index, 
    output [31:0] oneHot);

    wire [31:0] starting;
    assign starting = 32'd1;
    assign oneHot = starting << index;

endmodule
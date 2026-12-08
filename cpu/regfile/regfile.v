module regfile (
	clock,
	ctrl_writeEnable, ctrl_reset, ctrl_writeReg,
	ctrl_readRegA, ctrl_readRegB, data_writeReg,
	data_readRegA, data_readRegB
);

	input clock, ctrl_writeEnable, ctrl_reset;
	input [4:0] ctrl_writeReg, ctrl_readRegA, ctrl_readRegB;
	input [31:0] data_writeReg;

	output [31:0] data_readRegA, data_readRegB;

	wire [31:0] regOut[31:0];
	wire [31:0] decodedReg[2:0];
	wire [31:0] regSelectedOut[1:0];
	wire [31:0] writeEnabled;

	assign regOut[0] = 32'd0;

	assign data_readRegA = regSelectedOut[0];
	assign data_readRegB = regSelectedOut[1];

	decoder32 ADecoder(
		.index(ctrl_readRegA),
		.oneHot(decodedReg[0])
	);

	decoder32 BDecoder(
		.index(ctrl_readRegB),
		.oneHot(decodedReg[1])
	);

	decoder32 writeDecoder(
		.index(ctrl_writeReg),
		.oneHot(decodedReg[2])
	);
	genvar i,j;
	generate
		for(i=1; i<32; i = i + 1) begin : mainRegLoop
			and andGateForWrite(writeEnabled[i], ctrl_writeEnable, decodedReg[2][i]);
			reg32bit mainRegLoopReg(
				.clk(clock),
				.clr(ctrl_reset),
				.d(data_writeReg),
				.en(writeEnabled[i]),
				.q(regOut[i])
			);
		end
	endgenerate

	generate
		for(i=0; i<2; i = i + 1) begin : mainTriStateBufferLoopOut
			for(j=0; j<32; j = j + 1) begin : mainTriStateBufferLoopIn
				triStateBuffer mainTriStateBuffer(
					.in(regOut[j]),
					.out(regSelectedOut[i]),
					.enable(decodedReg[i][j])
				);
			end
		end
	endgenerate


endmodule

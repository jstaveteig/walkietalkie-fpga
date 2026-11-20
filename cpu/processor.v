/**
 * READ THIS DESCRIPTION!
 *
 * This is your processor module that will contain the bulk of your code submission. You are to implement
 * a 5-stage pipelined processor in this module, accounting for hazards and implementing bypasses as
 * necessary.
 *
 * Ultimately, your processor will be tested by a master skeleton, so the
 * testbench can see which controls signal you active when. Therefore, there needs to be a way to
 * "inject" imem, dmem, and regfile interfaces from some external controller module. The skeleton
 * file, Wrapper.v, acts as a small wrapper around your processor for this purpose. Refer to Wrapper.v
 * for more details.
 *
 * As a result, this module will NOT contain the RegFile nor the memory modules. Study the inputs 
 * very carefully - the RegFile-related I/Os are merely signals to be sent to the RegFile instantiated
 * in your Wrapper module. This is the same for your memory elements. 
 *
 *
 */

 // todo: writeback and fix naming convention and branch and stall
module processor(
    // Control signals
    clock,                          // I: The master clock
    reset,                          // I: A reset signal

    // Imem
    address_imem,                   // O: The address of the data to get from imem
    q_imem,                         // I: The data from imem

    // Dmem
    address_dmem,                   // O: The address of the data to get or put from/to dmem
    data,                           // O: The data to write to dmem
    wren,                           // O: Write enable for dmem
    q_dmem,                         // I: The data from dmem

    // Regfile
    ctrl_writeEnable,               // O: Write enable for RegFile
    ctrl_writeReg,                  // O: Register to write to in RegFile
    ctrl_readRegA,                  // O: Register to read from port A of RegFile
    ctrl_readRegB,                  // O: Register to read from port B of RegFile
    data_writeReg,                  // O: Data to write to for RegFile
    data_readRegA,                  // I: Data from port A of RegFile
    data_readRegB                   // I: Data from port B of RegFile
	 
	);

	// Control signals
	input clock, reset;
	
	// Imem
    output [31:0] address_imem;
	input [31:0] q_imem;

	// Dmem
	output [31:0] address_dmem, data;
	output wren;
	input [31:0] q_dmem;

	// Regfile
	output ctrl_writeEnable;
	output [4:0] ctrl_writeReg, ctrl_readRegA, ctrl_readRegB;
	output [31:0] data_writeReg;
	input [31:0] data_readRegA, data_readRegB;

	/* YOUR CODE STARTS HERE */
	
    // stage 1 - fetch PC
    wire X_branchTaken;
    wire X_multdivStall;
    wire D_loadUseStall;
    wire X_flush;
    wire [31:0] pc_out;

    add_sub pc_adder(
        .data_operandA(address_imem),
        .data_operandB(32'd1),
        .ctrl_ALUopcode(5'b00000),
        .data_result(pc_out)
    );
    wire [31:0] PC_outLatch;
    genvar i;
    generate 
        for (i = 0; i < 32; i = i+1 ) begin : PCREGLOOP
            dffe_ref PC_NEXT_LATCH(.q(PC_outLatch[i]), .d(X_nextPC[i]), .clk(~clock), .en(~(X_multdivStall | D_loadUseStall)), .clr(reset));
        end
    endgenerate
    assign address_imem = PC_outLatch;
    // make some kind of mux for jump later?

    wire [31:0] PC_insLatch;
    generate 
        for (i = 0; i < 32; i = i+1 ) begin : PCINSLOOP
            dffe_ref PC_NEXT_LATCH(.q(PC_insLatch[i]), .d(X_flush ? 1'b0 : q_imem[i]), .clk(~clock), .en(~(X_multdivStall | D_loadUseStall)), .clr(reset));
        end
    endgenerate


    wire [31:0] PC_outNextLatch;
    generate 
        for (i = 0; i < 32; i = i+1 ) begin : PCOUTLOOP
            dffe_ref PC_OUT_LATCH(.q(PC_outNextLatch[i]), .d(pc_out[i]), .clk(~clock), .en(~(X_multdivStall | D_loadUseStall)), .clr(reset));
        end
    endgenerate

    // stage 2 - decode DX

    wire [4:0] DX_aSel, DX_bSel;
    assign DX_aSel = (PC_insLatch[31:27] == 5'b10110) ? 5'b11110 : PC_insLatch[21:17]; // a is rs
    assign DX_bSel = ((PC_insLatch[31:27] == 5'b00111) |
                    (PC_insLatch[31:27] == 5'b00010) |
                    (PC_insLatch[31:27] == 5'b00110)) |
                    (PC_insLatch[31:27] == 5'b00100)
                    ? PC_insLatch[26:22] : PC_insLatch[16:12];
    wire [31:0] DX_insLatch;
    wire D_usesA, D_usesB;
    assign D_usesA = (PC_insLatch[31:27] == 5'b00000) |
                     (PC_insLatch[31:27] == 5'b00101) |
                     (PC_insLatch[31:27] == 5'b00111) |
                     (PC_insLatch[31:27] == 5'b01000) |
                     (PC_insLatch[31:27] == 5'b00010) |
                     (PC_insLatch[31:27] == 5'b00110) |
                     (PC_insLatch[31:27] == 5'b10110);

    assign D_usesB = ((PC_insLatch[31:27] == 5'b00000) &
                      (PC_insLatch[6:2] != 5'b00100) &
                      (PC_insLatch[6:2] != 5'b00101)) |
                     (PC_insLatch[31:27] == 5'b00010) |
                     (PC_insLatch[31:27] == 5'b00110) |
                     (PC_insLatch[31:27] == 5'b00100);

    assign D_loadUseStall = (DX_insLatch[31:27] == 5'b01000) &
                            (DX_insLatch[26:22] != 5'b00000) &
                            ((D_usesA & (DX_insLatch[26:22] == DX_aSel)) |
                             (D_usesB & (DX_insLatch[26:22] == DX_bSel)));

    generate 
        for (i = 0; i < 32; i = i+1 ) begin : DXINSLOOP
            dffe_ref DX_NEXT_LATCH(.q(DX_insLatch[i]), .d((X_flush | D_loadUseStall) ? 1'b0 : PC_insLatch[i]), .clk(~clock), .en(~X_multdivStall), .clr(reset));
        end
    endgenerate
    wire [31:0] DX_aOut, DX_bOut;
    assign ctrl_readRegA = DX_aSel;
    assign ctrl_readRegB = DX_bSel;
    generate 
        for (i = 0; i < 32; i = i+1 ) begin : DXALOOP
            dffe_ref DXA_LATCH(.q(DX_aOut[i]), .d(data_readRegA[i]), .clk(~clock), .en(~X_multdivStall), .clr(reset));
        end
    endgenerate

    generate 
        for (i = 0; i < 32; i = i+1 ) begin : DXBLOOP
            dffe_ref DXB_LATCH(.q(DX_bOut[i]), .d(data_readRegB[i]), .clk(~clock), .en(~X_multdivStall), .clr(reset));
        end
    endgenerate

    wire [31:0] DX_outLatch;
    generate 
        for (i = 0; i < 32; i = i+1 ) begin : DXPCOUTLOOP
            dffe_ref DX_OUTLATCH(.q(DX_outLatch[i]), .d(PC_outNextLatch[i]), .clk(~clock), .en(~X_multdivStall), .clr(reset));
        end
    endgenerate


    // stage 3 - execute XM

    wire [4:0] X_aSel, X_bSel;
    wire [31:0] X_aForwarded, X_bForwarded;
    assign X_aSel = (DX_insLatch[31:27] == 5'b10110) ? 5'b11110 : DX_insLatch[21:17];
    assign X_bSel = ((DX_insLatch[31:27] == 5'b00111) |
                    (DX_insLatch[31:27] == 5'b00010) |
                    (DX_insLatch[31:27] == 5'b00110) |
                    (DX_insLatch[31:27] == 5'b00100))
                    ? DX_insLatch[26:22] : DX_insLatch[16:12];

    wire [31:0] XM_insLatch;
    generate 
        for (i = 0; i < 32; i = i+1 ) begin : XMINSLOOP
            dffe_ref PC_NEXT_LATCH(.q(XM_insLatch[i]), .d(X_multdivStall ? 1'b0 : DX_insLatch[i]), .clk(~clock), .en(1'b1), .clr(reset));
        end
    endgenerate

    // mux dataopB
    wire [31:0] X_aluInB;
    wire [4:0] X_shamt;
    wire [4:0] X_aluopChoice0, X_aluopChoice1, X_aluopChoice2, X_aluopChoice3;
    wire [31:0] XM_aluOut;
    wire XM_ine;
    wire XM_ilt;
    wire X_immediateChooser;
    wire X_aluopChooser;
    wire X_forceChooser;
    wire X_subtractionChooser;
    wire X_of, X_ofOut;
    wire [4:0] X_aluop;
    wire [31:0] XM_aluResult;
    assign X_immediateChooser = ~DX_insLatch[31] &
        ((~DX_insLatch[30] & DX_insLatch[29] & DX_insLatch[27]) |
        (DX_insLatch[30] & ~DX_insLatch[29] &
        ~DX_insLatch[28] & ~DX_insLatch[27]));
    assign X_aluopChoice0 = DX_insLatch[6:2];
    assign X_forceChooser = ~DX_insLatch[31] & ((~DX_insLatch[30] &
        ((DX_insLatch[28] & ~DX_insLatch[27]) |
         (DX_insLatch[29] &  DX_insLatch[27]))) | (DX_insLatch[30] & ~DX_insLatch[29] &
      ~DX_insLatch[28] & ~DX_insLatch[27]));
    assign X_subtractionChooser = DX_insLatch[28] & ~DX_insLatch[27];
    assign X_aluopChoice1 = X_subtractionChooser ? X_aluopChoice3 : X_aluopChoice2;
    assign X_aluopChoice2 = 5'b00000;
    assign X_aluopChoice3 = 5'b00001;
    assign X_aluop = X_forceChooser ? X_aluopChoice1 : X_aluopChoice0;
    assign X_shamt = DX_insLatch[11:7];
    assign X_aluInB = X_immediateChooser ? {DX_insLatch[16] ? 15'b111111111111111 : 15'd0, DX_insLatch[16:0]} : X_bForwarded;

    alu processorAlu(.data_operandA(X_aForwarded), .data_operandB(X_aluInB), .ctrl_ALUopcode(X_aluop),
    .ctrl_shiftamt(X_shamt), .data_result(XM_aluResult), .isNotEqual(XM_ine),
    .isLessThan(XM_ilt), .overflow(X_of));

    // branches
    wire X_jumpTaken;
    assign X_jumpTaken = DX_insLatch[31:27] == 5'b00001 || DX_insLatch[31:27] == 5'b00100 || DX_insLatch[31:27] == 5'b00011;
    wire [31:0] X_branchResult;
    add_sub branch_adder(
        .data_operandA(DX_outLatch),
        .data_operandB({{15{DX_insLatch[16]}}, DX_insLatch[16:0]}),
        .ctrl_ALUopcode(5'b00000),
        .data_result(X_branchResult)
    );

    assign X_branchTaken =
        ((DX_insLatch[31:27] == 5'b00010) & XM_ine) |
        ((DX_insLatch[31:27] == 5'b00110) & XM_ine & ~XM_ilt);

    wire X_bexTaken;
    assign X_bexTaken = ((DX_insLatch[31:27] == 5'b10110) & ~(X_aForwarded == 32'b0));

    wire [31:0] X_nextPC;
    wire X_jrOrj;
    assign X_jrOrj = DX_insLatch[29] ? 1'b1 : 1'b0;

    assign X_nextPC = X_bexTaken ? {5'b0, DX_insLatch[26:0]} : X_jumpTaken ? (X_jrOrj ? X_bForwarded : {5'b0, DX_insLatch[26:0]}) :
                    X_branchTaken ? X_branchResult : pc_out;

    assign X_flush = X_branchTaken | X_jumpTaken | X_bexTaken;
    wire [31:0] X_setxHolder;
    assign X_setxHolder = {5'b0, DX_insLatch[26:0]};

    // hell
    wire X_isMult, X_isDiv;
    wire X_multStart, X_divStart;
    wire [31:0] X_multdivResult;
    wire X_multdivException, X_multdivReady;

    assign X_isMult = (DX_insLatch[31:27] == 5'b00000) &
                    (DX_insLatch[6:2] == 5'b00110);

    assign X_isDiv = (DX_insLatch[31:27] == 5'b00000) &
                    (DX_insLatch[6:2] == 5'b00111);

    wire X_multdivStarted;
    dffe_ref X_MULTDIVSTARTED(.q(X_multdivStarted), .d(X_multdivStall), .clk(~clock), .en(1'b1), .clr(reset));

    assign X_multdivStall = (X_isMult | X_isDiv) & ~(X_multdivReady & X_multdivStarted);

    assign X_multStart = X_isMult & ~reset & ~X_multdivStarted;
    assign X_divStart = X_isDiv & ~reset & ~X_multdivStarted;

    multdiv processorMultdiv(
        .data_operandA(X_aForwarded),
        .data_operandB(X_bForwarded),
        .ctrl_MULT(X_multStart),
        .ctrl_DIV(X_divStart),
        .clock(clock),
        .data_result(X_multdivResult),
        .data_exception(X_multdivException),
        .data_resultRDY(X_multdivReady)
    );

    dffe_ref XM_OF_LATCH(.q(X_ofOut), .d(~X_multdivStall & (X_multdivStarted & ((X_isMult | X_isDiv) & X_multdivReady & X_multdivException) | ((X_of) & ((DX_insLatch[31:27] == 5'b00101) | ((DX_insLatch[31:27] == 5'b00000) & (DX_insLatch[6:3] == 4'b0000)))))), .clk(~clock), .en(1'b1), .clr(reset));
    generate 
        for (i = 0; i < 32; i = i+1 ) begin : XMALULOOP
            dffe_ref XM_ALU_NEXT_LATCH(.q(XM_aluOut[i]), .d(X_isMult | X_isDiv ? X_multdivResult[i] : DX_insLatch[31:27] == 5'b10101 ? X_setxHolder[i] : DX_insLatch[31:27] == 5'b00011 ? DX_outLatch[i] : XM_aluResult[i]), .clk(~clock), .en(1'b1), .clr(reset));
        end
    endgenerate

    wire [31:0] XM_regBOut;
    generate 
        for (i = 0; i < 32; i = i+1 ) begin : XMBOUT
            dffe_ref XM_BOUT_LATCH(.q(XM_regBOut[i]), .d(X_bForwarded[i]), .clk(~clock), .en(1'b1), .clr(reset));
        end
    endgenerate

    // stage 4 - memory MW


    wire M_writeQuestion;
    wire [4:0] M_writeReg;
    assign M_writeReg = X_ofOut ? (5'b11110) : (XM_insLatch[31:27] == 5'b10101) ? 5'b11110 : (XM_insLatch[31:27] == 5'b00011) ? 5'b11111 : XM_insLatch[26:22];
    assign M_writeQuestion = (XM_insLatch[31:27] == 5'b00000) |
                            (XM_insLatch[31:27] == 5'b00101) |
                            (XM_insLatch[31:27] == 5'b01000) |
                            (XM_insLatch[31:27] == 5'b00011) |
                            (XM_insLatch[31:27] == 5'b10101);

    wire [31:0] M_exceptionValue;
    wire [31:0] M_writeValue;
    assign M_exceptionValue[2] = ~XM_insLatch[27] & XM_insLatch[4];

    assign M_exceptionValue[1] = XM_insLatch[27] |
                                (~XM_insLatch[4] & XM_insLatch[2]);

    assign M_exceptionValue[0] = ~XM_insLatch[27] &
                                (~XM_insLatch[4] | XM_insLatch[2]);

    assign M_exceptionValue[31:3] = 29'b0;
    assign M_writeValue = X_ofOut ? M_exceptionValue : XM_aluOut;

    wire M_bypassA;
    assign M_bypassA = M_writeQuestion &
                       (M_writeReg != 5'b00000) &
                       (M_writeReg == X_aSel) &
                       (XM_insLatch[31:27] != 5'b01000);

    wire M_bypassB;
    assign M_bypassB = M_writeQuestion &
                       (M_writeReg != 5'b00000) &
                       (M_writeReg == X_bSel) &
                       (XM_insLatch[31:27] != 5'b01000);

    wire W_bypassA, W_bypassB;
    assign W_bypassA = ctrl_writeEnable &
                       (ctrl_writeReg != 5'b00000) &
                       (ctrl_writeReg == X_aSel);

    assign W_bypassB = ctrl_writeEnable &
                       (ctrl_writeReg != 5'b00000) &
                       (ctrl_writeReg == X_bSel);

    assign X_aForwarded = M_bypassA ? M_writeValue :
                          W_bypassA ? data_writeReg : DX_aOut;

    assign X_bForwarded = M_bypassB ? M_writeValue :
                          W_bypassB ? data_writeReg : DX_bOut;

    // TODO : optimize what we carry through maybe
    assign wren = ~XM_insLatch[31] & ~XM_insLatch[30] & XM_insLatch[29] & XM_insLatch[28] & XM_insLatch[27];
    assign address_dmem = XM_aluOut;
    wire M_storeBypass;
    assign M_storeBypass = (XM_insLatch[31:27] == 5'b00111) &
                           ctrl_writeEnable &
                           (ctrl_writeReg != 5'b00000) &
                           (ctrl_writeReg == XM_insLatch[26:22]);
    assign data = M_storeBypass ? data_writeReg : XM_regBOut;

    wire [31:0] M_memory;
    wire [31:0] MW_memOut;

    assign M_memory = q_dmem;
    generate 
        for (i = 0; i < 32; i = i+1 ) begin : MWRESULTOUT
            dffe_ref MW_memResult(.q(MW_memOut[i]), .d(M_memory[i]), .clk(~clock), .en(1'b1), .clr(reset));
        end
    endgenerate

    wire [31:0] MW_insLatch;
    generate 
        for (i = 0; i < 32; i = i+1 ) begin : MWINSLOOP
            dffe_ref PC_NEXT_LATCH(.q(MW_insLatch[i]), .d(XM_insLatch[i]), .clk(~clock), .en(1'b1), .clr(reset));
        end
    endgenerate
    wire [31:0] MW_aluOut;
    generate 
        for (i = 0; i < 32; i = i+1 ) begin : MWALULOOP
            dffe_ref XM_ALU_NEXT_LATCH(.q(MW_aluOut[i]), .d(XM_aluOut[i]), .clk(~clock), .en(1'b1), .clr(reset));
        end
    endgenerate
    wire MW_ofOut;
    dffe_ref MW_OF_LATCH(.q(MW_ofOut), .d(X_ofOut), .clk(~clock), .en(1'b1), .clr(reset));


    // do memory later


    // stage 5 - writeback

    wire [31:0] M_overflowOutput;
    assign M_overflowOutput[2] = ~MW_insLatch[27] & MW_insLatch[4];

    assign M_overflowOutput[1] = MW_insLatch[27] |
                                (~MW_insLatch[4] & MW_insLatch[2]);

    assign M_overflowOutput[0] = ~MW_insLatch[27] &
                                (~MW_insLatch[4] | MW_insLatch[2]);

    assign M_overflowOutput[31:3] = 29'b0;
    assign ctrl_writeEnable = (~MW_insLatch[31] & ~MW_insLatch[29] & ~MW_insLatch[28] & ~MW_insLatch[27]) | (~MW_insLatch[30] & MW_insLatch[29] & ~MW_insLatch[28] & MW_insLatch[27]) | ( ~MW_insLatch[31] & ~MW_insLatch[30] & ~MW_insLatch[29] & MW_insLatch[28] & MW_insLatch[27] );
    assign ctrl_writeReg = MW_ofOut | (MW_insLatch[31:27] == 5'b10101)  ? 5'b11110 : (MW_insLatch[31:27] == 5'b00011) ? 5'b11111 : MW_insLatch[26:22];
    assign data_writeReg = MW_ofOut ? M_overflowOutput :
                        (MW_insLatch[31:27] == 5'b01000)
                        ? MW_memOut : MW_aluOut;


	/* END CODE */

endmodule

module alu(data_operandA, data_operandB, ctrl_ALUopcode, ctrl_shiftamt, data_result, isNotEqual, isLessThan, overflow);
        
    input [31:0] data_operandA, data_operandB;
    input [4:0] ctrl_ALUopcode, ctrl_shiftamt;

    output [31:0] data_result;
    output isNotEqual, isLessThan, overflow;

    wire [31:0] outputType [31:0];


    aluor or0(data_operandA, data_operandB, outputType[3]);
    aluand and0(data_operandA, data_operandB, outputType[2]);

    barrelShifter barrelShifter0(data_operandA, ctrl_ALUopcode, ctrl_shiftamt, outputType[4]);
    add_sub add_sub0(data_operandA, data_operandB, ctrl_ALUopcode, outputType[0], overflow, isNotEqual, isLessThan);

    mux_32_32 main_decoder( ctrl_ALUopcode, outputType[0], outputType[4], outputType[3], outputType[2], data_result );

endmodule
In the fetch stage, the PC selects the next instruction from the instruction memory. The processor also saves the PC plus one for a branch target or a return address.

In the decode stage, the instruction selects the source registers from the register file. The processor then saves the operands and the instruction for the execute stage. A load dependency holds the PC and the decode stage for one cycle and sends a bubble into the execute stage.

In the execute stage, the ALU performs the operation or calculates the memory address. The bypass logic selects a newer operand from the XM or MW stage when needed, with the XM stage taking priority. A taken branch or jump selects the next PC and clears the two younger instructions. A multiply or divide instruction uses the multdiv unit and holds the earlier stages until the result is ready.

In the memory stage, a load reads the data memory and a store writes the data memory. A store can also receive its data directly from the writeback stage to avoid an extra stall.

In the writeback stage, the processor writes the result to the destination register. A jal instruction writes the return address to register 31. A setx instruction or an exception writes the status value to register 30. The register file keeps register zero at zero. The bypass logic forwards a result only when the destination register is nonzero. The pipeline registers update on the falling clock edge.

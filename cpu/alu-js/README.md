# ALU
## Name

Jacob Staveteig

## Description of Design

The alu is a two level carry look ahead adder which is implemented under add_sub.v and we use the opcode in order to determine whether or not we need to subtract or not. There are 4 8 bit look ahead adders that feed into a 4 bit look ahead adder.

Additionally we implement the XOR needed for propagation in ALUxor.v and we also implement the look ahead layers in look_ahead_4bit.v and look_ahead_8bit.v.

We find overflow by XORing the carry into the 31st bit and the carry out of the 31st bit which indicates whether or not an overflow occurred. We find not equal by doing a two layer or gate which checks if any bit is 1.

We check less than or via XORing the overflow and the 31st bit. Since the overflow indicates that the 31st bit is the wrong sign this makes it so that if the result has overflowed and is positive we count it as negative.

The bitwise AND and OR are implemented via individual gates for each bit in add.v and or.v

The barrel shifter shifts bits in stages so 1,2,4,8,16 SLL fills it with zeroes, whereas SRA fills it with the original sign bit

To decode the opcode we use a set of nested 2to1 muxes in mux_32_32 which selects the operation result we output, if the opcode is not selected it defaults to the result 0.

## Bugs

N/A
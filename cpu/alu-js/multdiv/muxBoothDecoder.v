module muxBoothDecoder #(
    parameter WIDTH = 32
)( 
    
    input [2:0] inputCode,
    input [WIDTH-1:0] inputA,
    output [WIDTH+1:0] outputPP
);
    wire AOutput, ZeroOutput, NAOutput, TwoAOutput, NTwoAOutput;
    wire [WIDTH+1:0] rawA, rawA2, Aformatted, interSubA0, interSubA1;


    wire a,b,c;
    assign a = inputCode[0];
    assign b = inputCode[1];
    assign c = inputCode[2];
    wire na,nb,nc;
    not(na, inputCode[0]);
    not(nb, inputCode[1]);
    not(nc, inputCode[2]);

    wire a1,a2;
    and A1and(a1,nc,nb,a);
    and A2and(a2,nc,b,na);
    or A3(AOutput,a1,a2);

    wire zero1,zero2;
    and Zero1and(zero1,nc,nb,na);
    and Zero2and(zero2,a,b,c);
    or Zero3(ZeroOutput,zero1,zero2);

    and TwoA1(TwoAOutput,nc,b,a);

    and NTwoA1(NTwoAOutput, c,nb,na);

    wire na1,na2;
    and NA1and(na1,c,nb,a);
    and NA2and(na2,c,b,na);
    or NA3(NAOutput,na1,na2);

    wire useTwoA, useNeg;
    or whichAUse(useTwoA, TwoAOutput, NTwoAOutput);
    or negative(useNeg, NAOutput, NTwoAOutput);

    wire magnitudeEnable;
    or(magnitudeEnable, AOutput, NAOutput, useTwoA);

    assign rawA = {{2{inputA[WIDTH-1]}}, inputA};
    assign rawA2 = rawA << 1;
    assign Aformatted = useTwoA ? rawA2 : rawA;


    assign interSubA0 = Aformatted ^ {(WIDTH+2){useNeg}};

    // Use the ALU adder in 32-bit sections, keeping the extra Booth bits.
    localparam ADDER_COUNT = (WIDTH+33)/32;
    wire [(32*ADDER_COUNT)-1:0] interSubAExtended, interSubResult;
    wire [ADDER_COUNT:0] interSubCarry;
    assign interSubAExtended = {{((32*ADDER_COUNT)-(WIDTH+2)){1'b0}}, interSubA0};
    assign interSubCarry[0] = useNeg;

    genvar i;
    generate
        for(i = 0; i<ADDER_COUNT; i = i + 1) begin : interSubLoop
            add_sub interSubAdder(
                .data_operandA(interSubAExtended[(32*i)+31:(32*i)]),
                .data_operandB({31'b0, interSubCarry[i]}),
                .ctrl_ALUopcode(5'b00000),
                .data_result(interSubResult[(32*i)+31:(32*i)]),
                .overflow(),
                .isNotEqual(),
                .isLessThan()
            );
            // Adding one carries out only when every input bit is one.
            assign interSubCarry[i+1] = interSubCarry[i] &
                (&interSubAExtended[(32*i)+31:(32*i)]);
        end
    endgenerate
    assign interSubA1 = interSubResult[WIDTH+1:0];

    assign outputPP = magnitudeEnable ? interSubA1 : {(WIDTH+2){1'b0}};




endmodule

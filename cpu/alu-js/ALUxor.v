module ALUxor(a, b, result);

    input a,b;
    output result;

    wire w1,w2,w3,w4;

    not notA(w1,a);
    not notB(w2,b);
    and notAandB(w3,w1,b);
    and notBandA(w4,w2,a);
    or finalOr(result,w4,w3);

endmodule
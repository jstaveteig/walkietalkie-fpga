module fullAdder(
    input a,b,cin,
    output s,cout
);



    xor xorCarry(s, a,b,cin);
    
    wire ab,bc,ac;
    and A1(ab,a,b);
    and A2(bc,cin,b);
    and A3(ac,a,cin);

    or(cout,ab,bc,ac);

endmodule
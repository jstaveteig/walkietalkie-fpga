module look_ahead_4bit(p, g, Cin, carry);
        
    input [3:0] p, g;
    input Cin;
    output [2:0] carry;

    wire c1;
    and andc1_0(c1, Cin, p[0]);

    wire [1:0] c2;
    and andc2_0(c2[0], g[0], p[1]);
    and andc2_1(c2[1], p[0], p[1], Cin);

    wire [2:0] c3;
    and andc3_0(c3[0], p[2], g[1]);
    and andc3_1(c3[1], p[2], p[1], g[0]);
    and andc3_2(c3[2], p[2], p[1], p[0], Cin);

    or C1or(carry[0], g[0], c1);
    or C2or(carry[1], g[1], c2[0], c2[1]);
    or C3or(carry[2], g[2], c3[0], c3[1], c3[2]);

endmodule

module look_ahead_8bit_abstract(p, g, Cin, carry);
        
    input [7:0] p, g;
    input Cin;
    output [6:0] carry;

    wire c1;
    and andc1_0(c1, Cin, p[0]);

    wire [1:0] c2;
    and andc2_0(c2[0], g[0], p[1]);
    and andc2_1(c2[1], p[0], p[1], Cin);

    wire [2:0] c3;
    and andc3_0(c3[0], p[2], g[1]);
    and andc3_1(c3[1], p[2], p[1], g[0]);
    and andc3_2(c3[2], p[2], p[1], p[0], Cin);

    wire [3:0] c4;
    and andc4_0(c4[0], p[3], g[2]);
    and andc4_1(c4[1], p[3], p[2], g[1]);
    and andc4_2(c4[2], p[3], p[2], p[1], g[0]);
    and andc4_3(c4[3], p[3], p[2], p[1], p[0], Cin);

    wire [4:0] c5;
    and andc5_0(c5[0], p[4], g[3]);
    and andc5_1(c5[1], p[4], p[3], g[2]);
    and andc5_2(c5[2], p[4], p[3], p[2], g[1]);
    and andc5_3(c5[3], p[4], p[3], p[2], p[1], g[0]);
    and andc5_4(c5[4], p[4], p[3], p[2], p[1], p[0], Cin);

    wire [5:0] c6;
    and andc6_0(c6[0], p[5], g[4]);
    and andc6_1(c6[1], p[5], p[4], g[3]);
    and andc6_2(c6[2], p[5], p[4], p[3], g[2]);
    and andc6_3(c6[3], p[5], p[4], p[3], p[2], g[1]);
    and andc6_4(c6[4], p[5], p[4], p[3], p[2], p[1], g[0]);
    and andc6_5(c6[5], p[5], p[4], p[3], p[2], p[1], p[0], Cin);

    wire [6:0] c7;
    and andc7_0(c7[0], p[6], g[5]);
    and andc7_1(c7[1], p[6], p[5], g[4]);
    and andc7_2(c7[2], p[6], p[5], p[4], g[3]);
    and andc7_3(c7[3], p[6], p[5], p[4], p[3], g[2]);
    and andc7_4(c7[4], p[6], p[5], p[4], p[3], p[2], g[1]);
    and andc7_5(c7[5], p[6], p[5], p[4], p[3], p[2], p[1], g[0]);
    and andc7_6(c7[6], p[6], p[5], p[4], p[3], p[2], p[1], p[0], Cin);

    or C1or(carry[0],
        g[0],
        c1
    );

    or C2or(carry[1],
        g[1],
        c2[0],
        c2[1]
    );

    or C3or(carry[2],
        g[2],
        c3[0],
        c3[1],
        c3[2]
    );

    or C4or(carry[3],
        g[3],
        c4[0],
        c4[1],
        c4[2],
        c4[3]
    );

    or C5or(carry[4],
        g[4],
        c5[0],
        c5[1],
        c5[2],
        c5[3],
        c5[4]
    );

    or C6or(carry[5],
        g[5],
        c6[0],
        c6[1],
        c6[2],
        c6[3],
        c6[4],
        c6[5]
    );

    or C7or(carry[6],
        g[6],
        c7[0],
        c7[1],
        c7[2],
        c7[3],
        c7[4],
        c7[5],
        c7[6]
    );

endmodule
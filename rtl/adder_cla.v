`default_nettype none
// 4-bit carry-lookahead block: every carry comes directly from g, p and c0.
module cla4 (
    input wire [3:0] a, b,
    input wire c0,
    output wire [3:0] sum,
    output wire c4
);
    wire [3:0] g, p;
    wire c1, c2, c3;
    wire t10;
    wire t21, t20;
    wire t32, t31, t30;
    wire t43, t42, t41, t40;

    // Generate and propagate for each bit.
    and (g[0], a[0], b[0]);
    and (g[1], a[1], b[1]);
    and (g[2], a[2], b[2]);
    and (g[3], a[3], b[3]);
    xor (p[0], a[0], b[0]);
    xor (p[1], a[1], b[1]);
    xor (p[2], a[2], b[2]);
    xor (p[3], a[3], b[3]);

    // c1 = g0 + p0 c0
    and (t10, p[0], c0);
    or  (c1, g[0], t10);
    // c2 = g1 + p1 g0 + p1 p0 c0
    and (t21, p[1], g[0]);
    and (t20, p[1], p[0], c0);
    or  (c2, g[1], t21, t20);
    // c3 = g2 + p2 g1 + p2 p1 g0 + p2 p1 p0 c0
    and (t32, p[2], g[1]);
    and (t31, p[2], p[1], g[0]);
    and (t30, p[2], p[1], p[0], c0);
    or  (c3, g[2], t32, t31, t30);
    // c4 = g3 + p3 g2 + p3 p2 g1 + p3 p2 p1 g0 + p3 p2 p1 p0 c0
    and (t43, p[3], g[2]);
    and (t42, p[3], p[2], g[1]);
    and (t41, p[3], p[2], p[1], g[0]);
    and (t40, p[3], p[2], p[1], p[0], c0);
    or  (c4, g[3], t43, t42, t41, t40);

    // Sum bits.
    xor (sum[0], p[0], c0);
    xor (sum[1], p[1], c1);
    xor (sum[2], p[2], c2);
    xor (sum[3], p[3], c3);
endmodule

// 8-bit adder made of two 4-bit CLA blocks. The carry ripples between blocks.
module adder_cla (
    input wire [7:0] a_i, b_i,
    output wire [8:0] sum_o
);
    wire c4;
    cla4 low  (.a(a_i[3:0]), .b(b_i[3:0]), .c0(1'b0), .sum(sum_o[3:0]), .c4(c4));
    cla4 high (.a(a_i[7:4]), .b(b_i[7:4]), .c0(c4),   .sum(sum_o[7:4]), .c4(sum_o[8]));
endmodule
`default_nettype wire

`default_nettype none
module full_adder (
    input wire a, b, carry_in,
    output wire sum, carry_out
);
    wire propagate = a ^ b;
    assign sum = propagate ^ carry_in;
    assign carry_out = (a & b) | (propagate & carry_in);
endmodule

module adder (
    input wire [7:0] a_i, b_i,
    output wire [8:0] sum_o
);
    wire [8:0] carry;
    assign carry[0] = 1'b0;
    assign sum_o[8] = carry[8];

    full_adder bit0 (a_i[0], b_i[0], carry[0], sum_o[0], carry[1]);
    full_adder bit1 (a_i[1], b_i[1], carry[1], sum_o[1], carry[2]);
    full_adder bit2 (a_i[2], b_i[2], carry[2], sum_o[2], carry[3]);
    full_adder bit3 (a_i[3], b_i[3], carry[3], sum_o[3], carry[4]);
    full_adder bit4 (a_i[4], b_i[4], carry[4], sum_o[4], carry[5]);
    full_adder bit5 (a_i[5], b_i[5], carry[5], sum_o[5], carry[6]);
    full_adder bit6 (a_i[6], b_i[6], carry[6], sum_o[6], carry[7]);
    full_adder bit7 (a_i[7], b_i[7], carry[7], sum_o[7], carry[8]);

    /* Alternative: replace the eight instances above with this generate loop.
    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin : adder_stage
            full_adder stage (a_i[i], b_i[i], carry[i], sum_o[i], carry[i+1]);
        end
    endgenerate
    */
endmodule
`default_nettype wire

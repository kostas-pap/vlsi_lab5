`default_nettype none
module adder_plus (
    input wire [7:0] a_i, b_i,
    output wire [8:0] sum_o
);
    // Zero-extend both operands so the ninth bit keeps the carry-out.
    assign sum_o = {1'b0, a_i} + {1'b0, b_i};
endmodule
`default_nettype wire

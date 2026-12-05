`default_nettype none
module adder_reg (
    input wire clk,
    input wire [7:0] a_i, b_i,
    output reg [8:0] sum_o
);
    // Register the operands, feed them to adder, then register its sum.
endmodule
`default_nettype wire

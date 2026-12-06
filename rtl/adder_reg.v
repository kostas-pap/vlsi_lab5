`default_nettype none
module adder_reg (
    input wire clk,
    input wire [7:0] a_i, b_i,
    output reg [8:0] sum_o
);
    // Input registers, combinational adder, output register.
    reg [7:0] a_q, b_q;
    wire [8:0] sum_d;

    adder core (.a_i(a_q), .b_i(b_q), .sum_o(sum_d));

    always @(posedge clk) begin
        a_q <= a_i;
        b_q <= b_i;
        sum_o <= sum_d;
    end
endmodule
`default_nettype wire

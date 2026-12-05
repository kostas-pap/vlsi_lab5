`timescale 1ps/1fs
module adder_reg_tb;
    reg clk = 0;
    reg [7:0] a = 0, b = 0;
    wire [8:0] sum;
    reg [8:0] previous_sum;
    reg output_valid = 0;
    integer a_index, b_index, checks = 0, period_ps = 500;
    adder_reg dut (.clk(clk), .a_i(a), .b_i(b), .sum_o(sum));

    `include "tb/simulation.vh"

    initial begin
        setup_simulation;
        $dumpvars(0, adder_reg_tb);
        forever #(period_ps / 2.0) clk = ~clk;
    end

    task check_previous;
        @(posedge clk);
        #(0.4 * period_ps);
        if (output_valid) begin
            if (sum !== previous_sum)
                $fatal(1, "adder check failed after %0d checks: sum=%0d expected=%0d",
                       checks, sum, previous_sum);
            checks = checks + 1;
        end
    endtask

    initial begin
        for (a_index = 0; a_index < 256; a_index = a_index + 1) begin
            for (b_index = 0; b_index < 256; b_index = b_index + 1) begin
                // The DUT accepts each pair on the rising edge after it is driven.
                @(negedge clk);
                a = a_index[7:0];
                b = b_index[7:0];
                check_previous;
                previous_sum = {1'b0, a} + {1'b0, b};
                output_valid = 1;
            end
        end
        // Hold the final pair for one extra clock so its result is checked.
        check_previous;
        $display("PASS adder_reg_tb checks=%0d", checks);
        $finish;
    end
endmodule

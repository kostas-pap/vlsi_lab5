`timescale 1ps/1fs
module adder_tb;
    reg [7:0] a = 0, b = 0;
    wire [8:0] sum;
    reg [8:0] expected;
    integer a_index, b_index, checks = 0, period_ps = 500;
    adder_plus dut (.a_i(a), .b_i(b), .sum_o(sum));

    `include "tb/simulation.vh"

    task check_pair;
        // Use an independent nine-bit addition to check the RTL or netlist.
        expected = {1'b0, a} + {1'b0, b};
        // Sample one simulator tick before the next input pair.
        #(period_ps - 0.001);
        if (sum !== expected)
            $fatal(1, "adder check failed after %0d checks: a=%0d b=%0d sum=%0d expected=%0d",
                   checks, a, b, sum, expected);
        checks = checks + 1;
        #0.001;
    endtask

    initial begin
        setup_simulation;
        $dumpvars(0, adder_tb);
        // Allow the annotated gates to settle after initialization.
        #(period_ps);
        for (a_index = 0; a_index < 256; a_index = a_index + 1) begin
            for (b_index = 0; b_index < 256; b_index = b_index + 1) begin
                a = a_index[7:0];
                b = b_index[7:0];
                check_pair;
            end
        end
        $display("PASS adder_tb checks=%0d", checks);
        $finish;
    end
endmodule

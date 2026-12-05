`timescale 1ps/1fs
module adder_tb;
    reg [7:0] a = 0, b = 0;
    wire [8:0] sum;
    reg [8:0] expected;
    integer draw, seed = 42, checks = 0, period_ps = 500;
    adder dut (.a_i(a), .b_i(b), .sum_o(sum));

    `include "tb/simulation.vh"

    task check_pair;
        expected = {1'b0, a} + {1'b0, b};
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
        #(period_ps);
        //Add the loop that drives a pair and calls check_pair.
        for (draw = 0; draw < 5000; draw = draw + 1) begin
            {a, b} = $random(seed);
            check_pair;
        end
        if (checks != 5000) $fatal(1, "Expected 5000 checks, got %0d", checks);
        $display("PASS adder_tb checks=%0d", checks);
        $finish;
    end
endmodule

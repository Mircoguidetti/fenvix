module t_u2(input clk, input a, b, output logic o); logic t; always_latch if (clk) t <= a; always_ff @(negedge clk) o <= t; endmodule

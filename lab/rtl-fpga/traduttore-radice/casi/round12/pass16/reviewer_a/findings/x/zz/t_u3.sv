module t_u3(input clk, input a, b, output logic o); logic t; always_latch if (!clk) t <= a; always_ff @(posedge clk) o <= t; endmodule

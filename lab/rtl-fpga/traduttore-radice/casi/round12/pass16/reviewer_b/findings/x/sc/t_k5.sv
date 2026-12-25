module t_k5(input clk, input [3:0] a, output logic [3:0] y); logic en = 1; always_latch if (en) y = a; always_ff @(posedge clk) en <= a[0]; endmodule

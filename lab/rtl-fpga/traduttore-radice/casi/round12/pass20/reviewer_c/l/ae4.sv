module t_ae4(input clk, input a, b, output logic [7:0] n = 0); logic q; always_ff @(posedge clk) q <= a; assert property (@(posedge clk) q == $past(a)) else n <= n + 1; endmodule

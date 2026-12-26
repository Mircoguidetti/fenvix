module t_assact4(input clk, input a, input [7:0] d, output logic [7:0] n = 0); logic [7:0] q; always_ff @(posedge clk) q <= d; assert property (@(posedge clk) a) else if (q[0]) n <= n + 1; endmodule

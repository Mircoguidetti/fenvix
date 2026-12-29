module t(input clk, input [3:0] a, output logic [3:0] n); wire w = ^a; always @(negedge clk iff w) n <= n + a; always @(posedge w iff clk) n[0] <= 1; endmodule

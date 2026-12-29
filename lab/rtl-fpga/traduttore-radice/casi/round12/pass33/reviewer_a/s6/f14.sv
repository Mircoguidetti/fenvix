module t(input clk, input [3:0] a, output logic [3:0] n, m); wire w = ^a; always @(negedge clk iff w) n <= n + a; always @(posedge clk iff !w or negedge a[0]) m <= n; endmodule

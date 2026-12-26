// us7 output arg partially selected at call
module t(input clk, input [7:0] a, output logic [7:0] g, h); task k(input [3:0] x, output [3:0] y); if (x[0]) y = x; endtask always_ff @(posedge clk) begin k(a[3:0], g[3:0]); k(a[7:4], g[7:4]); end logic [3:0] m; always_ff @(posedge clk) begin if (a[0]) m = a[3:0]; h[3:0] <= m; if (a[4]) m = a[7:4]; h[7:4] <= m; end endmodule

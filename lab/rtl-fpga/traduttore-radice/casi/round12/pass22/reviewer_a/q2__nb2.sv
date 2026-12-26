// nb2
module t(input clk, input [7:0] a, output logic [7:0] g, h); always_ff @(posedge clk) begin automatic logic [2:0] i = a[2:0]; g[i] <= a[7]; i = i + 1; g[i] <= a[6]; end always_ff @(posedge clk) begin h[a[2:0]] <= a[7]; h[3'(a[2:0] + 1)] <= a[6]; end endmodule

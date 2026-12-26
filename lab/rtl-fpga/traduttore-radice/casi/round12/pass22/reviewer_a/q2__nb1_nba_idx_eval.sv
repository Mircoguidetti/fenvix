// nb1 nba idx eval
module t(input clk, input [7:0] a, output logic [7:0] g, h); logic [2:0] i; always_ff @(posedge clk) begin for (int k = 0; k < 8; k++) g[k] <= a[7 - k]; h <= {a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]}; end endmodule

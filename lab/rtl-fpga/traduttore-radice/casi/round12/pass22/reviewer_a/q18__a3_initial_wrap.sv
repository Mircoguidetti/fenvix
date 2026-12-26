// a3 initial wrap
module t(input clk, input [7:0] a, output logic [7:0] g, h); initial begin g = 0; for (int i = 0; i < 4; i++) g[i + 6] = 1; h = 8'hc0; end always_ff @(posedge clk) if (a[0]) begin g <= a; h <= a; end endmodule

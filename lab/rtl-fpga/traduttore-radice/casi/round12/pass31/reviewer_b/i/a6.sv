module reg4(input clk, input [3:0] d, output logic [3:0] q); initial q = 4'h6; always_ff @(posedge clk) q <= q ^ d; endmodule
module a6(input clk, input [3:0] x, output [3:0] y); logic [3:0] w = 4'h9; reg4 u(.clk(clk), .d(x), .q(w)); assign y = w; endmodule

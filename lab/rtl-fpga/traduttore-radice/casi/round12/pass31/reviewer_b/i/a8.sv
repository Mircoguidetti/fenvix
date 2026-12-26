module reg4(input clk, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk) q <= q ^ d; endmodule
module mid(input clk, input [3:0] d, output logic [3:0] q); logic [3:0] w = 4'h5; reg4 u(.clk(clk), .d, .q(w)); assign q = w; endmodule
module a8(input clk, input [3:0] x, output [3:0] y); mid m(.clk, .d(x), .q(y)); endmodule

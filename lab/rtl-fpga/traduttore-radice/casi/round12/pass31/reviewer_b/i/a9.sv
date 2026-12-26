module reg4(input clk, input rst, input [3:0] d, output reg [3:0] q); always @(posedge clk) if (rst) q <= 4'h1; else q <= q + d; endmodule
module a9(input clk, input rst, input [3:0] x, output [3:0] y); reg [3:0] w = 4'h1; reg4 u(.clk(clk), .rst(rst), .d(x), .q(w)); assign y = w; endmodule

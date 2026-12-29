module s(input clk, output reg [3:0] q); initial q = 4'd3; always @(posedge clk) q <= q + 1; endmodule
module t(input clk, output [3:0] y, z); s u(clk, y); s v(.clk(clk), .q(z)); endmodule

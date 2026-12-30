module v1 (input [0:1] nclk, input a, b, output reg q); wire w = a & b; always @(posedge nclk[0]) q <= nclk[1] ? 1'b0 : w; endmodule
module v2 (input clk, rst, input a, b, output reg q); wire w = a & b; always @(posedge clk) q <= rst ? 1'b0 : w; endmodule
module v3 (input [1:0] clk, input a, b, output reg q, p); wire w = a & b; always @(posedge clk[0]) q <= w; always @(posedge clk[1]) p <= w; endmodule

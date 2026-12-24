module c(input clk, input [7:0] a, output reg [7:0] y); always @(posedge clk) y <= a; endmodule
module mon(input clk, input [7:0] a); reg [7:0] cnt; always @(posedge clk) cnt <= cnt + a; endmodule
module g04_bind(input clk, input [7:0] a, output [7:0] q); c u(clk, a, q); bind c mon m(.clk(clk), .a(y)); endmodule

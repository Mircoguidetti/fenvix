module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
wire g = clk & en; always @(posedge g) q <= q + a; assign w=g;
endmodule

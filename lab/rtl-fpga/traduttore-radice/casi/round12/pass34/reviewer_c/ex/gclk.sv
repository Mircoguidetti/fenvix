module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
reg l; always @* if (!clk) l = en; wire g = clk & l; always @(posedge g) q <= q + a; assign w=l;
endmodule

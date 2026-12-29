module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
always @* if (en) q = a; else if (b[0]) q = 0; assign w=q;
endmodule

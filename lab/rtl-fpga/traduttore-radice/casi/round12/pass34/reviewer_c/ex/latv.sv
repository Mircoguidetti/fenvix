module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
always @* if (en) q[3:0] = a; always @* if (!en) q[7:4] = b; assign w=q;
endmodule

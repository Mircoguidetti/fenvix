module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
always @(posedge clk or negedge en) if (!en) q <= a; else q <= q + 1; assign w=0;
endmodule

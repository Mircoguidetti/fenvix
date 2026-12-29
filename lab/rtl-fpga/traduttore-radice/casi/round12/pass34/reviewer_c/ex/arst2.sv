module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
always @(posedge clk or negedge a[0] or posedge a[1]) if (!a[0]) q <= 1; else if (a[1]) q <= 2; else q <= q + b; assign w=0;
endmodule

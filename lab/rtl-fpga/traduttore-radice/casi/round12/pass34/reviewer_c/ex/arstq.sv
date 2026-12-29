module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
wire r = q == 9; always @(posedge clk or posedge r) if (r) q <= 0; else q <= q + 1; assign w=r;
endmodule

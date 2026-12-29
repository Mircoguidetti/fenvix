module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
wire [7:0] z = a, y1 = z + b; assign w = y1; always @(posedge clk) q <= y1 ^ z;
endmodule

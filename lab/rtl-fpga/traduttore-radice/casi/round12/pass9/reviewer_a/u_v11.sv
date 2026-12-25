module t(input clk, input [63:0] a, output [3:0] y1); wire [3:0] A; wire [3:0] B = $signed(A) >>> 2; assign A = {a[2:0], B[3]}; assign y1 = A; endmodule

module t(input clk, input [63:0] a, output [3:0] y1, output [7:0] y2, output [9:0] y3);
 wire [3:0] A; wire [3:0] B = $signed(A) >>> 2; assign A = {a[2:0], B[3]}; assign y1 = A;
 wire [7:0] s; assign s = { $signed(-{2'b0, s[1:0]}) >>> 2, s[7:6], a[1:0] }; assign y2 = s;
 wire [9:0] C; wire [9:0] D = $signed(C) >>> 2; assign C = {a[3:0], D[7:2]}; assign y3 = C;
endmodule

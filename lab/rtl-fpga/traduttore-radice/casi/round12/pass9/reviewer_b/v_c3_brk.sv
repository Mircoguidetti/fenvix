module t(input clk, input [9:0] a, output [3:0] o5, output [7:0] o6, output [9:0] o7);
  wire [3:0] A; wire [3:0] B = signed'(A) >>> 2; assign A = {a[2:0], B[3]}; assign o5 = A;
  wire [7:0] s; assign s = {signed'(-{2'b0, s[1:0]}) >>> 2, s[7:6], a[1:0]}; assign o6 = s;
  wire [9:0] C; assign C = a ^ (C << 64'h1_0000_0004); assign o7 = C;
endmodule

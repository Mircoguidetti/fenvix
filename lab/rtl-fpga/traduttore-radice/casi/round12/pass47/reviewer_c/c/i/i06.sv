module i06 (input logic clk, input logic signed [7:0] a, b, c, input logic [7:0] u, input logic [1:0] m, output logic signed [15:0] y1, y2, y3, y4, output logic [15:0] y5, y6, output logic signed [23:0] mac, output logic f1, f2, f3, f4, output logic [7:0] y7, output logic signed [8:0] y8);
  wire signed [7:0] K [0:3]; assign K[0] = 3, K[1] = -7, K[2] = 100, K[3] = -128; localparam P = -3; localparam [7:0] Q = -3; localparam signed [3:0] S4 = 4'sb1001;
  assign y1 = a * K[m]; assign y2 = (a * b) >>> 4; assign y3 = $signed(u) * a + P; assign y4 = m == 2 ? $signed(8'hF0) : a; assign y5 = a + Q; assign y6 = a * S4 + u; assign y7 = (a + b + 1) / 2; assign y8 = (a + b) / 2;
  assign f1 = a > P; assign f2 = a > Q; assign f3 = u > P; assign f4 = (a - b) < 0; always @(posedge clk) mac <= m == 0 ? 0 : mac + a * b - c * $signed({1'b0, u}) + {{16{c[7]}}, c};
endmodule

module d01_s(input logic [7:0] a, output logic [15:0] y0, y1, y2, y3, y4, y5); parameter P = 0; parameter Q = 1'b1; localparam R = Q; localparam S = ~Q; localparam T = Q + Q; localparam signed U = 1'b1;
  assign y0 = {a, P}; assign y1 = {a, Q}; assign y2 = {a[0], ~Q}; assign y3 = {a[1:0], R, S}; assign y4 = {a[1:0], T}; assign y5 = a + U; endmodule
module d01(input logic clk, input logic [7:0] a, output logic [11:0][15:0] y);
  d01_s #(.P(1'b1)) u0(a, y[0], y[1], y[2], y[3], y[4], y[5]); d01_s #(.P(2'b1), .Q(1'b0)) u1(a, y[6], y[7], y[8], y[9], y[10], y[11]);
endmodule

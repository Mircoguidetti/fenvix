module i02 (input logic clk, input logic signed [15:0] x, y, input logic [15:0] u, input logic [4:0] n, output logic signed [31:0] p, output logic [31:0] r1, r2, r3, r4, output logic signed [16:0] r5, output logic [16:0] r6, output logic c1, c2, c3, output logic signed [7:0] sat, output logic [7:0] ab);
  typedef struct packed {logic signed [7:0] h; logic [7:0] l;} t; t v; assign v = x; localparam signed [7:0] MN = -8'sd128; localparam LIM = 8'd200;
  assign p = x * y; assign r1 = x * u; assign r2 = {x, 1'b0} + v.h; assign r3 = v.h * v.l; assign r4 = (x >>> n) + 0; assign r5 = v.h - v.l; assign r6 = x[7:0] + y[7:0];
  assign c1 = v.h > MN; assign c2 = x < -5; assign c3 = v.h < LIM; assign sat = (x > 127) ? 127 : (x < MN) ? MN : x; assign ab = v.h[7] ? -v.h : v.h;
endmodule

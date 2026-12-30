module sg (input logic clk, input logic signed [1:0][15:0] h, input logic [31:0] raw, output logic a, b, c, output logic signed [31:0] e, f, g, output logic [31:0] s);
 typedef union packed { logic [31:0] r; logic signed [1:0][15:0] h; } u_t; u_t u; assign u.r = raw;
 typedef logic signed [15:0] el_t; typedef el_t [1:0] v_t; v_t w; assign w = raw;
 assign a = h[1] > 16'sd127; assign b = u.h[0] < 16'sd0; assign c = w[0] < 16'sd0;
 assign e = h[0]; assign f = u.h[1]; assign g = w[1]; assign s = h >>> 4;
endmodule

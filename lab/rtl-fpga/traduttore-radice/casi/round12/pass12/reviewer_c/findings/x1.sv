module x1(input clk, input [3:0] a, input signed [7:0] s, t, input [6:0] n, output logic [3:0] y0, y1, y2, output logic signed [7:0] y3, y4, output logic [69:0] y5, output logic signed [32:0] y6);
  localparam int Z = 0; localparam logic [3:0] T [3] = '{4'd3, 4'd9, 4'd12};
  assign y0 = a[0] ? 4'd5 / 4'(Z) : a; assign y1 = T[a[1:0]]; assign y2 = a / 4'(Z);
  assign y3 = s / t; assign y4 = s % t;
  assign y5 = 70'(a) << n; assign y6 = 33'(s) / 33'(t);
endmodule

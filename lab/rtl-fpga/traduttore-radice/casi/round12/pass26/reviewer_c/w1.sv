module w1(input clk, input [99:0] a, input [6:0] n, input signed [69:0] s, output logic [99:0] y0, y1, y2, output [69:0] y3, y4, output [139:0] y5);
assign y0 = {<<n[0] ? a : ~a; assign y1 = a >> n; assign y2 = {a[49:0], a[99:50]} << (n * 2); assign y3 = s >>> n; assign y4 = s / 70'sd7; assign y5 = s * s;
endmodule

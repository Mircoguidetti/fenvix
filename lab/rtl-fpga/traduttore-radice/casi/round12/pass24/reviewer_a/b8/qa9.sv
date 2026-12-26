module qa9(input clk, input [7:0] a, b, input signed [3:0] s, input signed [7:0] t, input [3:0] n, output e1, e2, e3, e4, e5, output [7:0] o);
typedef logic [3:0] nib; typedef nib [1:0] by; by x; assign x = by'({b[3:0], a[3:0]}); assign e1 = x[1] != b[3:0]; nib ar [2]; assign ar = '{x[0], x[1]}; assign e2 = ar[0] != a[3:0]; assign e3 = {>>{ar}} != {a[3:0], b[3:0]}; by yy [2]; assign yy = '{default: '{1: 4'h5, 0: 4'ha}}; assign e4 = yy[1] != 8'h5a; assign e5 = $bits(by) != 8; assign o = 0;
endmodule

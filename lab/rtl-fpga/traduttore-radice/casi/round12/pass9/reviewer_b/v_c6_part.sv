module t(input clk, input [15:0] a, output [7:0] y, output [0:7] z, output [7:0] w, output logic [1:0][3:0] p, output logic [0:1][3:0] q, output logic [0:3] v);
  assign y = a[4 +: 8]; wire [0:15] b = a; assign z = b[11 -: 8]; assign w = b[3 +: 8];
  assign p = '{0: a[3:0], 1: a[7:4]}; assign q = '{a[3:0], a[7:4]}; assign v = '{0: a[0], 1: a[1], default: a[2]};
endmodule

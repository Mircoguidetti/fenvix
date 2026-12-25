module t(input [3:0][7:0] a, input [1:0] i, j, input [2:0] k, output [7:0] o, output [15:0] p, output [3:0] q, output [31:0] r, output b);
 assign o = a[i]; assign p = a[2:1]; assign q = a[j][k[1:0] +: 4]; assign r = {a[0], a[3:1]}; assign b = a[i][k]; endmodule

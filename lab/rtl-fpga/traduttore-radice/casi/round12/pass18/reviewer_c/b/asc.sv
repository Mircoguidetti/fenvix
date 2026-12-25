module t(input [0:7] a, input [2:0] i, input [0:3] b, output [7:0] o, output [0:3] p, output [1:0] q, output r, output [0:7] s);
 assign o = a; assign p = a[2:5]; assign q = a[i[1:0] +: 2]; assign r = a[i]; assign s = {b, a[4 -: 4]}; endmodule

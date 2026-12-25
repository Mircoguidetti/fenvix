module t(input [3:-4] a, input signed [2:0] i, output [3:-4] o, output r, output [1:0] q);
 assign o = {a[-1:-4], a[3:0]}; assign r = a[i]; assign q = a[-3 +: 2]; endmodule

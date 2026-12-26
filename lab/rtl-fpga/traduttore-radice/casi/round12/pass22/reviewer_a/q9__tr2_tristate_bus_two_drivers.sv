// tr2 tristate bus two drivers
module t(input [7:0] a, output [7:0] g, h); wire [3:0] x; assign x = a[0] ? a[7:4] : 4'bz; assign x = !a[0] ? ~a[7:4] : 4'bz; assign g = x; assign h = a[0] ? a[7:4] : 4'(~a[7:4]); endmodule

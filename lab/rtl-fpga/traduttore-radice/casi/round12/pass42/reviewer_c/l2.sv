// t - -
module t(input [31:0] a, input [39:0] b, output logic [9:0] d); wire signed [3:0][7:0] sp; assign sp = a; typedef logic signed [7:0] s8; s8 [3:0] sq; assign sq = a;
assign d = {40'(sq) != {8'b0, a}, 40'(sp) != {{8{a[31]}}, a}}; endmodule

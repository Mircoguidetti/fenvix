// t - -
module t(input [31:0] a, input [39:0] b, output [9:0] d); wire signed [3:0][7:0] sp; wire signed [31:0] p; assign sp = a, p = a;
 assign d[0] = 40'(sp) != {{8{a[31]}}, a}; assign d[1] = 40'(sp) != b; assign d[2] = 40'(p) != {{8{a[31]}}, a}; assign d[3] = 40'(sp) != {b[39:32], a}; assign d[4] = 40'(sp) > {b[39:8], 8'h1}; assign d[5] = 40'(p) != {b[39:32], a};
 assign d[6] = |(40'(sp) ^ {b[39:32], a}); assign d[7] = 40'(sp) == {8'hff, a}; assign d[8] = 40'(p) == {8'hff, a}; assign d[9] = 40'(sp) >= {8'h80, 32'h0}; endmodule

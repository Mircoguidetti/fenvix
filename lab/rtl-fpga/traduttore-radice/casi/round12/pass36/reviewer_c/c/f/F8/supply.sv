module t(input [3:0] a, output [3:0] y, output z); supply0 vss; supply1 vdd; assign y = {4{vdd}} & a; assign z = vss; endmodule

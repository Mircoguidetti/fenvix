// t - -
module t(input [31:0] a, output [39:0] y0, y1, output [31:0] z); wire signed [3:0][7:0] sp; assign sp = a; assign y0 = 40'(sp); assign y1 = sp; assign z = {24'b0, sp[1]}; endmodule

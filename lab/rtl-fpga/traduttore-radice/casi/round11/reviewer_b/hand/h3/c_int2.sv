//C -
module c_int2(input [7:0] a, input [7:0] b, input [4:0] n, output [31:0] y, output z); assign y = (~(a != b)) >> n; assign z = -(a != b) < 32'd5; endmodule

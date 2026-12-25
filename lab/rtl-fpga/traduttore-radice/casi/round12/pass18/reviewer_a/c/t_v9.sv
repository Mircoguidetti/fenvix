module t_v9(input clk, input [63:0] s, input [31:0] a, input signed [31:0] b, output [31:0] y, z, w);
  assign y = a << s[40:0]; assign z = b >>> s; assign w = a >> {s[1], 32'd3};
endmodule

module t_xh(input clk, input [3:0] a, b, input s, output [7:0] y, z);
  wire [3:0] t; bufif1 g[3:0](t, a, s); bufif0 h[3:0](t, b, s); assign y = t; tri [3:0] u; assign u = s ? a : 4'bz; assign u = s ? 4'bz : b; assign z = u;
endmodule

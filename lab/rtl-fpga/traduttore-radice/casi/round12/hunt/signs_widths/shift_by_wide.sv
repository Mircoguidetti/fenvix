module shift_by_wide(input clk, input [31:0] a, input [63:0] q, input [39:0] n, input [69:0] w, output [31:0] o1, o2, o3, output [63:0] o4, o5, output [31:0] o6, o7);
  assign o1 = a << n; assign o2 = a >> n; assign o3 = $signed(a) >>> n;
  assign o4 = q << w; assign o5 = $signed(q) >>> w; assign o6 = a >> w; assign o7 = $signed(a) >>> w;
endmodule

module A2g_solo_O0(input clk, input [2:0] lo, input hi, output reg [3:0] sel, output [2:0] z);
  reg [3:0] t; assign t[3] = hi; assign z = t[2:0];
  always @* begin t[2:0] = lo; sel = ~t; end
endmodule

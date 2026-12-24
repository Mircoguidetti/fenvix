module A2f_bit_da_un_assign(input clk, input [2:0] lo, input hi, input [2:0] nx, output reg [3:0] sel, output [2:0] z);
  reg [3:0] t; assign t[3] = hi; assign z = t[2:0];
  always @* begin t[2:0] = lo; sel = ~t; t[2:0] = nx; end
endmodule

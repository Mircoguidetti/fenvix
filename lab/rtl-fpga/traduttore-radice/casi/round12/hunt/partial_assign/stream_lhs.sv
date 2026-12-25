module stream_lhs(input clk, input [23:0] a, output logic [7:0] x, y, z, output [23:0] r, s, t, output logic [11:0] u);
  always_comb {<<8{x, y, z}} = a;
  assign r = {<<5{a}}; assign s = {<<{a}}; assign t = {>>4{a}};
  always_comb {<<3{u}} = a[11:0];
endmodule

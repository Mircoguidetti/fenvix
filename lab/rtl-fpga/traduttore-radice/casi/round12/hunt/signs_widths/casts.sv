module casts(input clk, input [7:0] a, input signed [7:0] b, output [15:0] o1, o2, o3, output [3:0] o4, output signed [11:0] o5, output [15:0] o6);
  typedef logic signed [4:0] s5; typedef logic [10:0] u11;
  assign o1 = signed'(a); assign o2 = unsigned'(b); assign o3 = s5'(a); assign o4 = 4'(a + b); assign o5 = s5'(b) * s5'(a); assign o6 = u11'(b) + s5'(a);
endmodule

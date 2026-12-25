module t_osgn(input clk, input signed [3:0] a, output [7:0] y, output signed [7:0] z);
  sub8 u(.a(a), .o(y)); sub8 v(.a(~a), .o(z));
endmodule
module sub8(input signed [3:0] a, output signed [3:0] o); assign o = a + 4'sd1; endmodule

module t_isgn(input clk, input signed [3:0] a, input [3:0] b, output [7:0] y, z, w);
  isub u(.a(a), .o(y)); isub v(.a(b), .o(z)); isub x(.a(a+b), .o(w));
endmodule
module isub(input signed [7:0] a, output signed [7:0] o); assign o = a + 8'sd1; endmodule

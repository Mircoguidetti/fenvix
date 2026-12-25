module d9s #(parameter P = 1)(input [7:0] a, output [7:0] o); assign o = a + (P >> 1); endmodule
module d9(input clk, input [7:0] a, output [7:0] y, z);
  d9s u(.a, .o(y)); defparam u.P = '1; d9s #(8'shF0) v(.a, .o(z));
endmodule

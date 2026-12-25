module des #(parameter P = 1)(input [7:0] a, output [7:0] o, output [31:0] w); assign o = a + (P >> 1); assign w = $bits(P); endmodule
module de(input clk, input [7:0] a, output [7:0] y, output [31:0] w1);
  des u(.a, .o(y), .w(w1)); defparam u.P = '1;
endmodule

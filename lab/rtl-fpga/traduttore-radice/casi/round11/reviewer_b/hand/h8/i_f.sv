//C clk=2
module i_f(input clk, input en, input a, input b, output reg q); reg s5; always @(posedge clk iff en) q <= s5 ^ a; always @(posedge clk) if (a & s5) q <= ~q; always @(posedge b) s5 = a; endmodule

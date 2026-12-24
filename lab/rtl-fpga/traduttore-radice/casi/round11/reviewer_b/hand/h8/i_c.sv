//C clk=2
module i_c(input clk, input en, input clr, input a, input b, output reg q); reg s1, s5; always @(posedge clk iff en) q <= s5 ^ a; always @(posedge clk) if (s1 & s5) q <= ~q; always @* if (clk) s1 = a; always @(b) s5 = s1; endmodule

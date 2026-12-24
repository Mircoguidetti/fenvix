//C clk=2
module i_e(input clk, input en, input a, input b, output reg q); reg s5; always @(posedge clk iff en) q <= s5 ^ a; always @(posedge clk) if (a & s5) q <= ~q; always @(b) s5 = a; endmodule

//C clk=2
module i_d(input clk, input en, input clr, input a, input b, output reg q); reg s1; always @(posedge clk iff en) q <= b ^ a; always @(posedge clk) if (s1) q <= ~q; always @* if (clk) s1 = a; endmodule

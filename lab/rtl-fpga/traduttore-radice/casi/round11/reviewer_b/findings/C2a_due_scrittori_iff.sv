//C clk=2
module i_a(input clk, input en, input clr, input a, output reg q); always @(posedge clk iff en) q <= a; always @(posedge clk) if (clr) q <= ~q; endmodule

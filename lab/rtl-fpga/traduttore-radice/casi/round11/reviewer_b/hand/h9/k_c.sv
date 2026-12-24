//C clk=2
module k_c(input clk, input en, input clr, input a, output reg q); always @(posedge clk iff en) q <= a; always @(posedge clk iff clr) q <= ~q; endmodule

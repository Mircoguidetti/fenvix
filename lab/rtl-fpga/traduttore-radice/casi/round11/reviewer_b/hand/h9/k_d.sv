//C clk=2
module k_d(input clk, input en, input clr, input a, output reg q); always @(posedge clk iff en) q <= a; always @(posedge clk iff en) if (clr) q <= ~q; endmodule

//C clk=2,clk2=4
module k_a(input clk, input clk2, input en, input clr, input a, output reg q); always @(posedge clk) if (en) q <= a; always @(posedge clk2) if (clr) q <= ~q; endmodule

//C clk=2
module i_b(input clk, input en, input clr, input a, output reg q); wire e = clk ^ en; always @(posedge clk iff e) q <= a; always @(posedge clk) if (clr) q <= ~q; endmodule

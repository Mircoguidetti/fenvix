//C clk=2,clk2=4
module l_f(input clk, input clk2, input set, input clr, output reg f); always_ff @(posedge clk iff set) f <= 1'b1; always_ff @(posedge clk2 iff clr) f <= 1'b0; endmodule

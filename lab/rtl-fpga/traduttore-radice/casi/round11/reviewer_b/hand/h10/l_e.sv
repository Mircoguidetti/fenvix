//C clk=2
module l_e(input clk, input set, input clr, output reg f); always_ff @(posedge clk iff set) f <= 1'b1; always_ff @(posedge clk iff clr) f <= 1'b0; endmodule

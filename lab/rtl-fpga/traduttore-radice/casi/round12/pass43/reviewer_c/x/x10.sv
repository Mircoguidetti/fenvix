module x10(input clk, input wr, input [7:0] d, output reg [7:0] o); // two phase, latch open phases, pulse latch
 reg [7:0] l1, l2; reg p; always @(*) if (clk) l1 = d; always @(*) if (~clk) l2 = l1 + 1; always @(posedge clk) p <= wr; wire pl = clk & p; always @(*) if (pl) o = l2; endmodule

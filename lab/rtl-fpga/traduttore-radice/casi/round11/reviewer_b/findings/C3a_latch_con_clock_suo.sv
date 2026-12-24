//C clk=6,clk2=2
module u_latclk(input clk, input clk2, input [7:0] d, output reg [7:0] l, output reg [7:0] q); always_latch if (clk2) l = d; always_ff @(posedge clk) q <= l; endmodule

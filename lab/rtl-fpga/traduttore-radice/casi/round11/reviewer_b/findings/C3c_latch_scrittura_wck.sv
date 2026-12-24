//C clk=2,wck=4
module u_latmem(input clk, input wck, input we, input [7:0] d, input [7:0] x, output reg [7:0] l, output reg [7:0] c); always_latch if (~wck & we) l = d; always_ff @(posedge clk) c <= c + l + x; endmodule

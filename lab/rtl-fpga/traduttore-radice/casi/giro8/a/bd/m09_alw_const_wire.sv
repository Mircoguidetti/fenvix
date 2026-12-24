module m09_alw_const_wire(input clk, input [3:0] a, output reg [3:0] q); wire [3:0] w = 4'd6; reg [3:0] y; always @* y = w; always @(posedge clk) q <= y ^ a; endmodule

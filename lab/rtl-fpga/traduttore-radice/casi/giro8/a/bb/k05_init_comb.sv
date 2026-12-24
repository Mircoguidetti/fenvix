module k05_init_comb(input clk, input [3:0] d, output reg [3:0] q); reg [3:0] y; initial y = 4'd9; always @* y = d + 1; always @(posedge clk) q <= y; endmodule

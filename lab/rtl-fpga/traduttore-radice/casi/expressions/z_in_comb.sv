module z_in_comb(input clk, input a, input [3:0] x, output reg [3:0] q); reg [3:0] t; always @* begin t = 4'bz1z1; if (a) t = x; end always @(posedge clk) q <= t; endmodule

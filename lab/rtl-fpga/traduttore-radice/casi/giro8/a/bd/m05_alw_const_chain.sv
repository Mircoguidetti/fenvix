module m05_alw_const_chain(input clk, input [3:0] a, output reg [3:0] q); reg [3:0] t, y; always @* begin t = 4'd3; y = t + 1; end always @(posedge clk) q <= y ^ a; endmodule

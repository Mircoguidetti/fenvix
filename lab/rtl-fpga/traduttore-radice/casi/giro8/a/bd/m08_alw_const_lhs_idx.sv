module m08_alw_const_lhs_idx(input clk, input [1:0] a, output reg [3:0] q); reg [3:0] y; always @* begin y = 4'd0; y[a] = 1'b1; end always @(posedge clk) q <= y; endmodule

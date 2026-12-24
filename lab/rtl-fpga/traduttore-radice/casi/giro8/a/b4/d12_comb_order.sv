module d12_comb_order(input clk, input [3:0] a, input [3:0] b, output reg [3:0] q); reg [3:0] t, y; always @* begin y = t; t = a & b; end always @(posedge clk) q <= y;
endmodule

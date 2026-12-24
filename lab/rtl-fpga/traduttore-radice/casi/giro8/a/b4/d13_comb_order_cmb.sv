module d13_comb_order_cmb(input clk, input [3:0] a, input [3:0] b, output reg [3:0] q); logic [3:0] t, y; always_comb begin y = t + 1; t = a & b; end always @(posedge clk) q <= y;
endmodule

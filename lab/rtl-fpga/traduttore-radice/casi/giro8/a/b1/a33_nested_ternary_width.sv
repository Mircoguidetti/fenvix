module a33_nested_ternary_width(input clk, input [3:0] a, input [3:0] b, input s, output reg [7:0] q);
always @(posedge clk) q <= (s ? a + b : a - b) >> 1;
endmodule

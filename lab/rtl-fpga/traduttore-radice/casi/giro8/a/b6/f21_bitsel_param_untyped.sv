module f21_bitsel_param_untyped(input clk, input [7:0] a, output reg [7:0] q); parameter P = 37; localparam Q = P[5:2]; always @(posedge clk) q <= a + P[0] + P[7:4] + Q;
endmodule

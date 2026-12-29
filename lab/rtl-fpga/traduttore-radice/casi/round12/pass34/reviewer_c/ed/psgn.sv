module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
wire signed [2:0] k = a; always @(negedge k) q <= q + 1;
endmodule

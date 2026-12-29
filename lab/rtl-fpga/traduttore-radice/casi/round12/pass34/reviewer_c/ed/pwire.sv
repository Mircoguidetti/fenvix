module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
wire [1:0] z = a[1:0]; always @(posedge z) q <= q + 1;
endmodule

module t(input clk, input [3:0] a, output [4:0] c, output reg [3:0] q); assign c[0] = a[0]; assign c[4:1] = c[3:0] ^ a; always @(posedge clk) q <= c[4:1]; endmodule

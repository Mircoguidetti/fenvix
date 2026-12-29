module t(input clk, input [7:0] d, input [4:0] i, output reg [1:32] q); always @(posedge clk) if (i<25) q[i+1 +: 8] <= d; endmodule

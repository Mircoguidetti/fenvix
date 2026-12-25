module t(input clk, input [7:0] a, input [2:0] i, output reg [7:0] y, z); always @(posedge clk) begin y[i] <= a[0]; y[7:6] <= a[2:1]; z[a[1:0]*2 +: 2] <= a[7:6]; end endmodule

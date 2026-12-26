module t(input clk, input [11:0] a, output reg [7:0] q);
always @(posedge clk) q <= a[15:8];
endmodule

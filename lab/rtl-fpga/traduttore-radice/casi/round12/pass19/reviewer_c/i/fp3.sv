module t(input clk, input [11:0] a, output reg [7:0] q);
always @(posedge clk) if (a[15:8] == 3) q <= a[7:0];
endmodule

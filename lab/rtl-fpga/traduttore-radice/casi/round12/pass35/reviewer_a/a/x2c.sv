module t(input clk, input [8:1] d, input [3:0] s, output reg q);
always @(posedge clk) q <= d[s+3];  endmodule

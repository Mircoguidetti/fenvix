module t(input clk, input [64:1] d, input [6:0] s, output reg [512-1:0] q);
genvar i; generate for(i=0;i<512;i=i+1) begin:g always @(posedge clk) q[i] <= d[s+i]; end endgenerate endmodule
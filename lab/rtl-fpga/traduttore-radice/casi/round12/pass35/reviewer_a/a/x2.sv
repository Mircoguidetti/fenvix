module t(input clk, input [8:1] d, input [3:0] s, output reg [15:0] q);
genvar i; generate for(i=0;i<16;i=i+1) begin:g always @(posedge clk) q[i] <= d[s+i]; end endgenerate endmodule

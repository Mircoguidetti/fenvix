module c #(parameter K=1)(input clk, input [64:1] d, input signed [6:0] s, output reg [3:0] q); always @(posedge clk) begin q[0]<=d[s+K]; q[1]<=d[s-K]; q[2]<=d[s*K]; q[3]<=d[s^K]; end endmodule
module t(input clk, input [64:1] d, input [6:0] s, output [256*4-1:0] q);
genvar i; generate for(i=0;i<256;i=i+1) begin:g c #(i) u(clk,d,s,q[i*4+:4]); end endgenerate endmodule
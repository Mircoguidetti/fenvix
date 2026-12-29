// a shifter of 4,096 bits, numbered from 1, written one bit at a time
module t #(parameter N=4096)(input clk, input [N:1] in, input [11:0] sh, output reg [N:1] o);
genvar i; generate for(i=1;i<=N;i=i+1) begin:g always @(posedge clk) o[i] <= i+sh<=N ? in[i+sh] : 1'b0; end endgenerate endmodule

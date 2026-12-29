module c #(parameter K=1)(input clk, input signed [3:0] n, input [3:0] d, output reg [31:0] q); always @(posedge clk) q[n+K+:4]<=d; endmodule
module t(input clk, input signed [3:0] n, input [3:0] d, output [31:0] q); c #(-2) a(clk,n,d,q); endmodule

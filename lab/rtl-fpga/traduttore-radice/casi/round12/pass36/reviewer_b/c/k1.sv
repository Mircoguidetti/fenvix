module at_ #(parameter N=8, W=8)(input signed [N*W-1:0] x, output signed [W+$clog2(N)-1:0] y);
generate if (N==1) begin : l assign y = x; end else begin : g localparam H=N/2; wire signed [W+$clog2(H)-1:0] a; wire signed [W+$clog2(N-H)-1:0] b;
 at_ #(H,W) u0(x[H*W-1:0], a); at_ #(N-H,W) u1(x[N*W-1:H*W], b); assign y = a + b; end endgenerate endmodule
module k1(input clk, input signed [87:0] x, output reg signed [11:0] y); wire signed [11:0] t; at_ #(11,8) u(x,t); always @(posedge clk) y <= t; endmodule

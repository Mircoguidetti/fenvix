//# clone
module c #(parameter W = 8, parameter signed [7:0] K = 3)(input [W-1:0] a, output [W-1:0] o, output [31:0] p); 
function [W-1:0] f(input [W-1:0] x); integer i; begin f = 0; for (i=0;i<W;i=i+1) f[W-1-i] = x[i] ^ (i % 3 == 0); f = f + K; end endfunction
localparam [W-1:0] M = f(5); localparam Z = f(M) > W ? 1 : 2; assign o = f(a) ^ M; assign p = M + Z + W; endmodule
module t(input clk, input [15:0] a, output [15:0] o, output [7:0] q, output [2:0] r, output [31:0] p1, p2, p3); c #(16, -3) x(a, o, p1); c y(a[7:0], q, p2); c #(.W(3)) z(a[2:0], r, p3); endmodule

//# a12
module t(input clk, input [7:0] a, output [63:0] o); localparam X = 'h1_0000_0000 >> 4, Y = 32'hffff_ffff + 1, Z = 1 << 33, V = ~0 >> 1; localparam [63:0] U = 32'hffff_ffff + 1, T = -1, S = 32'd1 << 33, R = ~32'd0; assign o = {X[7:0], Y[7:0], U[39:32], T[63:56], S[39:32], R[39:32], a}; endmodule

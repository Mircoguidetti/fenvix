
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam X = 1 << 40; localparam [63:0] Y = 2 ** 40; localparam longint Z = 1 << 40; assign o = X + Y[63:32] + Z[63:32] * 2; assign e = 256 + 512;
endmodule

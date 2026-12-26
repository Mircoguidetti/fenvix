
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [1:0] x = a[1:0], y = b[1:0]; assign o = w[(x + y) * 4 +: 4]; wire [31:0] z = x + y; assign e = w[z * 4 +: 4];
endmodule


module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [1:0] x = a[1:0], y = b[1:0]; logic [3:0] m [8]; always_comb for (int i = 0; i < 8; i++) m[i] = w[4*i +: 4]; assign o = m[x + y]; wire [1:0] z = x + y; assign e = m[z];
endmodule

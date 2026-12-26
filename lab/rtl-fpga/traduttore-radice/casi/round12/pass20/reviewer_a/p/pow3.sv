
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire signed [2:0] k = s[2:0]; assign o = 2 ** k; assign e = k < 0 ? 0 : 1 << k;
endmodule

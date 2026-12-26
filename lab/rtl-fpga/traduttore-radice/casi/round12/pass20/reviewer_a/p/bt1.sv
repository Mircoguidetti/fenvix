
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = $bits(a + b) + $bits({a, b}) * 32 + $bits(a == b) * 1024; assign e = 8 + 16 * 32 + 1024;
endmodule

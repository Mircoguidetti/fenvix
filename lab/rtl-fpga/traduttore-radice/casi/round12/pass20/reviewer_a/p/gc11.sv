
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam signed [3:0] K = -3; localparam [7:0] J = K >>> 1; localparam signed [7:0] I = K / 2; assign o = J + I * 256; assign e = 254 - 256;
endmodule

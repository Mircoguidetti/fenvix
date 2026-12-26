
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire signed [15:0] p = s * q; wire signed [7:0] r = (p + 16'sd64) >>> 7; assign o = r; wire signed [31:0] g = s * q; wire signed [31:0] h = (g + 64) >>> 7; assign e = {{24{h[7]}}, h[7:0]};
endmodule

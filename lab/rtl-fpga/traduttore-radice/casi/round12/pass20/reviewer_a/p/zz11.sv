
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire signed [15:0] p = s * q; assign o = p[14:7] + p[6]; wire signed [31:0] g = s * q; assign e = 32'(g[14:7]) + g[6];
endmodule

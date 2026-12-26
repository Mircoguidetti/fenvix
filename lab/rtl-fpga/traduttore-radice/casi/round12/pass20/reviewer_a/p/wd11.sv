
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [63:0] p = w * w; assign o = p[63:32]; wire [63:0] ww = w; wire [63:0] r = ww * ww; assign e = r[63:32];
endmodule

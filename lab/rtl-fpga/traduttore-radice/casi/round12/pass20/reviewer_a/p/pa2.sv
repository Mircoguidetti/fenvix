
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [0:31] m; assign m = w; assign o = m[a[3:0] +: 4]; assign e = (w >> (28 - a[3:0])) & 15;
endmodule

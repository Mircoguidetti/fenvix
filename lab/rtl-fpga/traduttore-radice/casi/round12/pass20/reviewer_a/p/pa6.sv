
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [1:0][3:0][3:0] m; assign m = w; assign o = m[c][2:1]; assign e = (w >> (16 * c + 4)) & 8'hff;
endmodule


module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic signed [3:0][7:0] m; assign m = w; assign o = m[1] + 0; assign e = w[15:8];
endmodule

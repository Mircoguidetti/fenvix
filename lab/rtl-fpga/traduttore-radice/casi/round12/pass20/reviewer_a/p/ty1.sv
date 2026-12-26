
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire signed [3:0] x = a[3:0]; var type(x) y; assign y = x; assign o = y; assign e = {{28{a[3]}}, a[3:0]};
endmodule

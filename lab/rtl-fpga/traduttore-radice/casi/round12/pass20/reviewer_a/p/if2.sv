
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire x = a[0], y = b[0]; assign o = (x + y) ? 5 : 6; assign e = (x ^ y) ? 5 : 6;
endmodule

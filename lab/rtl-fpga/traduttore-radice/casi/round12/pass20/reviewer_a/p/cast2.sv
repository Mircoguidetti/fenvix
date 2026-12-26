
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [3:0] x = a[3:0], y = b[3:0]; assign o = $signed(x + y); wire signed [3:0] z = x + y; assign e = z;
endmodule

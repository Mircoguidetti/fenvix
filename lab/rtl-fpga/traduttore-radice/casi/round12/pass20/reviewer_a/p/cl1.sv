
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [1:0] x = a[1:0], y = b[1:0]; assign o = $clog2(x + y); wire [1:0] z = x + y; assign e = z == 3 ? 2 : z == 2 ? 1 : 0;
endmodule

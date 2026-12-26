
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [7:0] y = a & -a; assign o = y; assign e = 8'(a & (~a + 1));
endmodule

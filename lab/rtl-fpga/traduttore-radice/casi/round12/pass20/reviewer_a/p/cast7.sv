
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
typedef logic signed [15:0] t_t; assign o = t_t'(a - b); wire [7:0] z = a - b; assign e = z;
endmodule

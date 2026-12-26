
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
typedef logic [1:0][3:0] p_t; p_t x; assign x = p_t'(a); assign o = x[1]; assign e = a[7:4];
endmodule

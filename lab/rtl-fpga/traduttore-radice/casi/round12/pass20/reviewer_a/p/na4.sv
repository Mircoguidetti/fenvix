module u(input signed [7:0] x, z, input k, output [31:0] y); wire signed [1:0] kk = {1'b0, k}; assign y = x + z + kk * 32'sd256; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u i(a, b, c, o); assign e = {{24{a[7]}}, a} + {{24{b[7]}}, b} + c * 256;
endmodule

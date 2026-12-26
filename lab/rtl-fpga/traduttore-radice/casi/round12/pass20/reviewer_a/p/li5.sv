
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [39:0] x = 40'(4294967295) + 1; assign o = x[39:32]; assign e = 1;
endmodule

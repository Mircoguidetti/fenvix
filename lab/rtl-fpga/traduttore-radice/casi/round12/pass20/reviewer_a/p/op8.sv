
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = a == b ? 1 : a > b ? 2 : 3; assign e = a == b ? 1 : (a > b ? 2 : 3);
endmodule

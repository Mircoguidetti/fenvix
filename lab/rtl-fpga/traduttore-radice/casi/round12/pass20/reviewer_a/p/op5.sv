
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = a || b && c; assign e = (a != 0) | ((b != 0) & c);
endmodule

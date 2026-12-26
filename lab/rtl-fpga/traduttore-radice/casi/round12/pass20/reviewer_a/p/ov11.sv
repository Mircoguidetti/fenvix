
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [2:0] x, y; assign x = a; assign y = b; wire [3:0] t = (x + y) >> 3; assign o = t; assign e = (32'(x) + 32'(y)) >> 3;
endmodule

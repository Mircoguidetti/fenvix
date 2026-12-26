
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [2:0] x, y; assign x = a; assign y = b; wire [3:0] t = {1'b0, x + y}; assign o = t; wire [2:0] z = x + y; assign e = z;
endmodule

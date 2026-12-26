
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic signed [7:0] x; assign x = a; assign o = x * 2 / 3; wire signed [31:0] z = x; assign e = z * 2 / 3;
endmodule

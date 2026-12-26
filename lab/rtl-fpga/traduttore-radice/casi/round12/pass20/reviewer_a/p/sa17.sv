
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic signed [7:0] x; assign x = a; wire signed [7:0] y = x >> 1; assign o = y; assign e = a >> 1;
endmodule

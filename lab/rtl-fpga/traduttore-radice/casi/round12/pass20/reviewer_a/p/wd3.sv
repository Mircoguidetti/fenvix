
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic signed [69:0] x; assign x = s; wire signed [69:0] y = x * q; assign o = y[69:40]; wire signed [15:0] z = s * q; assign e = {30{z[15]}};
endmodule

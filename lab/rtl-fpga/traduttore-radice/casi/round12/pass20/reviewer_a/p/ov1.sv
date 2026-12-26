
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [2:0] x; assign x = a; assign o = x + 3'd1 == 0; assign e = x == 7;
endmodule

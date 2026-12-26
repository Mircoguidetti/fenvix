
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [2:0] x, y; assign x = a; assign y = b; assign o = (x - y) < 3'd4; wire [2:0] z = x - y; assign e = z < 4;
endmodule

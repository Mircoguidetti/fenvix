
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [95:0] x; assign x = {w, a, b, s, q, w}; wire [95:0] y = ~x + 1; assign o = {&y[70:3], ^y, |y[95:64], y == -x}; assign e = {&(y[70:3]), ^y[95:48] ^ ^y[47:0], y[95:64] != 0, 1'b1};
endmodule

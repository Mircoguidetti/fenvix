
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x; assign x = {<<2{a}} ^ b; assign o = x; assign e = {a[1:0], a[3:2], a[5:4], a[7:6]} ^ b;
endmodule

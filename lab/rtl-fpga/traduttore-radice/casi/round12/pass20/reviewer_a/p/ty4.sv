
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
byte unsigned x; int unsigned y; integer z; assign x = a; assign y = w; assign z = w; assign o = {31'b0, y > 5} + (z > 5) * 2 + x * 4; assign e = {31'b0, w > 5} + (!w[31] && w > 5) * 2 + a * 4;
endmodule


module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [99:0] x, y; assign x = {w, w, w, 4'hf}; assign y = x + a; assign o = y[99:68] ^ y[31:0]; wire [100:0] z = {1'b0, x} + a; assign e = z[99:68] ^ z[31:0];
endmodule

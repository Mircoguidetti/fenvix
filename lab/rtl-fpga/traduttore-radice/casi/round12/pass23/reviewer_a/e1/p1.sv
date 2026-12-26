//# p1
module c(input signed [3:0] a, input [15:0] b, output signed [3:0] y, output [3:0] z); assign y = a + 1; assign z = b[15:12] ^ b[3:0]; endmodule
module t(input clk, input signed [3:0] a, input [3:0] b, output logic [15:0] o, output [15:0] p, output [7:0] q); wire signed [7:0] w; wire [7:0] v; c u(.a(a), .b(a), .y(w), .z(v)); c u2(.a(b), .b($signed(b)), .y(q), .z()); assign o = w; assign p = v; endmodule

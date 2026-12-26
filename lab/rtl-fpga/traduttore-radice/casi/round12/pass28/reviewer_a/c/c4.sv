//C clk=2
module c4(input clk, input [1:0] i, output logic [7:0] a, b, c, d, e);
 typedef enum logic [7:0] {A = ~4'd3, B = 4'd9 + 4'd9, C = -4'd1, D = {4'd3, 1'b1} + 5'd31, E = 3'd7 << 2} t;
 assign a = A; assign b = B; assign c = C; assign d = D; assign e = E;
endmodule

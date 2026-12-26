//C clk=2
module c6(input clk, input [1:0] i, output logic [7:0] a, b, c, d, e);
 localparam int F = 100000;
 typedef enum logic [3:0] {A = F / 10000, B = 4'(F / 10000 + 1), C = $clog2(F) - 12, D = (F > 50000) ? 7 : 6, E = F >> 14} t;
 assign a = A; assign b = B; assign c = C; assign d = D; assign e = E;
endmodule

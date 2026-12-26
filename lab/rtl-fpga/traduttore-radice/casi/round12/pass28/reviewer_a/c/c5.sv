//C clk=2
module c5(input clk, input [1:0] i, output logic [7:0] a, b, c, d, e);
 localparam logic [3:0] K = 4'd9;
 typedef enum logic [7:0] {A = ~K, B = K + K, C = (K + K) >> 1, D = (4'd12 + 4'd8) > 5, E = K * 4'd3 + 8'd0} t;
 assign a = A; assign b = B; assign c = C; assign d = D; assign e = E;
endmodule

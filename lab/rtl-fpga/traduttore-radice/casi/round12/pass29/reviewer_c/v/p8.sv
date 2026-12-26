package pa; localparam logic [3:0] N = 4'd3; localparam FREQ = 12345; endpackage
module p8(input [7:0] a, output [7:0] y); import pa::*; typedef enum logic [7:0] {A = ~N, B = 8'd1} t; t s; assign s = a[0] ? A : B; assign y = s; endmodule

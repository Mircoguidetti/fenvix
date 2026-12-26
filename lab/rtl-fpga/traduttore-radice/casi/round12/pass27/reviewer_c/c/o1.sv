module top(input [15:0] a, output [15:0] y); logic [7:0] v; assign v = a[7:0]; localparam logic [7:0] P = 8'hb5; localparam logic [15:0] Q = P[1 -: 4] >> 2; assign y = Q; endmodule

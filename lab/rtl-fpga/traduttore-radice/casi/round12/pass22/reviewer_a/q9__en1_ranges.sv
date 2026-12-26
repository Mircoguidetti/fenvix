// en1 ranges
module t(input [7:0] a, output [31:0] g, h); typedef enum logic [7:0] {A[3] = 4, B, C[5:3] = 20, D} e; assign g = {A2, B, C3, D}; assign h = {8'd6, 8'd7, 8'd22, 8'd23}; endmodule

module t(output [15:0] y); typedef enum logic [15:0] {A = $signed('1), B = 4} en; assign y = A; endmodule

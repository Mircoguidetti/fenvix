module y2(output [7:0] y); localparam int K = 3; typedef enum logic [7:0] {A = ~(K && 1)} t; assign y = A; endmodule

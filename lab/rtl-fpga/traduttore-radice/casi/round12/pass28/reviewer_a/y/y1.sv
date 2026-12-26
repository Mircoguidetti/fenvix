module y1(output [7:0] y); localparam int K = 3; typedef enum logic [7:0] {A = ~(!K)} t; assign y = A; endmodule

module y3(output [7:0] y); localparam logic [3:0] K = 3; typedef enum logic [7:0] {A = ~K[2:1]} t; assign y = A; endmodule

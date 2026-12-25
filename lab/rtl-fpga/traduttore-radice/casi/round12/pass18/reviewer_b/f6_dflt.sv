module t_f6(output [15:0] y); logic [1:0][1:0][3:0] r; assign r = '{default: 4'd5}; assign y = r; endmodule

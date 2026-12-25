module t_f3(output [0:3] y, output y0); logic [0:3] v; assign v = '{1, 0, 0, 0}; assign y = v; assign y0 = v[0]; endmodule

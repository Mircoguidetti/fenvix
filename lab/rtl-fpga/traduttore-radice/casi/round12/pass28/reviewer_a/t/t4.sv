module sub #(parameter W = 4, parameter logic [3:0] P = 1)(output [15:0] y); typedef enum logic [W-1:0] {A = P << 2, B = 4'd3} t; assign y = A; endmodule
module t4(output [15:0] y, z); sub #(8, 7) s0(y); sub #(5, 3) s1(z); endmodule

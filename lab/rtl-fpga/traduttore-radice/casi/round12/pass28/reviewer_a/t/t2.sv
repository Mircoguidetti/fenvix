module sub #(parameter logic [3:0] P = 1)(output [15:0] y); typedef enum logic [7:0] {A = ~P} t; assign y = A; endmodule
module t2(output [15:0] y, z); sub #(3) s0(y); sub #(3) s1(z); endmodule

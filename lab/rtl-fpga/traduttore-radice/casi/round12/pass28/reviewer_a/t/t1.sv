module sub #(parameter logic [3:0] P = 1)(output [15:0] y); typedef enum logic [7:0] {A = ~P, B = P + 4'd9} t; assign y = {A, B}; endmodule
module t1(output [15:0] y, z); sub #(3) s0(y); sub #(10) s1(z); endmodule

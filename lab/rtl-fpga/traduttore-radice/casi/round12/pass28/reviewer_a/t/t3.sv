module sub #(parameter logic [3:0] P = 1)(output [15:0] y); localparam logic [3:0] Q = P + 1; typedef enum logic [7:0] {A = -Q, C = 8'd1} t; assign y = A; endmodule
module t3(output [15:0] y, z); sub #(3) s0(y); sub #(4) s1(z); endmodule

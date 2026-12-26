
module kn #(parameter P = 1)(output [15:0] o); assign o = P >>> 1; endmodule
module t_l8(input clk, input a, output [15:0] y1, e1, y2, e2, y3, e3); kn #(.P(-4'sd4)) k(y1); assign e1 = 16'hfffe; kn #(.P(8'hf0)) k2(y2); assign e2 = 16'h78; localparam signed [3:0] L = -4; kn #(.P(L)) k3(y3); assign e3 = 16'hfffe; endmodule
module t_l9(input clk, input [3:0] a, output [15:0] y1, e1, y2, e2); typedef enum logic [2:0] {A = 5, B} e; localparam P = A; localparam e Q = B; assign y1 = {P, Q}; assign e1 = {3'd5, 3'd6}; localparam R = a_t'(9); typedef logic [3:0] a_t; assign y2 = {R}; assign e2 = 9; endmodule


module kr #(parameter logic [0:3] C = 0)(input a, output [3:0] o); assign o = C; endmodule
module t_o8(input clk, input a, output logic [3:0] y1, e1); kr k(a, y1); defparam k.C = '{1, 0, 0, 0}; assign e1 = 4'b1000; endmodule
module t_o9(input clk, input a, b, c, output logic [0:3] y1, e1); function automatic logic f(logic [0:3] x = '{1, 0, 0, 0}); return x[0]; endfunction assign y1 = f(); assign e1 = 1; endmodule
module t_o10(input clk, input a, b, c, output logic [0:3] y1, e1); logic [0:3] t; assign t = {a, b, c, a}; assign y1 = {t == '{1, 0, 0, 0}}; assign e1 = {t == 4'b1000}; endmodule
module t_o11(input clk, input a, b, c, output logic [0:3] y1, e1); initial y1 = '{1, 0, 0, 0}; always_ff @(posedge clk) y1 <= {y1[3], y1[0:2]}; initial e1 = 4'b1000; always_ff @(posedge clk) e1 <= {e1[3], e1[0:2]}; endmodule
module t_o12(input clk, input a, b, c, output logic [0:3] y1, e1); typedef enum logic [0:3] {A = 4'b1000, B = 4'b0100} s_t; s_t s; always_ff @(posedge clk) if (a) s <= A; else s <= B; assign y1 = s; always_ff @(posedge clk) e1 <= {a, ~a, 2'b0}; endmodule

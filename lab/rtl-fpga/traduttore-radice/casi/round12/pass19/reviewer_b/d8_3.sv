
module ko(output [7:0] o, input [7:0] i); assign o = i; endmodule
module t_q11(input clk, input [3:0] a, output logic [7:0] y1, e1); ko k(.o(y1), .i({>>{a}})); assign e1 = {a, 4'b0}; endmodule
module t_q12(input clk, input [3:0] a, output logic [7:0] y1, e1); typedef logic [7:0] b_t; assign y1 = b_t'({<<{a}}); assign e1 = {a[0], a[1], a[2], a[3], 4'b0}; endmodule
module t_q13(input clk, input [7:0] a, output logic [3:0] y1, e1); assign y1 = 4'({<<{a}}); assign e1 = {a[0], a[1], a[2], a[3]}; endmodule
module t_q14(input clk, input [3:0] a, output logic [7:0] y1, e1); logic [7:0] m [2]; assign m = '{{<<{a}}, 8'h1}; assign y1 = m[0]; assign e1 = {a[0], a[1], a[2], a[3], 4'b0}; endmodule

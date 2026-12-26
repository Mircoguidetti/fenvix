module t_q1(input clk, input [3:0] a, output [7:0] y1, e1); function automatic [7:0] f(input [7:0] x); return x; endfunction assign y1 = f({<<{a}}); assign e1 = {a[0], a[1], a[2], a[3], 4'b0}; endmodule
module t_q2(input clk, input [3:0] a, output [7:0] y1, e1); function automatic [7:0] f(input [3:0] x); return {<<{x}}; endfunction assign y1 = f(a); assign e1 = {a[0], a[1], a[2], a[3], 4'b0}; endmodule
module t_q3(input clk, input [3:0] a, output logic [7:0] y1, e1); always_ff @(posedge clk) begin y1 <= {<<{a}}; e1 <= {a[0], a[1], a[2], a[3], 4'b0}; end endmodule
module t_q4(input clk, input [3:0] a, output logic [7:0] y1, e1); wire [7:0] t = {<<{a}}; assign y1 = t; assign e1 = {a[0], a[1], a[2], a[3], 4'b0}; endmodule
module t_q5(input clk, input [3:0] a, output logic [7:0] y1, e1); task t(input [7:0] x); y1 = x; endtask always_comb t({<<{a}}); assign e1 = {a[0], a[1], a[2], a[3], 4'b0}; endmodule
module t_q6(input clk, input [3:0] a, output logic [7:0] y1, e1); typedef struct packed {logic [7:0] x;} s; s v; assign v.x = {<<{a}}; assign y1 = v; assign e1 = {a[0], a[1], a[2], a[3], 4'b0}; endmodule
module t_q7(input clk, input [3:0] a, output logic [7:0] y1, e1); assign y1 = {>>{a, a[1:0]}}; assign e1 = {a, a[1:0], 2'b0}; endmodule
module t_q8(input clk, input [3:0] a, output logic [15:0] y1, e1); assign y1[11:4] = {<<{a}}; assign y1[3:0] = 0; assign y1[15:12] = 0; assign e1 = {4'b0, a[0], a[1], a[2], a[3], 8'b0}; endmodule

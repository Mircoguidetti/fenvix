//--
module kid(input clk, input [7:0] i, output logic [7:0] o); always_ff @(posedge clk) o <= i; endmodule
module t_sport(input clk, input [3:0] a, output [7:0] y1, output logic [7:0] y2); kid k(.clk, .i({<<{a}}), .o(y1)); always_ff @(posedge clk) y2 <= {<<{a}}; endmodule
module t_sfun(input clk, input [3:0] a, output logic [7:0] y1, e1); function automatic [7:0] f(input [7:0] x); return x; endfunction assign y1 = f({<<{a}}); assign e1 = {<<{a}}; endmodule
module t_slp(input clk, input a, output logic [15:0] y1, output logic [7:0] y2); localparam logic [7:0] K = {<<{4'b0011}}; logic [7:0] t; assign t = {<<{4'b0011}}; assign y1 = K; assign y2 = t; endmodule

module t_1(input clk, input [3:0] a, output o); localparam logic [3:0] T [2] = '{4'b1x00, 4'd2}; assign o = a inside {T}; endmodule
module t_2(input clk, input [3:0] a, output o); localparam logic [3:0] T [2] = '{4'b1?00, 4'd2}; assign o = a inside {T}; endmodule
module t_3(input clk, input [3:0] a, output o); localparam logic [3:0] T = 4'b1x00; assign o = a inside {T, 4'd2}; endmodule
module t_4(input clk, input [3:0] a, output o); localparam logic [3:0] T = 4'b1x00; assign o = a ==? T; endmodule
module t_5(input clk, input [3:0] a, output logic [1:0] o); always_comb case (a) 4'b1x00: o = 1; 4'b0100: o = 2; default: o = 3; endcase endmodule
module t_6(input clk, input [3:0] a, output logic [1:0] o); localparam logic [3:0] T = 4'b1x00; always_comb case (a) T: o = 1; 4'b0100: o = 2; default: o = 3; endcase endmodule
module t_7(input clk, input [3:0] a, output logic [1:0] o); localparam logic [3:0] T = 4'b1x00; always_comb casez (a) T: o = 1; 4'b0100: o = 2; default: o = 3; endcase endmodule
module t_8(input clk, input signed [7:0] a, output logic [1:0] o); always_comb case (a) inside [8'h80:8'hf0]: o = 1; 8'h05: o = 2; default: o = 3; endcase endmodule
module t_9(input clk, input [7:0] a, output logic [7:0] y); logic en = 1; logic [7:0] v = 9; always @* if (en) v = 3; assign y = v; endmodule
module t_a(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] v = 9; always @* v = 3; assign y = v; endmodule
module t_b(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] v; initial v = 9; always @* v = 3; assign y = v; endmodule
module t_c(input clk, input signed [7:0] a, output logic [1:0] o); always_comb begin o = 3; if (a inside {[8'h80:8'hf0]}) o = 1; end endmodule
module t_d(input clk, input signed [7:0] a, output logic [1:0] o); always_comb begin o = 3; if (!(a inside {8'hf0, 8'h01})) o = 1; end endmodule
module t_e(input clk, input [3:0] a, output o); localparam logic [3:0] X = 4'bxxxx; assign o = (a & X) == 0; endmodule
module t_f(input clk, input [3:0] a, input s, output o); wire [3:0] n = s ? 4'bxx00 : a; assign o = n == 4'b0000; endmodule
module t_g(input clk, input [3:0] a, output logic [1:0] o); function automatic logic [3:0] k(); return 4'b1x00; endfunction always_comb o = a == k() ? 1 : 2; endmodule
module t_h(input clk, input [3:0] a, output logic [1:0] o); typedef struct packed {logic [1:0] h, l;} s; localparam s P = '{h: 2'b1x, l: 0}; always_comb o = a == P ? 1 : 2; endmodule
module t_i(input clk, input [3:0] a, output logic [1:0] o); localparam logic [3:0] T [2] = '{4'b1x00, 4'd2}; always_comb o = a == T[0] ? 1 : 2; endmodule
module sb #(parameter logic [3:0] M = 0)(input [3:0] a, output [1:0] o); assign o = a == M ? 1 : 2; endmodule
module t_j(input clk, input [3:0] a, output logic [1:0] o); sb #(.M(4'b1x00)) u(a, o); endmodule
module t_k(input clk, input [3:0] a, output logic [1:0] o); always_comb o = {a, 1'b0} == {4'b1x00, 1'b0} ? 1 : 2; endmodule

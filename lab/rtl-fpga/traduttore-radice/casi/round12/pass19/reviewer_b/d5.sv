module t_p1(input clk, input [3:0] a, b, output logic [0:3][3:0] y1, e1, y2, e2); always_comb begin y1[0:3] = '{a, b, 4'd3, ~a}; e1 = {a, b, 4'd3, ~a}; y2 = 0; y2[1:2] = '{a, b}; e2 = {4'd0, a, b, 4'd0}; end endmodule
module t_p2(input clk, input a, b, c, output logic [0:2] y1, e1); typedef logic [0:2] t; function automatic t f(); return '{a, b, c}; endfunction assign y1 = f(); assign e1 = {a, b, c}; endmodule
module t_p3(input clk, input a, b, c, output logic [0:2] y1, e1); typedef logic [0:2] t; function automatic t f(t x); return x; endfunction assign y1 = f('{a, b, c}); assign e1 = {a, b, c}; endmodule
module t_p4(input clk, input a, b, c, output logic [0:2] y1, e1); typedef logic [0:2] t; assign y1 = t'{a, b, c}; assign e1 = {a, b, c}; endmodule
module t_p5(input clk, input a, b, c, output logic [0:2] y1, e1); localparam logic [0:2] K = '{1, 0, 0}; assign y1 = K ^ {a, b, c}; assign e1 = 3'b100 ^ {a, b, c}; endmodule
//--
module kp(input logic [0:2] i, output logic [2:0] o); assign o = i; endmodule
module t_p6(input clk, input a, b, c, output logic [2:0] y1, e1); kp k('{a, b, c}, y1); assign e1 = {a, b, c}; endmodule
module t_p7(input clk, input a, b, c, output logic [0:2] y1, e1); typedef struct packed {logic [0:2] v; logic x;} s_t; s_t s; assign s = '{v: '{a, b, c}, x: a}; assign y1 = s.v; assign e1 = {a, b, c}; endmodule
module t_p8(input clk, input a, b, c, output logic [0:2] y1, e1); logic [0:2] m [2]; always_ff @(posedge clk) begin m[1] <= '{a, b, c}; e1 <= {a, b, c}; end assign y1 = m[1]; endmodule
module t_p9(input clk, input a, b, c, output logic [0:2] y1, e1); logic [0:2] m [2]; assign m = '{'{a, b, c}, '{c, b, a}}; assign y1 = m[0]; assign e1 = {a, b, c}; endmodule
module t_p10(input clk, input a, b, c, output logic [0:2] y1, e1); logic [0:2] v = '{1, 1, 0}; assign y1 = v; assign e1 = 3'b110; endmodule
module t_p11(input clk, input a, b, c, output logic y1, e1); logic [0:2] v; assign v = {a, b, c}; typedef logic [0:2] t; assign y1 = v == t'{1, 0, 0}; assign e1 = {a, b, c} == 3'b100; endmodule
module t_p12(input clk, input a, b, c, output logic [0:3] y1, e1); assign y1 = '{2{a, b}}; assign e1 = {a, b, a, b}; endmodule
module t_p13(input clk, input a, b, c, output logic [0:3] y1, e1); always_comb begin case (a) 1: y1 = '{b, c, 0, 1}; default: y1 = '{0: 1, default: 0}; endcase e1 = a ? {b, c, 1'b0, 1'b1} : 4'b1000; end endmodule
module t_p14(input clk, input a, b, c, output logic [0:3] y1, e1); parameter logic [0:3] P [2] = '{'{1, 0, 0, 0}, '{0, 0, 1, 1}}; assign y1 = P[a]; assign e1 = a ? 4'b0011 : 4'b1000; endmodule
//--
module kq #(parameter logic [0:3] P = 0)(input a, output [3:0] o); assign o = P; endmodule
module t_p15(input clk, input a, b, c, output logic [3:0] y1, e1); kq #(.P('{1, 0, 0, 0})) k(a, y1); assign e1 = 4'b1000; endmodule
module t_p16(input clk, input [3:0] a, b, output logic [2:0][1:0][3:0] y1, e1); typedef struct packed {logic [1:0][3:0] v; logic [3:0] w;} s_t; s_t s; assign s = '{default: a}; assign y1 = s; assign e1 = {a, a, a}; endmodule
module t_p17(input clk, input [3:0] a, b, output logic [31:0] y1, e1); typedef struct packed {logic [3:0] v; logic [3:0] w;} s_t; s_t m [2][2]; always_comb begin m = '{default: '{default: '{default: a}}}; y1 = {m[0][0], m[0][1], m[1][0], m[1][1]}; e1 = {8{a}}; end endmodule
module t_p18(input clk, input [3:0] a, b, output logic [31:0] y1, e1); typedef struct packed {logic [3:0] v; logic [3:0] w;} s_t; s_t m [2][2]; always_comb begin m = '{default: a}; y1 = {m[0][0], m[0][1], m[1][0], m[1][1]}; e1 = {8{a}}; end endmodule
module t_p19(input clk, input [3:0] a, b, output logic [15:0] y1, e1); typedef struct packed {logic [3:0] v; int k; logic [3:0] w;} s_t; s_t s; always_comb begin s = '{int: 5, logic [3:0]: a}; y1 = {s.v, s.k[7:0], s.w}; e1 = {a, 8'd5, a}; end endmodule
module t_p20(input clk, input [3:0] a, b, output logic [15:0] y1, e1); logic [3:0] m [4]; int k; always_comb begin m = '{a, 4'd1, b, 4'd2}; m[1:2] = '{b, a}; y1 = {m[0], m[1], m[2], m[3]}; e1 = {a, b, a, 4'd2}; end endmodule
module t_p21(input clk, input [3:0] a, b, output logic [7:0] y1, e1); logic [3:0] p, q; assign '{p, q} = 0; assign y1 = {a, b}; assign e1 = {a, b}; endmodule

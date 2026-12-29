package pu; typedef struct {logic [7:0] a; logic v; logic [3:0] m [2];} u_t; typedef struct {real r; int i;} r_t; endpackage
module u_s import pu::*;(input logic clk, input u_t x, output u_t y); always_ff @(posedge clk) y <= x; endmodule
module u1 import pu::*;(input logic clk, input logic [7:0] a, output logic [7:0] q); u_t s [3], o [3]; for (genvar i = 0; i < 3; i++) begin assign s[i].a = a + i; assign s[i].v = a[i]; assign s[i].m[0] = a[3:0]; assign s[i].m[1] = a[7:4]; u_s u(clk, s[i], o[i]); end assign q = o[1].a ^ {o[2].m[1], o[0].m[0]}; endmodule
module u2 import pu::*;(input logic clk, input logic [7:0] a, output logic [7:0] q); u_t s; always_ff @(posedge clk) begin s.a <= a; s.v <= ^a; s.m[a[0]] <= a[3:0]; end assign q = s.v ? s.a : {s.m[0], s.m[1]}; endmodule
module u3 import pu::*;(input logic clk, input logic [7:0] a, output logic [7:0] q); r_t s; assign s.i = a; real z; assign z = a * 1.5; assign q = s.i; endmodule
module u4_s #(parameter real F = 1.5, parameter string N = "x")(input logic clk, input logic [7:0] a, output logic [7:0] q); localparam int K = int'(F * 4); always_ff @(posedge clk) q <= a + K; endmodule
module u4(input logic clk, input logic [7:0] a, output logic [7:0] q, r); u4_s u(clk, a, q); u4_s #(.F(2.25), .N("abc")) v(clk, a, r); endmodule
module u5(input logic clk, input logic [7:0] a, output logic [7:0] q); string s = "hello"; event ev; real tt; initial tt = 0; always_ff @(posedge clk) begin tt = tt + 1.0; q <= a; end endmodule
module u6(input logic clk, input logic [7:0] a, output logic [7:0] q); logic [7:0] dq [$]; always_ff @(posedge clk) begin dq.push_back(a); if (dq.size() > 3) q <= dq.pop_front(); end endmodule
module u7 import pu::*;(input logic clk, input logic [7:0] a, output u_t y); assign y.a = a; assign y.v = 1; assign y.m = '{a[3:0], a[7:4]}; endmodule
module u8 import pu::*;(input logic clk, input u_t x [2], output logic [7:0] y); assign y = x[0].a + x[1].m[1]; endmodule

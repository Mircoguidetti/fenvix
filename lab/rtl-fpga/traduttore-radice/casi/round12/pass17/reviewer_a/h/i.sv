module t_1(input clk, input [3:0] a, input [3:0] m [4], output o); assign o = a inside {m}; endmodule
module t_2(input clk, input [3:0] a, output o); localparam logic [3:0] T [3] = '{4'd1, 4'd5, 4'd9}; assign o = a inside {T}; endmodule
module t_3(input clk, input signed [3:0] a, input [3:0] m [2], output o, p); assign o = a inside {m}; assign p = a inside {m, 4'd3, [4'd8:4'd10]}; endmodule
module t_4(input clk, input signed [3:0] a, input signed [7:0] m [2], output o); assign o = a inside {m}; endmodule
module t_5(input clk, input [7:0] a, input [3:0] m [2], output o); assign o = a inside {m}; endmodule
module t_6(input clk, input [3:0] a, input [3:0] d, input [1:0] w, output logic o, p); logic [3:0] m [4]; always_ff @(posedge clk) begin m[w] <= d; o <= a inside {m}; end always_comb begin p = 0; if (a inside {m, 4'b1??0}) p = 1; end endmodule
module t_7(input clk, input [3:0] a, output o); localparam logic [3:0] T [2] = '{4'b1x0z, 4'd2}; assign o = a inside {T}; endmodule
module t_8(input clk, input [3:0] a, input [3:0] m [2][2], output o); assign o = a inside {m}; endmodule
module t_9(input clk, input [3:0] a, input [3:0] m [2][2], input b, output o); assign o = a inside {m[b]}; endmodule
module t_a(input clk, input [3:0] a, input [1:0][3:0] m, output o); assign o = a inside {m}; endmodule
module t_b(input clk, input [3:0] a, input [1:0][3:0] m, output o); assign o = a inside {m[0], m[1], [m[0]:m[1]]}; endmodule
module t_c(input clk, input [3:0] a, input [3:0] m [4], output logic o); always_ff @(posedge clk) begin o <= 0; for (int i = 0; i < 4; i++) if (a + 4'(i) inside {m}) o <= 1; end endmodule
module t_d(input clk, input [3:0] a, input [3:0] m [4], output logic o); always_comb begin logic [3:0] k [4]; k = m; k[1] = a + 1; o = a inside {k}; end endmodule
module t_e(input clk, input [79:0] a, input [79:0] m [3], output logic o); assign o = !(a inside {m}); endmodule
module t_f(input clk, input [3:0] a, input [3:0] m [4], output logic [1:0] o); always_comb case (1'b1) a inside {m}: o = 1; default: o = 2; endcase endmodule
module t_g(input clk, input [3:0] a, input [3:0] m [4], output logic [1:0] o); always_comb case (a) inside 4'd1, [4'd5:4'd7]: o = 1; 4'b1??0: o = 3; default: o = 2; endcase endmodule
module t_h(input clk, input [3:0] a, output logic o); typedef enum logic [3:0] {A=1,B=4,C=7} e; e x; assign x = e'(a); assign o = x inside {A, C}; endmodule

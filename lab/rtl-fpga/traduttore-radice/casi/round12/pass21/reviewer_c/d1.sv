module gate #(parameter EN = 1)(input [3:0] a, output [3:0] y); assign y = a & {4{EN}}; endmodule
module da #(parameter type T = logic)(input clk, input [3:0] x, output [3:0] o); gate #(.EN(T'(1))) u(x, o); endmodule
module db(input clk, input [3:0] x, output [3:0] o); gate #(.EN(1'b1)) u[1:0](x, {o}); endmodule
module mid #(parameter W = 1)(input [3:0] a, output [3:0] y); gate #(.EN(W)) u(a, y); endmodule
module dc(input clk, input [3:0] x, output [3:0] o); mid #(.W(1'b1)) u(x, o); endmodule
module dd(input clk, input [3:0] x, output [3:0] o); gate u(x, o); defparam u.EN = 1'b1; endmodule
module de(input clk, input [3:0] x, output [3:0] o); for (genvar i = 0; i < 1; i++) begin : g gate #(.EN(i == 0)) u(x, o); end endmodule
module df(input clk, input [3:0] x, output [3:0] o); gate #(.EN($bits(x) == 4)) u(x, o); endmodule
module dg(input clk, input [3:0] x, output [3:0] o); gate #(.EN("" == "")) u(x, o); endmodule
module gb #(parameter A = 8'hff, parameter B = A)(input [3:0] a, output [15:0] y); assign y = {B} + 16'd1; endmodule
module dh(input clk, input [3:0] x, output [15:0] o); gb #(.A(255)) u(x, o); endmodule
module sg #(parameter signed V = 5)(input signed [7:0] a, output y); assign y = a > V; endmodule
module di(input clk, input [7:0] x, output o); sg #(.V(8'd200)) u(x, o); endmodule
module rl #(parameter R = 2)(input [7:0] a, output [7:0] y); assign y = a + 8'(R * 2); endmodule
module dj(input clk, input [7:0] x, output [7:0] o); rl #(.R(2.5)) u(x, o); endmodule
module rm_ #(parameter R = 2)(input [7:0] a, output [7:0] y); assign y = a + 8'(5 / R); endmodule
module dk(input clk, input [7:0] x, output [7:0] o); rm_ #(.R(2.0)) u(x, o); endmodule
module bd(input clk, input [3:0] x, output [3:0] o); assign o = 0; endmodule
module dl(input clk, input [3:0] x, output [3:0] o, output [3:0] y); bd u(clk, x, o); assign y = 0; endmodule

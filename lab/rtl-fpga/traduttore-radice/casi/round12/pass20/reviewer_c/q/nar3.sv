module c #(parameter logic [15:0] P = 0)(output [15:0] o); assign o = P; endmodule
module m #(parameter logic [7:0] W = 1)(output [15:0] o); c #(.P(W * 8'd3)) u(o); endmodule
module t_nar3(input clk, input a, output [31:0] o); m #(100) x(o[15:0]); m #(7) y(o[31:16]); endmodule

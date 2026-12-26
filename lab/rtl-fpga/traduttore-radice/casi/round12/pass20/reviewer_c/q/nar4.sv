module c(input [15:0] p, output [15:0] o); assign o = p; endmodule
module t_nar4(input clk, input [7:0] a, output [15:0] o, q); c u(a + 8'd100, o); function [15:0] f(input [15:0] x); f = x; endfunction assign q = f(a * 8'd3); endmodule

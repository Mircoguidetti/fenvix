module c #(parameter logic [15:0] P = 0)(output [15:0] o); assign o = P; endmodule
module t_rd(input clk, input a, output [15:0] o); function automatic [7:0] f(input int x); return x * 2; endfunction c #(.P(f(100) + 8'd100)) u(o); endmodule

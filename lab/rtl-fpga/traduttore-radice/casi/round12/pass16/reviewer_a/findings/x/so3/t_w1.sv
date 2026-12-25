module t_w1(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] t; function [7:0] f(); return t + 1; endfunction always_comb begin o = f(); t = a; end endmodule

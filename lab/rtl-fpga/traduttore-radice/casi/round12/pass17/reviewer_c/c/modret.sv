module t(input [7:0] a, output logic [7:0] y); function [7:0] f(input [7:0] x); begin f = x; f[0] = 1; if (x[1]) f = f + 1; end endfunction assign y = f(a); endmodule

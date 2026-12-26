// rt1 return in nested loops
module t(input [7:0] a, output logic [7:0] g, h); function automatic [7:0] f(input [7:0] x); for (int i = 0; i < 2; i++) for (int j = 0; j < 4; j++) if (x[i * 4 + j]) return i * 4 + j; f = 8; endfunction assign g = f(a); always_comb begin h = 8; for (int i = 7; i >= 0; i--) if (a[i]) h = i; end endmodule

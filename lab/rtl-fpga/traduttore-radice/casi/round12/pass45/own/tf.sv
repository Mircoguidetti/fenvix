module f1(input [7:0] a, output [7:0] y); function automatic [7:0] f(input [7:0] a); f = 0; for (int i = 0; i < 9; i++) f[3'(i)] = a[i & 7] ^ i[3]; endfunction assign y = f(a); endmodule
module f2(input [7:0] a, output [7:0] y); function automatic [7:0] f(input [7:0] a); f = 0; for (int i = 0; i < 9; i++) f[i] = a[i & 7] ^ i[3]; endfunction assign y = f(a); endmodule
module f3(input [7:0] a, output [7:0] y); function automatic [7:0] f(input [7:0] a); int k; f = 0; k = 0; for (int i = 0; i < 8; i++) if (a[i]) begin f[k] = 1; k = k + 2; end endfunction assign y = f(a); endmodule
module f4(input [7:0] a, output [7:0] y); function automatic [7:0] f(input [7:0] a); f = 0; for (int i = 7; i >= -1; i--) f[i] = a[i & 7]; endfunction assign y = f(a); endmodule
module f5 #(parameter N = 8)(input [7:0] a, output [7:0] y, z); g #(8) u(a, y); g #(9) v(a, z); endmodule
module g #(parameter N = 8)(input [7:0] a, output [7:0] y); function automatic [7:0] f(input [7:0] a); f = 0; for (int i = 0; i < N; i++) f[i] = a[i & 7] ^ i[3]; endfunction assign y = f(a); endmodule
module f6(input [7:0] a, output [7:0] y); function automatic [7:0] f(input [7:0] a); f = 0; for (int i = 0; i < 12; i++) begin if (i == 8) break; f[i] = a[i & 7]; end endfunction assign y = f(a); endmodule
module f7(input [7:0] a, output [7:0] y); function automatic [7:0] f(input [7:0] a); f = 0; for (int i = 0; i < 12; i++) begin if (i > 8) continue; f[i] = a[i & 7]; end endfunction assign y = f(a); endmodule
module f8(input [7:0] a, output [7:0] y); function automatic [7:0] f(input [7:0] a); int k; k = 0; f = 0; for (int i = 0; i < 9; i++) f[k++] = a[i & 7]; endfunction assign y = f(a); endmodule
module f9(input [7:0] a, output [7:0] y); function automatic [7:0] f(input [7:0] a); int k; k = 0; f = 0; for (int i = 0; i < 8; i++) f[k++] = a[i & 7]; f[k] = 1; endfunction assign y = f(a); endmodule
module fa(input [7:0] a, output [7:0] y); function automatic [7:0] f(input [7:0] a); int k; k = 0; f = 0; for (int i = 0; i < 8; i++) begin f[k] = a[i & 7]; if (a[0]) k = i; else k = i + 1; end endfunction assign y = f(a); endmodule
module fb(input [7:0] a, output [7:0] y); function automatic [7:0] f(input [7:0] a); f = 0; for (int i = 0; i < 8; i++) begin int k; k = i + 1; if (k < 8) f[k] = a[i & 7]; end endfunction assign y = f(a); endmodule
module fc(input [7:0] a, output [7:0] y); function automatic [7:0] f(input [7:0] a); f = 0; for (int i = 0; i < 4; i++) f[2*i+1 -: 2] = a[2*i +: 2]; endfunction assign y = f(a); endmodule
module fd(input [7:0] a, output [7:0] y); function automatic [7:0] f(input [7:0] a); f = 0; for (int i = 0; i < 5; i++) f[2*i+1 -: 2] = a[2*i +: 2]; endfunction assign y = f(a); endmodule

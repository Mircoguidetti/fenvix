module t(input logic [7:0] a, output logic [3:0] y); function logic [3:0] f(input logic [7:0] v); logic [3:0] n = 0; for (int i=0;i<8;i++) n += v[i]; return n; endfunction assign y = f(a); endmodule

module t(input [15:0] a, input c, output logic [15:0] y); function automatic logic f(input int k, input [15:0] v); if (1) return v[k-1]; else return v[k+3]; endfunction assign y = f(0, a); endmodule

module t(input logic [7:0] v, output logic [3:0] o); function automatic logic [3:0] f(input logic [7:0] v); for (int k=0;k<8;k++) if (v[k]) return k; return 8; endfunction assign o = f(v); endmodule

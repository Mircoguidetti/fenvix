module t(input logic [7:0] x, output logic [3:0] y); always_comb begin logic [3:0] n = 0; for (int i=0;i<8;i++) n += x[i]; y = n; end endmodule

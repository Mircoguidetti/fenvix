module t(input clk, input [31:0] d, input [1:0] s, output logic [7:0] y); always_comb begin y = 0; for (int i=0;i<4;i++) if (s == i) y = d[(i+1)*8-1 -: 8]; end endmodule

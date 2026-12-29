module t(input clk, input [31:0] d, input [3:0] v, output logic [7:0] y); always_comb begin y = 0; for (int i=0;i<4;i++) if (v[i]) begin y = d[i*8 +: 8]; break; end end endmodule

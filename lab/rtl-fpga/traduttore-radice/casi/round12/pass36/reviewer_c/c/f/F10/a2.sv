module t(input logic [7:0] v, output logic [3:0] o); always_comb begin o = 8; for (int k=0;k<8;k++) if (v[k]) begin o = k; break; end end endmodule

module t(input logic [7:0] v, w, output logic [7:0] o); always_comb begin o = w; for (int k=0;k<8;k++) begin if (!v[k]) continue; o[k] = ~w[7-k]; end end endmodule

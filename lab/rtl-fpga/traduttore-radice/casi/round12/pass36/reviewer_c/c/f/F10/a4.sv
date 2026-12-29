module t(input logic [7:0] v, input logic e, output logic [3:0] o); always_comb begin o = 9; if (e) begin for (int k=0;k<8;k++) if (v[k]) begin o = k; break; end end else o = v[3:0]; end endmodule

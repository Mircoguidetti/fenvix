//# m3
module t(input clk, input [15:0] a, output logic [15:0] o, output logic [4:0] n); always_comb begin n = 0; o = '0; for (int i = 15; i >= 0; i--) if (a[i]) begin n = 5'(i); break; end for (int i = 0; i < 16; i++) begin if (!a[i]) continue; o[n[3:0] ^ i] = 1'b1; end end endmodule

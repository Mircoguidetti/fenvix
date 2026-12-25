module t(input clk, input [7:0] a, output logic [7:0] o); always_comb begin o = 0; for (int i=0;i<8;i++) begin if (i==3) continue; if (a[i]) o = o + 1; end end endmodule

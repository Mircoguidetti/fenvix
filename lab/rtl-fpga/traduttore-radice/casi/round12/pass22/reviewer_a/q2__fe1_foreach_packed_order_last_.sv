// fe1 foreach packed order last write wins
module t(input [7:0] a, output logic [3:0] g, h); always_comb begin g = 0; foreach (a[i]) if (a[i]) g = i; end
always_comb begin h = 0; for (int i = 7; i >= 0; i--) if (a[i]) h = i; end endmodule

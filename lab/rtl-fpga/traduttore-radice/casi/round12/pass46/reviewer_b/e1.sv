module e1 (input clk, input [7:0] a, output logic [7:0] q, output logic [7:0] r);
  always_ff @(posedge clk) begin int k = 0; for (int i = 0; i < 8; i++) if (a[i]) k = k + 1; q <= k; end
  always_comb begin int n = 0; for (int i = 0; i < 8; i++) n += a[i]; r = n; end
endmodule

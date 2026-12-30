module tq #(N=32) (input clk, input [N-1:0] v, input [N-1:0][$clog2(N)-1:0] pref, output logic [N-1:0] ok, output logic [N-1:0][$clog2(N)-1:0] slot);
 logic [N-1:0] taken;  // each request takes the first free place from the one that it prefers
 always_comb begin for (int i = 0; i < N; i++) taken[i] = 1'b0; ok = '0; slot = '0;
  for (int i = 0; i < N; i++) if (v[i]) for (int k = 0; k < N; k++) begin automatic logic [$clog2(N)-1:0] s = pref[i] + k; if (!taken[s]) begin taken[s] = 1'b1; ok[i] = 1'b1; slot[i] = s; break; end end end
endmodule

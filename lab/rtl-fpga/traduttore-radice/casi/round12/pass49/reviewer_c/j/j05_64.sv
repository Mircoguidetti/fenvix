//C j05 clk=2
// hash join table: S sets of 4 ways, P insertions a cycle with bypass, valid bits in 2-D, lookup with way mux; blocking state in the clocked process
module j05 #(parameter S = 64, P = 4, T = 12, L = $clog2(S))(input clk, rst_n, input [P-1:0] iv, input [P-1:0][T-1:0] ik, input [P-1:0][31:0] id, input [P-1:0][T-1:0] lk, output logic [P-1:0] h, output logic [P-1:0][31:0] ld, output logic [P-1:0] dr);
  logic [3:0] v [S]; logic [T-1:0] k [S][4]; logic [31:0] d [S][4];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int i = 0; i < S; i++) v[i] = '0; dr <= '0; end else begin dr <= '0;
    for (int p = 0; p < P; p++) if (iv[p]) begin automatic logic f = 0; automatic logic [L-1:0] s = ik[p][L-1:0] ^ ik[p][T-1 -: L];
      for (int w = 0; w < 4; w++) if (!f && v[s][w] && k[s][w] == ik[p]) begin d[s][w] = id[p]; f = 1; end
      for (int w = 0; w < 4; w++) if (!f && !v[s][w]) begin v[s][w] = 1; k[s][w] = ik[p]; d[s][w] = id[p]; f = 1; end
      dr[p] <= !f; end end
  always_comb for (int p = 0; p < P; p++) begin h[p] = 0; ld[p] = '0; for (int w = 0; w < 4; w++) if (v[lk[p][L-1:0] ^ lk[p][T-1 -: L]][w] && k[lk[p][L-1:0] ^ lk[p][T-1 -: L]][w] == lk[p]) begin h[p] = 1; ld[p] = d[lk[p][L-1:0] ^ lk[p][T-1 -: L]][w]; end end
endmodule

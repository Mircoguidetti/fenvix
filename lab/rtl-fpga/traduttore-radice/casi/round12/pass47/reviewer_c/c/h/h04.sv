// sparse index intersection 32 x 32, matches, prefix, compaction in a function, 2 streams
module h04 #(parameter int N = 32, K = 12) (input logic clk, rst_n, iv, input logic [N-1:0][K-1:0] ia, ib, input logic [N-1:0] va, vb, input logic [N-1:0][7:0] da, db, output logic ov, output logic [N-1:0][15:0] o, output logic [5:0] n);
  logic [N-1:0][N-1:0] mt; logic [N-1:0][4:0] sb; logic [N-1:0] hit;
  always_comb begin for (int i = 0; i < N; i++) begin hit[i] = 0; sb[i] = '0; for (int j = 0; j < N; j++) begin mt[i][j] = va[i] && vb[j] && ia[i] == ib[j]; if (mt[i][j]) begin hit[i] = 1; sb[i] = 5'(j); end end end end
  typedef logic [N-1:0][15:0] v_t; function automatic v_t pack(input v_t d, input logic [N-1:0] m, output logic [5:0] c); logic [5:0] k; k = '0; pack = '0; for (int i = 0; i < N; i++) if (m[i]) begin pack[k[4:0]] = d[i]; k++; end c = k; endfunction
  v_t pr; logic [5:0] nn; always_comb begin v_t t; for (int i = 0; i < N; i++) t[i] = da[i] * db[sb[i]]; pr = pack(t, hit, nn); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ov <= 0; o <= '0; n <= '0; end else begin ov <= iv; if (iv) begin o <= pr; n <= nn; end end
endmodule

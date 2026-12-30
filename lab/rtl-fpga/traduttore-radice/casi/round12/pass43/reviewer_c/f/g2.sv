// CAM / TLB 128 entries fully associative with pseudo LRU + 64x64 crossbar of 128 bit with rr priority
module xb #(parameter int N = 32, M = 32, W = 128) (input logic clk, rst_n, input logic [N-1:0] v, input logic [N-1:0][$clog2(M)-1:0] dst, input logic [N-1:0][W-1:0] d, output logic [N-1:0] r, output logic [M-1:0] ov, output logic [M-1:0][W-1:0] od, input logic [M-1:0] ordy);
 logic [M-1:0][N-1:0] rq, g; logic [M-1:0][$clog2(N)-1:0] ptr;
 always_comb begin rq = '0; for (int i = 0; i < N; i++) if (v[i]) rq[dst[i]][i] = 1'b1; end
 always_comb begin g = '0; for (int o = 0; o < M; o++) begin automatic logic f = 1'b0; for (int k = 0; k < N; k++) begin automatic logic [$clog2(N)-1:0] j = ptr[o] + k[$clog2(N)-1:0]; if (!f && rq[o][j]) begin g[o][j] = 1'b1; f = 1'b1; end end end end
 always_comb begin r = '0; for (int o = 0; o < M; o++) for (int i = 0; i < N; i++) if (g[o][i] && (ordy[o] || !ov[o])) r[i] = 1'b1; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ov <= '0; ptr <= '0; end else for (int o = 0; o < M; o++) if (ordy[o] || !ov[o]) begin ov[o] <= |g[o]; for (int i = 0; i < N; i++) if (g[o][i]) begin od[o] <= d[i]; ptr[o] <= $clog2(N)'(i) + 1'b1; end end
endmodule

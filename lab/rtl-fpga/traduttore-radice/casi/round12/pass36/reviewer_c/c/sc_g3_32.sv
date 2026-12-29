// crossbar and arbiter growing: N x N, W bits
module g3 #(parameter int N = 32, W = 64)(input logic clk, rst_n, input logic [N-1:0] v, input logic [N-1:0][$clog2(N)-1:0] dst, input logic [N-1:0][W-1:0] d, output logic [N-1:0] rdy, output logic [N-1:0] ov, output logic [N-1:0][W-1:0] od, input logic [N-1:0] ordy);
  logic [N-1:0][N-1:0] req, gnt; logic [N-1:0][$clog2(N)-1:0] ptr;
  always_comb begin gnt = '0; for (int o=0;o<N;o++) begin logic f; f = 0; for (int i=0;i<N;i++) req[o][i] = v[i] && dst[i] == o; for (int k=0;k<N;k++) begin logic [$clog2(N)-1:0] j; j = ptr[o] + k; if (!f && req[o][j]) begin gnt[o][j] = 1; f = 1; end end end end
  always_comb for (int i=0;i<N;i++) begin rdy[i] = 0; for (int o=0;o<N;o++) rdy[i] |= gnt[o][i] & (ordy[o] | ~ov[o]); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ov <= 0; ptr <= '0; end else for (int o=0;o<N;o++) if (ordy[o] | ~ov[o]) begin ov[o] <= |gnt[o]; for (int i=0;i<N;i++) if (gnt[o][i]) begin od[o] <= d[i]; ptr[o] <= i + 1; end end
endmodule

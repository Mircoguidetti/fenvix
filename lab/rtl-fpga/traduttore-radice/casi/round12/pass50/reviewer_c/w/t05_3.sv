`define SZ 3
// N x N crossbar with multicast by loops, last wins, 512 bits, plus per output FIFO of 2, structs
module t05 #(parameter int N = `ifdef SZ `SZ `else 4 `endif, W = 512) (input logic clk, rst_n, input logic [N-1:0] iv, input logic [N-1:0][N-1:0] dst, input logic [N-1:0][W-1:0] id, output logic [N-1:0] ir, ov, input logic [N-1:0] ordy, output logic [N-1:0][W-1:0] od);
  typedef struct packed { logic v; logic [$clog2(N)-1:0] src; logic [W-1:0] d; } b_t; b_t q [N][2]; b_t in [N]; logic [N-1:0][N-1:0] g; logic [N-1:0][$clog2(N)-1:0] rr; logic [N-1:0] fr;
  always_comb begin
    for (int o = 0; o < N; o++) begin fr[o] = !q[o][1].v; g[o] = '0; in[o] = '0;
      for (int k = 0; k < N; k++) begin automatic logic [$clog2(N)-1:0] i = $clog2(N)'((32'(rr[o]) + k) % N); if (iv[i] && dst[i][o] && fr[o] && !(|g[o])) begin g[o][i] = 1; in[o] = '{1'b1, i, id[i]}; end end end
    for (int i = 0; i < N; i++) begin ir[i] = 1; for (int o = 0; o < N; o++) if (dst[i][o] && !g[o][i]) ir[i] = 0; end
  end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin foreach (q[o, k]) q[o][k].v <= 0; rr <= '0; end else for (int o = 0; o < N; o++) begin
    if (in[o].v) rr[o] <= in[o].src + 1'b1;
    if (!q[o][0].v || ordy[o]) begin q[o][0] <= q[o][1].v ? q[o][1] : in[o]; q[o][1].v <= 0; end else if (in[o].v) q[o][1] <= in[o]; end
  always_comb for (int o = 0; o < N; o++) begin ov[o] = q[o][0].v; od[o] = q[o][0].d; end
endmodule

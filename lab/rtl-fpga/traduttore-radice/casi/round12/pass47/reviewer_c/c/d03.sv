// 32x32 crossbar, 128 bits, round robin per output, valid/ready, packed structs in unpacked arrays, function rr
package xb; typedef struct packed {logic [4:0] dst; logic last; logic [121:0] d;} pk_t; endpackage
module d03 import xb::*; #(parameter int N = 32) (input logic clk, rst_n, input pk_t i_d [N], input logic [N-1:0] i_v, output logic [N-1:0] i_r, output pk_t o_d [N], output logic [N-1:0] o_v, input logic [N-1:0] o_r);
  logic [N-1:0][N-1:0] rq, gt; logic [N-1:0][4:0] ptr; logic [N-1:0] lk; logic [N-1:0][4:0] ow;
  function automatic logic [N-1:0] rr(input logic [N-1:0] r, input logic [4:0] p); logic [N-1:0] m; m = r & ('1 << p); if (m == 0) m = r; return m & (~m + 1'b1); endfunction
  always_comb begin for (int o = 0; o < N; o++) for (int i = 0; i < N; i++) rq[o][i] = i_v[i] && i_d[i].dst == o; end
  always_comb for (int o = 0; o < N; o++) gt[o] = lk[o] ? rq[o] & (32'd1 << ow[o]) : rr(rq[o], ptr[o]);
  always_comb begin i_r = '0; for (int o = 0; o < N; o++) begin o_v[o] = |gt[o]; o_d[o] = '0; for (int i = 0; i < N; i++) if (gt[o][i]) begin o_d[o] = o_d[o] | i_d[i]; i_r[i] = o_r[o]; end end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ptr <= '0; lk <= '0; ow <= '0; end else for (int o = 0; o < N; o++) if (o_v[o] && o_r[o]) for (int i = 0; i < N; i++) if (gt[o][i]) begin lk[o] <= !i_d[i].last; ow[o] <= i; if (i_d[i].last) ptr[o] <= i + 1; end
endmodule

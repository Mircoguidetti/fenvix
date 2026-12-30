// compactor with write pointer that moves, array of struct, 32 lanes, FIFO of 64 with multi push, multi pop
package pk; typedef struct packed {logic [7:0] id; logic signed [15:0] v;} e_t; endpackage
module e03b import pk::*; #(parameter int L = 64) (input logic clk, rst_n, input logic [L-1:0] v, input e_t d [L], output logic rdy, input logic [2:0] pop, output e_t o [7], output logic [6:0] cnt);
  e_t f [128]; e_t c [L]; logic [6:0] n; logic [5:0] w, r; 
  always_comb begin c = '{default: '0}; n = 0; for (int i = 0; i < L; i++) if (v[i]) begin c[n[5:0]] = d[i]; n = n + 1; end end
  assign rdy = cnt <= 7'(64);
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin w <= 0; r <= 0; cnt <= 0; end else begin automatic logic [2:0] p = 7'(pop) > cnt ? cnt[2:0] : pop; automatic logic go = rdy && |v; if (go) begin for (int i = 0; i < L; i++) if (7'(i) < n) f[6'(w + i)] <= c[i]; w <= w + n[5:0]; end r <= r + 6'(p); cnt <= cnt + (go ? 7'(n) : 7'd0) - 7'(p); end
  always_comb for (int i = 0; i < 7; i++) o[i] = 7'(i) < cnt ? f[6'(r + i)] : '0;
endmodule

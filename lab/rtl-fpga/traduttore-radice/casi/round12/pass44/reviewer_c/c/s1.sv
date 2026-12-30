// ordinary styles that could wake false notes or stops
package sp; localparam int W = 12; typedef logic signed [W-1:0] sm_t; typedef struct packed {sm_t re; sm_t im;} iq_t; typedef enum {A0, A1, A2, A3} en_t; localparam sm_t K [0:3] = '{12'sh7ff, -12'sh123, 12'sd5, -12'sd2048};
 function automatic sm_t clip(input logic signed [W+5:0] v); localparam logic signed [W+5:0] MX = (1 <<< (W-1)) - 1; localparam logic signed [W+5:0] MN = -(1 <<< (W-1)); return v > MX ? MX[W-1:0] : v < MN ? MN[W-1:0] : v[W-1:0]; endfunction
 function automatic int clog(input int v); int r; r = 0; v = v - 1; while (v > 0) begin v = v >> 1; r++; end return r; endfunction endpackage
module s1 import sp::*; #(parameter int N = 6, parameter int AW = clog(N)) (input logic clk, rst_n, input logic vi, input iq_t xi, input logic [1:0] md, output iq_t yo, output logic vo, output logic [AW-1:0] pk, output logic [W:0] mag, output logic [15:0] ev, input logic [N-1:0] mask, output logic [N-1:0] msk_rev, output logic [7:0] pad, output logic par);
  iq_t dl [N]; logic signed [W+5:0] sr, si; en_t st, st_n; logic [AW-1:0] cnt; logic [W:0] mg [N];
  always_ff @(posedge clk or negedge rst_n) begin if (!rst_n) begin for (int i = 0; i < N; i++) dl[i] <= '{default: '0}; end else if (vi) begin dl[0] <= xi; for (int i = N-1; i > 0; i--) dl[i] <= dl[i-1]; end end
  always_comb begin sr = '0; si = '0; for (int i = 0; i < N; i++) begin automatic iq_t t = dl[i]; unique case (md) 2'd0: begin sr += t.re; si += t.im; end 2'd1: begin sr -= t.im; si += t.re; end 2'd2: begin sr += (18'(t.re) * K[i % 4]) >>> 11; si += (18'(t.im) * K[3 - i % 4]) >>> 11; end 2'd3: begin if (i[0]) continue; sr += t.re <<< 1; si += -t.im; end endcase end end
  always_ff @(posedge clk) yo <= '{re: clip(sr), im: clip(si)};
  function automatic logic [W:0] am(iq_t v); logic [W-1:0] a, b, h, l; a = v.re < 0 ? -v.re : v.re; b = v.im[W-1] ? ~v.im + 1'b1 : v.im; {h, l} = a > b ? {a, b} : {b, a}; return h + (l >> 2) + (l >> 3); endfunction
  always_comb foreach (mg[i]) mg[i] = am(dl[i]);
  always_comb begin mag = '0; pk = '0; for (int unsigned i = 0; i < N; i++) if (mask[i] && mg[i] > mag) begin mag = mg[i]; pk = AW'(i); end end
  always_comb begin st_n = st; case (st) A0: if (vi) st_n = A1; A1: st_n = cnt == N-1 ? A2 : A1; A2: st_n = md == 0 ? A3 : A0; A3: st_n = en_t'(0); endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= A0; cnt <= '0; vo <= 1'b0; ev <= '0; end else begin st <= st_n; vo <= st == A2; if (st != A1) cnt <= '0; else if (cnt < N-1) cnt <= cnt + 1; ev[st] <= ~ev[st]; ev[8 +: 4] <= ev[8 +: 4] + 4'(st == A3); ev[15-:2] <= {ev[14], par}; end
  always_comb for (int i = 0; i < N; i++) msk_rev[N-1-i] = mask[i]; assign pad = {{(8-AW){1'b0}}, pk}; assign par = ^{mask, pk, cnt};
endmodule

// packet DMA with nested generate for lanes, interface array of modports w/ generate, struct containing arrays, enum arrays, 2-state types, byte/shortint/longint, const functions with string-free asserts
interface st_if #(parameter int W = 32); logic [W-1:0] d; logic [W/8-1:0] k; logic v, r, l; modport tx (output d, k, v, l, input r); modport rx (input d, k, v, l, output r); endinterface
package mp; typedef struct packed {shortint a; byte b; bit [2:0][3:0] n;} hdr_t; typedef enum bit [1:0] {H, P, C, X} ph_e; typedef struct packed {ph_e ph; bit [15:0] len; hdr_t h;} ctx_t; endpackage
module merge import mp::*; #(parameter int N = 3, W = 32) (input bit clk, rst_n, st_if.rx s [N], st_if.tx m, output ctx_t cx, output int unsigned pk [N], output longint tot);
  bit [N-1:0] v, l, g, lk; bit [N-1:0][W-1:0] d; bit [N-1:0][W/8-1:0] k; bit [W-1:0] cs;
  for (genvar i = 0; i < N; i++) begin : p assign v[i] = s[i].v; assign l[i] = s[i].l; assign d[i] = s[i].d; assign k[i] = s[i].k; assign s[i].r = g[i] & m.r; always_ff @(posedge clk or negedge rst_n) if (!rst_n) pk[i] <= 0; else if (g[i] && m.r && v[i] && l[i]) pk[i] <= pk[i] + 1; end
  always_comb begin g = lk; if (lk == 0) begin g = v & -v; end end
  always_comb begin m.v = |(g & v); m.d = '0; m.k = '0; m.l = |(g & l); for (int i = 0; i < N; i++) if (g[i]) begin m.d |= d[i]; m.k |= k[i]; end if (cx.ph == C) m.d = m.d ^ cs; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin lk <= 0; cx <= '{ph: H, default: '0}; cs <= 0; tot <= 0; end else if (m.v && m.r) begin lk <= m.l ? '0 : g; tot <= tot + longint'(int'(m.d)); cs <= m.l ? '0 : cs + m.d;
      unique case (cx.ph) H: begin cx.h <= hdr_t'({m.d, 3'b101}); cx.ph <= m.l ? H : P; cx.len <= 0; end P: begin cx.len <= cx.len + 16'($countones(m.k)); if (m.l) cx.ph <= C; cx.h.n[cx.len[3:2] % 3] <= m.d[3:0]; end C: cx.ph <= cx.h.a < 0 ? X : H; X: begin cx.h.b <= cx.h.b - 8'sd3; if (cx.h.b < 0) cx.ph <= H; end endcase end
endmodule
module m2 import mp::*; (input bit clk, rst_n, input bit [2:0][31:0] d, input bit [2:0][3:0] k, input bit [2:0] v, l, output bit [2:0] r, output bit [31:0] od, output bit [3:0] ok, output bit ov, ol, input bit or_, output ctx_t cx, output int unsigned pk [3], output longint tot);
  st_if s [3] (); st_if m (); for (genvar i = 0; i < 3; i++) begin assign s[i].d = d[i]; assign s[i].k = k[i]; assign s[i].v = v[i]; assign s[i].l = l[i]; assign r[i] = s[i].r; end assign {od, ok, ov, ol} = {m.d, m.k, m.v, m.l}; assign m.r = or_;
  merge u (.clk, .rst_n, .s(s), .m(m), .cx, .pk, .tot); endmodule

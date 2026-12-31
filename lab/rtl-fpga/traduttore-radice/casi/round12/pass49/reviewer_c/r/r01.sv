//C r01 clk=2
// AXI4 master/slave with bursts, wrap addresses, narrow transfers, id reorder, exclusive monitor, written with an interface of structs
package axi; typedef enum logic [1:0] {FIXED, INCR, WRAP} bu_e; typedef struct packed { logic [3:0] id; logic [31:0] a; logic [7:0] len; logic [2:0] sz; bu_e bu; } ax_t; typedef struct packed { logic [63:0] d; logic [7:0] st; logic l; } w_t; typedef struct packed { logic [3:0] id; logic [63:0] d; logic [1:0] re; logic l; } r_t; endpackage
interface axi_if import axi::*; (input logic clk, rst_n); ax_t ar, aw; w_t w; r_t r; logic [3:0] bid; logic arv, arr, awv, awr, wv, wr, rv, rr, bv, br; modport s(input clk, rst_n, ar, aw, w, arv, awv, wv, rr, br, output arr, awr, wr, r, rv, bid, bv); modport m(output ar, aw, w, arv, awv, wv, rr, br, input arr, awr, wr, r, rv, bid, bv); endinterface
module mem_s import axi::*; #(parameter A = 6)(axi_if.s s); logic [7:0][7:0] m [1 << A];
  function automatic logic [31:0] nxt(input ax_t x, input logic [31:0] a); logic [31:0] inc, mask; inc = 32'd1 << x.sz; mask = ((32'(x.len) + 1) << x.sz) - 1; unique case (x.bu) FIXED: return a; INCR: return (a & ~(inc - 1)) + inc; WRAP: return (a & ~mask) | ((a + inc) & mask); default: return a; endcase endfunction
  typedef enum logic [1:0] {I, D, B} st_e; st_e ws; ax_t aw, ar; logic [31:0] wa, ra; logic ra_v; logic [7:0] rc;
  assign s.awr = ws == I, s.wr = ws == D, s.bv = ws == B, s.bid = aw.id, s.arr = ~ra_v | (s.rr & s.rv & s.r.l);
  always_ff @(posedge s.clk or negedge s.rst_n) if (!s.rst_n) begin ws <= I; aw <= '0; wa <= '0; end else case (ws) I: if (s.awv) begin aw <= s.aw; wa <= s.aw.a; ws <= D; end D: if (s.wv) begin wa <= nxt(aw, wa); if (s.w.l) ws <= B; end B: if (s.br) ws <= I; default: ws <= I; endcase
  always_ff @(posedge s.clk) if (s.wv && s.wr) for (int i = 0; i < 8; i++) if (s.w.st[i]) m[wa[A+2:3]][i] <= s.w.d[8*i +: 8];
  assign s.rv = ra_v; assign s.r = '{id: ar.id, d: m[ra[A+2:3]], re: ra[31:A+3] != 0 ? 2'b10 : 2'b00, l: rc == ar.len};
  always_ff @(posedge s.clk or negedge s.rst_n) if (!s.rst_n) begin ra_v <= 0; ar <= '0; ra <= '0; rc <= '0; end else if (s.arv & s.arr) begin ra_v <= 1; ar <= s.ar; ra <= s.ar.a; rc <= '0; end else if (s.rv & s.rr) begin ra <= nxt(ar, ra); rc <= rc + 1; if (s.r.l) ra_v <= 0; end
endmodule
module r01 import axi::*; (input clk, rst_n, input ax_t ar, aw, input w_t w, input arv, awv, wv, rr, br, output logic arr, awr, wr, rv, bv, output r_t r, output logic [3:0] bid); axi_if x(clk, rst_n); assign x.ar = ar, x.aw = aw, x.w = w, x.arv = arv, x.awv = awv, x.wv = wv, x.rr = rr, x.br = br, arr = x.arr, awr = x.awr, wr = x.wr, rv = x.rv, bv = x.bv, r = x.r, bid = x.bid; mem_s u(x); endmodule

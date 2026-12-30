// tensor core: commands from a queue, weights in two banks, 8 dot units of 8, accumulators, requant, output fifo; packages, interfaces, structs, enums
package tc; localparam int DL = 8, DW = 8, AD = 5; typedef logic signed [7:0] i8_t; typedef logic signed [23:0] acc_t;
  typedef enum logic [1:0] {OP_LDW, OP_MAC, OP_OUT, OP_NOP} op_e; typedef struct packed { op_e op; logic bank, first; logic [AD-1:0] waddr, len; logic [4:0] sh; } cmd_t; typedef struct packed { logic v, last, first; logic bank; logic [AD-1:0] a; } ctl_t;
  function automatic acc_t dot(input i8_t [DL-1:0] a, input i8_t [DL-1:0] b); dot = '0; for (int i = 0; i < DL; i++) dot += acc_t'(a[i]) * acc_t'(b[i]); endfunction
  function automatic i8_t rq(input acc_t x, input logic [4:0] s); acc_t r; r = (x + (s == 0 ? 24'sd0 : 24'sd1 <<< (s - 5'd1))) >>> s; return r > 127 ? 8'sd127 : r < -128 ? -8'sd128 : i8_t'(r); endfunction endpackage
interface st_if #(parameter int W = 64); logic v, r; logic [W-1:0] d; modport src(output v, d, input r); modport snk(input v, d, output r); function automatic logic xfer(); return v & r; endfunction endinterface
module du import tc::*; (input logic clk, rst_n, input ctl_t c, input i8_t [DL-1:0] x, w, output acc_t acc, output logic done); acc_t p; ctl_t c1; always_ff @(posedge clk) if (c.v) p <= dot(x, w); always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin c1 <= '0; acc <= '0; done <= 0; end else begin c1 <= c; done <= c1.v & c1.last; if (c1.v) acc <= c1.first ? p : acc + p; end endmodule
module w03 import tc::*; (input logic clk, rst_n, cv, output logic cr, input cmd_t ci, input logic dv, output logic dr, input logic [63:0] dd, output logic ov, input logic ordy, output logic [63:0] od, output logic idle);
  cmd_t q [4], cur; logic [2:0] wp, rp; logic busy; logic [AD-1:0] n; ctl_t c, cq; st_if #(64) din (), dout (); logic [DW-1:0][63:0] wb [2][1 << AD]; logic [DW-1:0][63:0] wr; logic [2:0] wrow; i8_t [DL-1:0] xq; acc_t [DW-1:0] acc; logic [DW-1:0] done; logic [4:0] shq; logic outp;
  assign din.v = dv, din.d = dd, dr = din.r, ov = dout.v, od = dout.d, dout.r = ordy, cr = wp - rp != 3'd4, idle = !busy && wp == rp;
  always_ff @(posedge clk) if (cv & cr) q[wp[1:0]] <= ci; always_ff @(posedge clk or negedge rst_n) if (!rst_n) wp <= 0; else if (cv & cr) wp <= wp + 1;
  assign din.r = busy && (cur.op == OP_LDW || cur.op == OP_MAC && !outp);
  always_comb begin c = '0; if (busy && cur.op == OP_MAC && din.xfer()) c = '{v: 1, last: n == cur.len, first: n == 0 && cur.first, bank: cur.bank, a: cur.waddr + n}; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin busy <= 0; rp <= 0; n <= 0; cur <= '0; wrow <= 0; cq <= '0; end else begin cq <= c;
    if (!busy) begin if (wp != rp) begin cur <= q[rp[1:0]]; rp <= rp + 1; busy <= q[rp[1:0]].op != OP_NOP; n <= 0; wrow <= 0; end end
    else case (cur.op) OP_LDW: if (din.xfer()) begin wrow <= wrow + 1; if (&wrow) begin n <= n + 1; if (n == cur.len) busy <= 0; end end OP_MAC: if (din.xfer()) begin n <= n + 1; if (n == cur.len) busy <= 0; end default: if (!outp || ordy) busy <= 0; endcase end
  always_ff @(posedge clk) begin if (busy && cur.op == OP_LDW && din.xfer()) wb[cur.bank][cur.waddr + n][wrow] <= din.d; if (c.v) begin wr <= wb[c.bank][c.a]; xq <= din.d; end end
  for (genvar i = 0; i < DW; i++) begin : g du u (.clk, .rst_n, .c(cq), .x(xq), .w(wr[i]), .acc(acc[i]), .done(done[i])); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin outp <= 0; dout.d <= '0; shq <= 0; end else begin if (busy) shq <= cur.sh; if (busy && cur.op == OP_OUT && (!outp || ordy)) begin outp <= 1; for (int i = 0; i < DW; i++) dout.d[8*i +: 8] <= rq(acc[i], cur.sh); end else if (ordy) outp <= 0; end
  assign dout.v = outp;
endmodule
module t14 #(parameter T = 24) (input logic clk, rst_n, input logic [T-1:0] cv, output logic [T-1:0] cr, input tc::cmd_t ci, input logic [T-1:0] dv, output logic [T-1:0] dr, input logic [63:0] dd, output logic [T-1:0] ov, input logic [T-1:0] ordy, output logic [T-1:0][63:0] od, output logic idle);
  logic [T-1:0] id; for (genvar i = 0; i < T; i++) begin : t w03 u (.clk, .rst_n, .cv(cv[i]), .cr(cr[i]), .ci, .dv(dv[i]), .dr(dr[i]), .dd(dd ^ 64'(i)), .ov(ov[i]), .ordy(ordy[i]), .od(od[i]), .idle(id[i])); end assign idle = &id; endmodule

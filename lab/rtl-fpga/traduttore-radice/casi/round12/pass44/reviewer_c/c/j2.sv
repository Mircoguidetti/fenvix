// memory-mapped DMA channel array w/ struct-of-registers, 2D transfer, channel generate, weighted round robin, CRC32 wide, timeouts, sticky errors, func with struct return & nested calls
package dp; typedef struct packed {logic [23:0] src, dst; logic [9:0] xl, yl; logic signed [11:0] ss, ds; logic [1:0] w; logic en;} dsc_t; typedef struct packed {logic [23:0] s, d; logic [9:0] x, y; logic busy, done, err;} chs_t;
 function automatic logic [2:0] sz(logic [1:0] w); return 3'b001 << w; endfunction
 function automatic chs_t step(chs_t c, dsc_t d); chs_t n; n = c; if (c.x + 10'(sz(d.w)) >= d.xl) begin n.x = '0; n.y = c.y + 1; n.s = c.s + 24'(signed'(d.ss)); n.d = c.d + 24'(signed'(d.ds)); if (n.y == d.yl) begin n.busy = 0; n.done = 1; end end else begin n.x = c.x + 10'(sz(d.w)); end n.err = c.err | (d.w == 2'd3) | misal(c, d); return n; endfunction
 function automatic logic misal(chs_t c, dsc_t d); case (d.w) 0: return 0; 1: return c.s[0] | c.d[0]; default: return |c.s[1:0] || |c.d[1:0]; endcase endfunction
 function automatic logic [31:0] crc32(logic [31:0] c, logic [31:0] d); for (int i = 0; i < 32; i++) c = (c >> 1) ^ ((c[0] ^ d[i]) ? 32'hEDB88320 : 32'h0); return c; endfunction endpackage
module j2 import dp::*; #(parameter int NC = 3) (input logic clk, rst_n, input logic [NC-1:0] go, input dsc_t [NC-1:0] d, input logic [NC-1:0][1:0] wt, output logic mv, output logic [$clog2(NC)-1:0] mc, output logic [23:0] ms, md, input logic mr, input logic [31:0] rdat, output chs_t [NC-1:0] st, output logic [31:0] crc, output logic to);
  logic [NC-1:0] rq; logic [1:0] cr; logic [$clog2(NC)-1:0] cur; logic [6:0] tcnt; for (genvar i = 0; i < NC; i++) assign rq[i] = st[i].busy;
  function automatic logic [$clog2(NC)-1:0] nxt(logic [NC-1:0] r, logic [$clog2(NC)-1:0] c); nxt = c; for (int i = NC; i >= 1; i--) begin int k; k = int'(c) + i; if (k >= NC) k -= NC; if (r[k]) nxt = $clog2(NC)'(k); end endfunction
  assign mv = cur < NC && rq[cur]; assign mc = cur; assign ms = st[cur].s + 24'(st[cur].x); assign md = st[cur].d + 24'(st[cur].x); assign to = &tcnt;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= '0; cur <= '0; cr <= '0; crc <= '1; tcnt <= '0; end else begin
    for (int i = 0; i < NC; i++) if (go[i] && !st[i].busy && d[i].en) begin st[i] <= '{s: d[i].src, d: d[i].dst, busy: d[i].xl != 0 && d[i].yl != 0, done: d[i].xl == 0 || d[i].yl == 0, default: '0}; end
    if (mv && mr) begin st[cur] <= step(st[cur], d[cur]); crc <= crc32(crc, rdat); tcnt <= '0; if (cr >= wt[cur]) begin cr <= '0; cur <= nxt(rq, cur); end else cr <= cr + 1; end else begin if (!mv) begin cur <= nxt(rq, cur); cr <= '0; end else if (!to) tcnt <= tcnt + 1; end end
endmodule

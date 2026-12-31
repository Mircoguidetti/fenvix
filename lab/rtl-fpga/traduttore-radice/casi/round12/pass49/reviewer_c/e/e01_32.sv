//C e01 clk=2
// tensor core: weight fetch, N x N array by instances of rows, vector of accumulators, activation, all with interfaces and typedef parameters
package tc; parameter int unsigned N = 32; typedef logic signed [7:0] i8; typedef logic signed [23:0] i24; typedef i8 [N-1:0] vec8; typedef i24 [N-1:0] vec24;
 typedef enum logic [1:0] {RELU, RELU6, LRELU, HSWISH} act_e; typedef struct packed { act_e act; logic [4:0] sh; i8 zp; i8 lo, hi; } cfg_t;
 function automatic i8 req(input i24 x, input cfg_t c); logic signed [24:0] t; t = 25'(x); case (c.act) RELU: if (t < 0) t = 0; RELU6: begin if (t < 0) t = 0; if (t > 25'(c.hi) <<< c.sh[2:0]) t = 25'(c.hi) <<< c.sh[2:0]; end LRELU: if (t < 0) t = t >>> 3; HSWISH: t = (t + (t >>> 2)) >>> 1; endcase
  if (c.sh != 0) t = (t + (25'sd1 <<< (c.sh - 5'd1))) >>> c.sh; t += 25'(c.zp); return t < 25'(c.lo) ? c.lo : t > 25'(c.hi) ? c.hi : i8'(t); endfunction
endpackage
interface colbus import tc::*; (input logic clk); vec24 s; logic [N-1:0] v; modport o(output s, v, input clk); modport i(input s, v, clk); endinterface
module row import tc::*; #(parameter int R = 0)(colbus.i u, colbus.o d, input i8 a, input logic av, input vec8 w, input logic [$clog2(N)-1:0] wsel, input logic we, input logic sw);
  vec8 w0, w1; i8 ap [N+1]; logic vp [N+1]; assign ap[0] = a, vp[0] = av;
  always_ff @(posedge u.clk) begin
    if (we && wsel == R) w0 <= w; if (sw) w1 <= w0;
    for (int c = 0; c < N; c++) begin ap[c+1] <= ap[c]; vp[c+1] <= vp[c]; d.s[c] <= $signed(u.s[c]) + (vp[c] ? 24'($signed(ap[c]) * $signed(w1[c])) : 24'sd0); d.v[c] <= vp[c]; end
  end
endmodule
module e01 import tc::*; (input logic clk, rst_n, input vec8 a, input logic [N-1:0] av, input vec8 w, input logic [$clog2(N)-1:0] wsel, input logic we, sw, input cfg_t cfg, input logic [3:0] ra, wa, input logic acw, ace, output vec8 y, output logic yv);
  colbus b [N+1] (clk); assign b[0].s = '0, b[0].v = '0;
  for (genvar r = 0; r < N; r++) begin : g row #(r) u(b[r], b[r+1], a[r], av[r], w, wsel, we, sw); end
  vec24 mem [16]; vec24 rq; logic v1;
  always_ff @(posedge clk) begin rq <= mem[ra]; if (acw) for (int c = 0; c < N; c++) mem[wa][c] <= ace ? 24'($signed(rq[c]) + $signed(b[N].s[c])) : b[N].s[c]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin yv <= 0; v1 <= 0; y <= '0; end else begin v1 <= acw; yv <= v1; for (int c = 0; c < N; c++) y[c] <= req(rq[c], cfg); end
endmodule

`define FF(q, d, en) always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= '0; else if (en) q <= d;
package gp; virtual class fx #(parameter int I = 8, F = 8);
    typedef logic signed [I+F-1:0] t; typedef logic signed [2*(I+F)-1:0] w_t;
    static function automatic t mul(t a, t b); w_t p; p = w_t'(a) * w_t'(b); p += w_t'(1) <<< (F - 1); p >>>= F; return sat(p); endfunction
    static function automatic t sat(w_t x); localparam w_t MX = (w_t'(1) <<< (I + F - 1)) - 1; if (x > MX) return t'(MX); if (x < -MX - 1) return {1'b1, {(I+F-1){1'b0}}}; return t'(x); endfunction
  endclass
  virtual class arb #(parameter int N = 4); static function automatic logic [N-1:0] fix(logic [N-1:0] r); fix = '0; for (int i = 0; i < N; i++) if (r[i]) begin fix[i] = 1'b1; break; end endfunction endclass
  typedef struct packed { logic [3:0][7:0] lane; logic [3:0] vld; } beat_t; endpackage
module g01 import gp::*; (input logic clk, rst_n, en, input logic signed [15:0] a, b, input logic signed [11:0] c, d, input logic [6:0] r, input beat_t bi, input logic [1:0] sel, input logic [2:0] off, output logic signed [15:0] p, output logic signed [11:0] q, output logic [6:0] g, output beat_t bo, output logic [7:0] nib, output logic hit, output logic [2:0] cls);
  let mx(x, y) = (x > y) ? x : y;
  `FF(p, (fx#(8, 8)::mul(a, b)), en) `FF(q, (fx#(4, 8)::mul(c, d)), en) `FF(g, arb#(7)::fix(r & ~g), 1'b1)
  beat_t n; always_comb begin n = bo; for (int i = 0; i < 4; i++) if (bi.vld[i]) begin n.lane[sel + 2'(i)] = bi.lane[i]; n.vld[2'(sel + 2'(i))] = 1'b1; end n.lane[sel][off -: 1] ^= bi.vld[0]; end
  `FF(bo, n, en)
  assign nib = mx(bo.lane[sel][7:0], bo.lane[~sel][7:0]), hit = bo.lane[0] ==? 8'b1??0_??01;
  always_comb case (bo.lane[1]) inside [8'd0:8'd15]: cls = 0; 8'h10, 8'h20: cls = 1; 8'b1???_???1: cls = 2; [8'd100:8'd120]: cls = 3; default: cls = 4; endcase
  as1: assert property (@(posedge clk) disable iff (!rst_n) $onehot0(g));
endmodule

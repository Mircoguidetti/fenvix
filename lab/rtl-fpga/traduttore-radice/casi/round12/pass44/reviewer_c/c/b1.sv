// vector unit: masks, reductions, saturating ops, permute, tables, tasks
package vu_pkg;
  typedef enum logic [3:0] {VADD, VSUB, VMUL, VMAC, VMAX, VMIN, VSLL, VSRA, VREDS, VREDM, VPERM, VSLIDE, VMERGE, VABSD, VAVG, VCLIP} op_e;
  typedef struct packed { op_e op; logic sew; logic sgn; logic [1:0] vd, vs1, vs2; logic vm; logic [3:0] sh; } uop_t;
  typedef union packed { logic [63:0] raw; logic [7:0][7:0] b; logic [3:0][15:0] h; } vreg_t;
endpackage
module b1 import vu_pkg::*; (input wire clk, input wire rstn, input uop_t u, input wire v, input vreg_t ld, input wire ldv, input wire [1:0] lda, output vreg_t res, output reg resv, output logic [15:0] red, output logic sat);
  vreg_t vrf [0:3]; vreg_t a, b, d, r; uop_t uq; logic vq; logic [7:0] m; logic st;
  function automatic logic [8:0] sat8(input logic signed [9:0] x, input logic sg);
    if (sg) begin if (x > 10'sd127) return {1'b1, 8'h7f}; if (x < -10'sd128) return {1'b1, 8'h80}; end
    else begin if (x < 0) return {1'b1, 8'h00}; if (x > 255) return {1'b1, 8'hff}; end
    return {1'b0, x[7:0]};
  endfunction
  task automatic lane16(input logic [15:0] x, y, z, output logic [15:0] o, inout logic s);
    logic signed [32:0] p; logic signed [16:0] xs, ys;
    xs = uq.sgn ? {x[15], x} : {1'b0, x}; ys = uq.sgn ? {y[15], y} : {1'b0, y};
    o = '0;
    case (uq.op)
      VADD: o = x + y; VSUB: o = x - y;
      VMUL: begin p = xs * ys; o = p[15:0]; end
      VMAC: begin p = xs * ys + 33'(z); o = p[15:0]; if (p[32:16] != {17{p[15]}}) s = 1; end
      VMAX: o = xs > ys ? x : y; VMIN: o = xs < ys ? x : y;
      VSLL: o = x << y[3:0]; VSRA: o = xs >>> y[3:0];
      VABSD: o = xs > ys ? 16'(xs - ys) : 16'(ys - xs);
      VAVG: o = 16'((xs + ys + 17'sd1) >>> 1);
      VCLIP: begin p = (xs + (17'sd1 << uq.sh >> 1)) >>> uq.sh; if (p > 127) begin o = 127; s = 1; end else if (p < -128) begin o = 16'hff80; s = 1; end else o = p[15:0]; end
      default: o = x;
    endcase
  endtask
  always @* begin
    r = d; st = 1'b0;
    if (uq.sew) for (int i = 0; i < 4; i = i + 1) lane16(a.h[i], b.h[i], d.h[i], r.h[i], st);
    else begin
      unique case (uq.op) inside
        VADD, VSUB: for (int i = 0; i < 8; i++) begin logic [8:0] t; 
           t = sat8(uq.op == VADD ? (uq.sgn ? 10'(signed'(a.b[i])) + 10'(signed'(b.b[i])) : 10'(a.b[i]) + 10'(b.b[i])) : (uq.sgn ? 10'(signed'(a.b[i])) - 10'(signed'(b.b[i])) : 10'(a.b[i]) - 10'(b.b[i])), uq.sgn);
           r.b[i] = t[7:0]; st |= t[8]; end
        VPERM: for (int i = 0; i < 8; i++) r.b[i] = b.b[i] < 8 ? a.b[b.b[i][2:0]] : 8'h0;
        VSLIDE: r.raw = a.raw >> {uq.sh[2:0], 3'b0};
        [VMAX:VMIN]: for (int i = 0; i < 8; i++) r.b[i] = (uq.op == VMAX) ^ (uq.sgn ? $signed(a.b[i]) < $signed(b.b[i]) : a.b[i] < b.b[i]) ? a.b[i] : b.b[i];
        VMERGE: r.raw = a.raw;
        default: r.raw = a.raw ^ b.raw;
      endcase
      for (int i = 0; i < 8; i++) if (!uq.vm && !m[i]) r.b[i] = uq.op == VMERGE ? b.b[i] : d.b[i];
    end
  end
  always @* begin red = 0;
    if (uq.op == VREDS) foreach (a.b[i]) red = red + (uq.sgn ? {{8{a.b[i][7]}}, a.b[i]} : {8'h0, a.b[i]});
    else begin red = uq.sgn ? 16'h8000 : 16'h0; foreach (a.h[i]) if (uq.sgn ? $signed(a.h[i]) > $signed(red) : a.h[i] > red) red = a.h[i]; end end
  always_ff @(posedge clk or negedge rstn)
    if (!rstn) begin vq <= 0; uq <= '0; resv <= 0; sat <= 0; a <= '0; b <= '0; d <= '0; end
    else begin vq <= v; if (v) begin uq <= u; a <= (vq && uq.vd == u.vs1) ? r : vrf[u.vs1]; b <= (vq && uq.vd == u.vs2) ? r : vrf[u.vs2]; d <= vq && uq.vd == u.vd ? r : vrf[u.vd]; end
      resv <= vq; if (vq) sat <= sat | st; end
  always_ff @(posedge clk) begin if (ldv) vrf[lda] <= ld; if (vq) vrf[uq.vd] <= r; if (vq) res <= r; end
  always_ff @(posedge clk) if (vq && uq.vd == 0) for (int i = 0; i < 8; i++) m[i] <= r.b[i][0];
endmodule

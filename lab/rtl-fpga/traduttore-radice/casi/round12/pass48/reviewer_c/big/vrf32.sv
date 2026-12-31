interface vrf_if #(parameter L = 8, E = 32, A = 5); logic we, re; logic [A-1:0] wa, ra; logic [L*E/8-1:0] be; logic [L-1:0][E-1:0] wd, rd; modport m (output we, re, wa, ra, be, wd, input rd); modport s (input we, re, wa, ra, be, wd, output rd); endinterface
package v_pkg; typedef enum logic [3:0] {VADD, VSUB, VMUL, VAND, VOR, VXOR, VSLL, VSRL, VSRA, VMIN, VMAX, VMERGE, VSLIDE, VRGATHER} op_e; typedef enum logic [1:0] {E8, E16, E32} sew_e;
  typedef struct packed { op_e op; sew_e sew; logic sgn; logic [4:0] vd, vs1, vs2; logic [6:0] vl; logic vm; } uop_t; endpackage
module vrf #(parameter L = 8, E = 32, A = 5) (input logic clk, vrf_if.s p, vrf_if.s q);
  for (genvar i = 0; i < L; i++) begin : b logic [E/8-1:0][7:0] m [2**A];
    always_ff @(posedge clk) begin for (int k = 0; k < E/8; k++) if (p.we && p.be[i*E/8+k]) m[p.wa][k] <= p.wd[i][k*8+:8]; if (p.re) p.rd[i] <= m[p.ra]; if (q.re) q.rd[i] <= (p.we && p.wa == q.ra && &p.be[i*E/8+:E/8]) ? p.wd[i] : m[q.ra]; end end
endmodule
module alu import v_pkg::*; #(parameter E = 32) (input op_e op, input sew_e sew, input logic sgn, input logic [E-1:0] a, b, output logic [E-1:0] y);
  always_comb begin y = '0; unique case (sew)
    E8: for (int k = 0; k < 4; k++) y[k*8+:8] = one8(op, sgn, a[k*8+:8], b[k*8+:8]);
    E16: for (int k = 0; k < 2; k++) y[k*16+:16] = 16'(one32(op, sgn, sgn ? 32'($signed(a[k*16+:16])) : 32'(a[k*16+:16]), sgn ? 32'($signed(b[k*16+:16])) : 32'(b[k*16+:16]), 5'd15));
    default: y = one32(op, sgn, a, b, 5'd31); endcase end
  function automatic logic [7:0] one8(op_e o, logic s, logic [7:0] x, z); logic [2:0] sh = z[2:0]; case (o) VADD: return x + z; VSUB: return x - z; VMUL: return x * z; VAND: return x & z; VOR: return x | z; VXOR: return x ^ z; VSLL: return x << sh; VSRL: return x >> sh; VSRA: return $signed(x) >>> sh;
    VMIN: return s ? ($signed(x) < $signed(z) ? x : z) : (x < z ? x : z); VMAX: return s ? ($signed(x) > $signed(z) ? x : z) : (x > z ? x : z); default: return x; endcase endfunction
  function automatic logic [31:0] one32(op_e o, logic s, logic [31:0] x, z, logic [4:0] m); logic [4:0] sh = z[4:0] & m; case (o) VADD: return x + z; VSUB: return x - z; VMUL: return x * z; VAND: return x & z; VOR: return x | z; VXOR: return x ^ z; VSLL: return x << sh; VSRL: return x >> sh; VSRA: return $signed(x) >>> sh;
    VMIN: return s ? ($signed(x) < $signed(z) ? x : z) : (x < z ? x : z); VMAX: return s ? ($signed(x) > $signed(z) ? x : z) : (x > z ? x : z); default: return x; endcase endfunction
endmodule
module t import v_pkg::*; #(parameter L = 32, E = 32) (input logic clk, rst_n, input logic iv, input uop_t u, input logic [L*E/8-1:0] mask, input logic lw, input logic [4:0] la, input logic [L-1:0][E-1:0] ld, output logic [L-1:0][E-1:0] res, output logic rv);
  vrf_if #(L, E) p (), q (); vrf #(L, E) r (.clk, .p(p), .q(q)); uop_t u1, u2; logic v1, v2; logic [L-1:0][E-1:0] y, pm; logic [L*E/8-1:0] bm; logic [L*E/8-1:0] mk;
  assign p.re = iv, q.re = iv, p.ra = u.vs1, q.ra = u.vs2;
  for (genvar i = 0; i < L; i++) begin : g alu #(E) a (.op(u1.op), .sew(u1.sew), .sgn(u1.sgn), .a(q.rd[i]), .b(p.rd[i]), .y(y[i])); end
  always_comb begin pm = '0; case (u1.op) VSLIDE: pm = q.rd >> {p.rd[0][4:0], 3'b0}; VRGATHER: for (int i = 0; i < L; i++) pm[i] = p.rd[i] < L ? q.rd[p.rd[i][$clog2(L)-1:0]] : '0; VMERGE: for (int i = 0; i < L*E/8; i++) pm[i/(E/8)][(i%(E/8))*8+:8] = mk[i] ? p.rd[i/(E/8)][(i%(E/8))*8+:8] : q.rd[i/(E/8)][(i%(E/8))*8+:8]; default: pm = y; endcase end
  always_comb for (int i = 0; i < L*E/8; i++) bm[i] = (32'(i) >> u1.sew) < 32'(u1.vl) && (u1.vm || mk[i]);
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin v1 <= 0; v2 <= 0; u1 <= '0; u2 <= '0; mk <= '0; rv <= 0; res <= '0; end else begin v1 <= iv; v2 <= v1; u1 <= u; u2 <= u1; mk <= mask; rv <= v1; if (v1) for (int i = 0; i < L*E/8; i++) if (bm[i]) res[i/(E/8)][(i%(E/8))*8+:8] <= pm[i/(E/8)][(i%(E/8))*8+:8]; end
  assign p.we = lw | v2, p.wa = lw ? la : u2.vd, p.wd = lw ? ld : res, p.be = '1;
  assign q.we = 1'b0, q.wa = '0, q.wd = '0, q.be = '0;
endmodule

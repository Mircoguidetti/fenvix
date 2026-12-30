// systolic array 3x3 weight stationary, instances in arrays, signed saturation, structs through ports, interface array for the edges
package p; typedef struct packed {logic v; logic signed [7:0] d;} w_t; typedef struct packed {logic v; logic signed [19:0] s;} s_t; 
 function automatic logic signed [7:0] sat(input logic signed [19:0] x, input logic [2:0] sh); logic signed [19:0] r; r = (x + (sh == 0 ? 20'sd0 : 20'sd1 <<< (sh - 1))) >>> sh; if (r > 127) return 127; else if (r < -128) return -128; return r[7:0]; endfunction endpackage
interface ln; p::w_t w; logic ld; modport i(input w, ld); modport o(output w, ld); endinterface
module pe import p::*; (input logic ck, rn, ln.i l, ln.o r, input s_t u, output s_t d);
  logic signed [7:0] wt, wt_s;
  always_ff @(posedge ck or negedge rn) if (!rn) begin wt <= '0; wt_s <= '0; d <= '0; r.w <= '0; r.ld <= 0; end
   else begin r.w <= l.w; r.ld <= l.ld; if (l.ld) begin wt_s <= u.s[7:0]; d <= '{v: 1'b0, s: 20'(signed'(wt_s))}; end else begin wt <= wt_s; d.v <= u.v & l.w.v; if (l.w.v) d.s <= u.s + l.w.d * wt; else d.s <= u.s; end end
endmodule
module b03 import p::*; #(parameter N = 3) (input logic ck, rn, ld, input w_t [N-1:0] x, input s_t [N-1:0] top, input logic [2:0] sh, output logic signed [7:0] y [N], output logic [N-1:0] vo);
  ln h [N*(N+1)] (); s_t [N:0][N-1:0] v;
  assign v[0] = top;
  for (genvar i = 0; i < N; i++) begin : row assign h[i*(N+1)].w = x[i], h[i*(N+1)].ld = ld; for (genvar j = 0; j < N; j++) begin : col pe u (.ck, .rn, .l(h[i*(N+1)+j]), .r(h[i*(N+1)+j+1]), .u(v[i][j]), .d(v[i+1][j])); end end
  always_comb for (int j = 0; j < N; j++) begin y[j] = sat(v[N][j].s, sh); vo[j] = v[N][j].v; end
endmodule

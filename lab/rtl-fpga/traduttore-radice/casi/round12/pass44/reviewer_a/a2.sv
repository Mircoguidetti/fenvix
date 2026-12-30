// float add bf16-ish with leading zeros, wide lanes, generate; normalisation
package fp; typedef struct packed {logic s; logic [7:0] e; logic [6:0] m;} bf_t;
 function automatic logic [3:0] lzc(input logic [11:0] v); lzc = 12; for (int i=0;i<12;i++) if (v[i]) lzc = 4'(11-i); endfunction
 function automatic bf_t add(input bf_t a, b); logic [11:0] x,y,r; logic [7:0] d; bf_t h,l,o; logic [3:0] z; logic sub;
  if ({a.e,a.m} >= {b.e,b.m}) begin h=a; l=b; end else begin h=b; l=a; end
  d = h.e-l.e; x = {1'b0, |h.e, h.m, 3'b0}; y = {1'b0,|l.e,l.m,3'b0} >> (d>11?11:d); sub = h.s^l.s; r = sub ? x-y : x+y; z = lzc(r);
  o.s=h.s; if (r==0) o='0; else if (z==0) begin o.e=h.e+1; o.m=r[10:4]; end else if (h.e > z-1) begin o.e = h.e-(z-1); r = r << (z-1); o.m = r[9:3]; end else o='0; return o; endfunction
endpackage
module a2 import fp::*; #(parameter L=8)(input clk, input vld, input [$clog2(L)-1:0] sel, input bf_t [L-1:0] a, b, output bf_t [L-1:0] q, output bf_t red, output logic ov);
 bf_t [2*L-2:0] t; logic [3:0] vp;
 for (genvar i=0;i<L;i++) begin:g assign t[L-1+i] = add(a[i], b[(i+1)%L]); always_ff @(posedge clk) if (vld) q[i] <= t[L-1+i]; end
 for (genvar i=0;i<L-1;i++) begin:tr assign t[i] = add(t[2*i+1], t[2*i+2]); end
 always_ff @(posedge clk) begin vp <= {vp[2:0],vld}; if (vp[0]) red <= t[0]; else if (vp[1]) red <= q[sel]; ov <= vp[3]; end
endmodule

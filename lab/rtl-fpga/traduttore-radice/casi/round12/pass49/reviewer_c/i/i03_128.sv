//C i03 clk=2
// posit/minifloat fp8 dot product with LUT-free decode, N lanes, exact accumulator (Kulisch)
package fp8; typedef struct packed { logic s; logic [3:0] e; logic [2:0] m; } f8_t; typedef struct packed { logic s; logic signed [5:0] e; logic [3:0] m; logic nan, z; } u_t;
 function automatic u_t dec(input f8_t x); logic [1:0] l; dec.s = x.s; dec.nan = &{x.e, x.m}; dec.z = ~|{x.e, x.m}; if (x.e == 0) begin l = x.m[2] ? 1 : x.m[1] ? 2 : 3; dec.e = 6'sd1 - 6'(l); dec.m = {1'b0, x.m} << l; end else begin dec.e = 6'(x.e); dec.m = {1'b1, x.m}; end endfunction endpackage
module i03 import fp8::*; #(parameter N = 128, A = 48)(input clk, clr, en, input f8_t [N-1:0] a, b, output logic signed [A-1:0] acc, output logic [15:0] h, output logic nan);
  u_t ua [N], ub [N]; logic signed [6:0] e [N]; logic [7:0] p [N]; logic [N-1:0] s, nz; logic signed [A-1:0] t [N], sm; logic signed [A-1:0] st [$clog2(N)+1][N];
  always_comb for (int i = 0; i < N; i++) begin ua[i] = dec(a[i]); ub[i] = dec(b[i]); end
  always_ff @(posedge clk) begin nz <= '0; for (int i = 0; i < N; i++) begin e[i] <= ua[i].e + ub[i].e; p[i] <= ua[i].m * ub[i].m; s[i] <= ua[i].s ^ ub[i].s; nz[i] <= ~(ua[i].z | ub[i].z); end nan <= clr ? 0 : nan | (en & (|nans)); end
  logic [N-1:0] nans; always_comb for (int i = 0; i < N; i++) nans[i] = ua[i].nan | ub[i].nan;
  always_comb for (int i = 0; i < N; i++) begin t[i] = A'(p[i]) << (e[i] + 7'sd6); if (s[i]) t[i] = -t[i]; if (!nz[i]) t[i] = '0; end
  for (genvar i = 0; i < N; i++) assign st[0][i] = t[i];
  for (genvar l = 0; l < $clog2(N); l++) for (genvar i = 0; i < N >> (l+1); i++) assign st[l+1][i] = st[l][2*i] + st[l][2*i+1];
  assign sm = st[$clog2(N)][0];
  always_ff @(posedge clk) if (clr) acc <= '0; else if (en) acc <= acc + sm;
  always_comb begin logic [A-1:0] m; logic [5:0] k; m = acc[A-1] ? -acc : acc; k = '0; for (int i = 0; i < A; i++) if (m[i]) k = 6'(i); h = {acc[A-1], k[4:0], k >= 10 ? 10'(m >> (k - 10)) : 10'(m << (10 - k))}; end
endmodule

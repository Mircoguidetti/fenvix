//C d05 clk=2
// block floating point: N lanes, find the max exponent, align, add in a tree, normalise, round to even
package bf; typedef struct packed { logic s; logic [4:0] e; logic [9:0] m; } h_t; endpackage
module d05 import bf::*; #(parameter N = 128)(input clk, input h_t [N-1:0] a, b, input [N-1:0] m, output h_t r, output logic ov);
  logic [6:0] e [N]; logic [6:0] mx, mxq; logic [21:0] p [N]; logic [N-1:0] sg, sq; logic signed [40:0] al [N]; logic signed [40+$clog2(N):0] s, sq2; logic [6:0] mq2;
  always_comb begin mx = 0; for (int i = 0; i < N; i++) begin e[i] = m[i] & (|a[i].e) & (|b[i].e) ? 7'(a[i].e) + 7'(b[i].e) : 7'd0; if (e[i] > mx) mx = e[i]; end end
  always_ff @(posedge clk) begin mxq <= mx; for (int i = 0; i < N; i++) begin p[i] <= e[i] == 0 ? 0 : {1'b1, a[i].m} * {1'b1, b[i].m}; sq[i] <= a[i].s ^ b[i].s; al[i] <= '0; al[i] <= sq[i] ? -signed'({1'b0, p[i], 18'b0} >> (mxq - eq[i])) : signed'({1'b0, p[i], 18'b0} >> (mxq - eq[i])); eq[i] <= e[i]; end mq2 <= mxq; mq3 <= mq2; sq2 <= s; end
  logic [6:0] eq [N]; logic [6:0] mq3;
  always_comb begin s = 0; for (int i = 0; i < N; i++) s += al[i]; end
  logic [40+$clog2(N):0] ab, nm; logic [5:0] lz; logic signed [8:0] ne; logic [11:0] rm;
  always_comb begin ab = sq2 < 0 ? -sq2 : sq2; lz = 0; for (int i = 0; i <= 40+$clog2(N); i++) if (ab[i]) lz = 6'(40 + $clog2(N) - i); nm = ab << lz; ne = 9'(mq3) - 9'sd15 + 9'($clog2(N)) + 2 - 9'(lz);
    rm = {1'b0, nm[$left(nm) -: 11]} + 12'(nm[$left(nm)-11] & (nm[$left(nm)-12] | (|nm[$left(nm)-13:0]) | nm[$left(nm)-10])); if (rm[11]) begin rm >>= 1; ne++; end
    ov = ne >= 31; r = ab == 0 || ne <= 0 ? '0 : ov ? {sq2 < 0, 5'h1f, 10'h0} : {sq2 < 0, ne[4:0], rm[9:0]}; end
endmodule

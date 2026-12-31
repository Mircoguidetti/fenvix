module vit #(parameter K=SIZE, S=1<<(K-1), W=8, TB=16)(input logic clk, rst, v, input logic [1:0] r, output logic o, output logic [W-1:0] best);
  logic [W-1:0] pm [S]; logic [S-1:0] sv [TB]; logic [K-2:0] bs;
  function automatic logic [1:0] outp(input logic [K-1:0] x); outp = {^(x & K'(3'b111)), ^(x & K'(3'b101))}; endfunction
  function automatic logic [W-1:0] bm(input logic [1:0] a, b); bm = W'(a[0]^b[0]) + W'(a[1]^b[1]); endfunction
  always_ff @(posedge clk) if (rst) for (int s = 0; s < S; s++) pm[s] <= s == 0 ? 0 : 8'd32;
    else if (v) begin for (int s = 0; s < S; s++) begin automatic logic [K-2:0] p0 = (K-1)'(s << 1), p1 = (K-1)'((s << 1) | 1); automatic logic [W-1:0] a, b;
      a = pm[p0] + bm(outp({s[K-2], p0}), r); b = pm[p1] + bm(outp({s[K-2], p1}), r); if (a <= b) pm[s] <= a - best; else pm[s] <= b - best; sv[0][s] <= b < a; end
      for (int t = 1; t < TB; t++) sv[t] <= sv[t-1]; end
  always_comb begin best = '1; bs = 0; for (int s = 0; s < S; s++) if (pm[s] < best) begin best = pm[s]; bs = s[K-2:0]; end end
  always_comb begin automatic logic [K-2:0] x = bs; for (int t = 0; t < TB; t++) x = {x[K-3:0], sv[t][x]}; o = x[0]; end
endmodule

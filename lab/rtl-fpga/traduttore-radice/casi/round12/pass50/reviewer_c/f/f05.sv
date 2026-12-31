// sum of absolute differences + max pooling, with shift register of lines in SRL style, generate with if on parameter types, macro for log2, signed/unsigned by parameter, `$signed` on struct fields, wide OR trees
module pool #(parameter bit S = 1, parameter int W = 8, K = 4) (input logic [K-1:0][W-1:0] x, output logic [W-1:0] mx, mn, output logic [W+$clog2(K)-1:0] sm);
  always_comb begin mx = x[0]; mn = x[0]; sm = '0; foreach (x[i]) begin if (S ? $signed(x[i]) > $signed(mx) : x[i] > mx) mx = x[i]; if (S ? $signed(x[i]) < $signed(mn) : x[i] < mn) mn = x[i]; sm += S ? (W+$clog2(K))'($signed(x[i])) : (W+$clog2(K))'(x[i]); end end
endmodule
module f05 #(parameter int C = 8, L = 16) (input logic clk, en, sg, input logic [C-1:0][7:0] d, output logic [C-1:0][7:0] o, a, output logic [C-1:0][9:0] sad, output logic [11:0] tot);
  logic [C-1:0][7:0] ln [L]; logic [C-1:0][7:0] w [4]; always_ff @(posedge clk) if (en) begin ln[0] <= d; for (int i = 1; i < L; i++) ln[i] <= ln[i-1]; w[0] <= d; w[1] <= w[0]; w[2] <= ln[L-1]; w[3] <= w[2]; end
  for (genvar c = 0; c < C; c++) begin : g logic [7:0] m0, m1, n0, n1; logic [9:0] s0, s1; pool #(0) p (.x({w[3][c], w[2][c], w[1][c], w[0][c]}), .mx(m0), .mn(n0), .sm(s0)); pool #(1'b1, 8, 4) q (.x({w[3][c], w[2][c], w[1][c], w[0][c]}), .mx(m1), .mn(n1), .sm(s1));
    wire [9:0] av = sg ? 10'(($signed(s1) + 10'sd2 - $signed({1'b0, s1[9]})) >>> 2) : (s0 + 10'd2) >> 2; function automatic logic [7:0] ad(input logic [7:0] x, y); return x > y ? x - y : y - x; endfunction
    always_ff @(posedge clk) begin o[c] <= sg ? m1 : m0; a[c] <= av[7:0]; sad[c] <= 10'(ad(w[0][c], w[2][c])) + 10'(ad(w[1][c], w[3][c])) + 10'(sg ? 8'(m1 - n1) : 8'(m0 - n0)); end end
  always_comb begin tot = 0; foreach (sad[c]) tot += 12'(sad[c]); end
endmodule

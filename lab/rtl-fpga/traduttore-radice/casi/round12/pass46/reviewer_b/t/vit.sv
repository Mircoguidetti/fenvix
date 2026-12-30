module vit #(K=7, T=32, M=10) (input clk, rst, en, input [2:0] s0, s1, output logic b, output logic [K-2:0] best);
 localparam S = 1 << (K-1); logic [M-1:0] pm [S], pn [S]; logic [S-1:0] dec; logic [T-1:0] tb [S]; function automatic logic par(logic [K-1:0] x, y); return ^(x & y); endfunction
 function automatic logic [3:0] bm(logic [K-1:0] st, logic [2:0] a, b); return (par(st, 7'o171) ? 7 - a : a) + (par(st, 7'o133) ? 7 - b : b); endfunction
 always_comb begin for (int s=0;s<S;s++) begin automatic logic [M-1:0] x, y; x = pm[(s << 1) & (S-1)] + bm({1'(s >> (K-2)), (K-1)'((s << 1) & (S-1))}, s0, s1); y = pm[((s << 1) & (S-1)) | 1] + bm({1'(s >> (K-2)), (K-1)'(((s << 1) & (S-1)) | 1)}, s0, s1); dec[s] = $signed(y - x) < 0; pn[s] = dec[s] ? y : x; end best = 0; for (int s=1;s<S;s++) if ($signed(pm[s] - pm[best]) < 0) best = s; end
 always_ff @(posedge clk) if (rst) begin for (int s=0;s<S;s++) pm[s] <= s == 0 ? 0 : 64; end else if (en) begin pm <= pn; for (int s=0;s<S;s++) tb[s] <= {tb[((s << 1) & (S-1)) | dec[s]][T-2:0], 1'(s >> (K-2))}; b <= tb[best][T-1]; end
endmodule

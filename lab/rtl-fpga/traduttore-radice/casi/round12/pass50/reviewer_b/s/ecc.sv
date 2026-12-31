module ecc #(parameter K=SIZE, P=$clog2(K)+1)(input logic clk, input logic [K-1:0] d, input logic [K+P:0] flip, output logic [K-1:0] q, output logic se, de);
  localparam T = K + P;
  function automatic logic [T:1] place(input logic [K-1:0] x); int j; j = 0; place = '0; for (int i = 1; i <= T; i++) if ((i & (i-1)) != 0) begin if (j < K) place[i] = x[j]; j++; end endfunction
  function automatic logic [K-1:0] take(input logic [T:1] x); int j; j = 0; take = '0; for (int i = 1; i <= T; i++) if ((i & (i-1)) != 0) begin if (j < K) take[j] = x[i]; j++; end endfunction
  function automatic logic [P-1:0] syn(input logic [T:1] x); syn = '0; for (int p = 0; p < P; p++) for (int i = 1; i <= T; i++) if (i[p]) syn[p] ^= x[i]; endfunction
  function automatic logic [T:0] enc(input logic [K-1:0] x); logic [T:1] c; logic [P-1:0] s; c = place(x); s = syn(c); for (int p = 0; p < P; p++) c[1 << p] = s[p]; return {c, ^c}; endfunction
  logic [T:0] w, r; logic [P-1:0] s; logic [T:1] fix;
  always_ff @(posedge clk) begin w <= enc(d); r <= w ^ flip; end
  always_comb begin s = syn(r[T:1]); fix = r[T:1]; if (^r && s != 0 && s <= T) fix[s] = ~fix[s]; end
  always_ff @(posedge clk) begin q <= take(fix); se <= ^r; de <= ~^r & |s; end
endmodule

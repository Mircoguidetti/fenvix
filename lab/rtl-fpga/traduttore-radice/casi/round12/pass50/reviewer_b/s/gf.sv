module gf #(parameter N=SIZE, S=8)(input logic clk, rst, first, v, input logic [N-1:0][7:0] d, output logic [S-1:0][7:0] syn);
  function automatic logic [7:0] mul(input logic [7:0] a, b); logic [7:0] p; logic h; p = 0; for (int i = 0; i < 8; i++) begin if (b[i]) p ^= a; h = a[7]; a = a << 1; if (h) a ^= 8'h1d; end return p; endfunction
  function automatic logic [7:0] pw(input int e); logic [7:0] r; r = 8'h01; for (int i = 0; i < e; i++) r = mul(r, 8'h02); return r; endfunction
  for (genvar s = 0; s < S; s++) begin : g logic [7:0] n; localparam logic [7:0] A = pw(s);
    always_comb begin n = first ? 8'h0 : syn[s]; for (int i = N-1; i >= 0; i--) n = mul(n, A) ^ d[i]; end
    always_ff @(posedge clk) if (rst) syn[s] <= '0; else if (v) syn[s] <= n; end
endmodule

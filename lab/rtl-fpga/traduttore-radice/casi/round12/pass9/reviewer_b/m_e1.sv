// AES-like: S-box as a function with a case, 16 of them, MixColumns
module t(input clk, input [127:0] s, k, output logic [127:0] o);
  function automatic logic [7:0] sb(input logic [7:0] x); logic [7:0] y, p; begin p = x; y = 1; for (int i = 0; i < 7; i++) begin p = m(p, p); y = m(y, p); end sb = y ^ {y[6:0], y[7]} ^ {y[5:0], y[7:6]} ^ {y[4:0], y[7:5]} ^ {y[3:0], y[7:4]} ^ 8'h63; end endfunction
  function automatic logic [7:0] m(input logic [7:0] a, b); logic [7:0] r, t; r = 0; t = a; for (int i = 0; i < 8; i++) begin if (b[i]) r ^= t; t = {t[6:0], 1'b0} ^ (t[7] ? 8'h1b : 8'h0); end return r; endfunction
  logic [127:0] n; for (genvar i = 0; i < 2; i++) assign n[8*i+:8] = sb(s[8*i+:8]); assign n[127:16] = s[127:16];
  always_ff @(posedge clk) o <= n ^ k;
endmodule

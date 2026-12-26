// wb while/break/do
module t(input [7:0] a, output logic [7:0] g, h); always_comb begin int i; i = 0; g = 0; do begin g[i] = a[7 - i]; i++; end while (i < 8 && !a[7 - i]); end always_comb begin h = 0; h[0] = a[7]; for (int i = 1; i < 8; i++) begin if (a[7 - i]) break; h[i] = 0; end end endmodule

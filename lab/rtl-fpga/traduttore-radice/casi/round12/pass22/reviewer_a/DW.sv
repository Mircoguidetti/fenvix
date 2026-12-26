module t(input [7:0] a, output logic [7:0] g);
  always_comb begin int i; i = 0; g = 0; do begin g[i] = a[7 - i]; i++; end while (i < 8); end
endmodule

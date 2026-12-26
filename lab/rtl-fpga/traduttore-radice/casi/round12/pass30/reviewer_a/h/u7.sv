module u7(input clk, input [7:0] a, output logic [7:0] y, output logic [3:0] n);
  always_ff @(posedge clk) begin int k; k = 0; y <= 0; do begin if (a[k]) begin k += 2; continue; end if (k > 5) break; y[k] <= 1; k++; end while (k < 8); n <= 4'(k); for (int j = 0, m = 7; j < m; j++, m--) if (a[j] != a[m]) begin n[3] <= 1; break; end end
endmodule

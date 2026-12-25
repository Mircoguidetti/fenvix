module t01(input clk, input [7:0] a, b, output logic [7:0] x, y, output logic [3:0] w);
 integer i, j;
 always_comb begin x = 0; for (i = 0, j = 7; i < j; i++, j--) begin x[i] = a[j]; x[j] = b[i]; end y = 8'(i) + 8'(j); end
 always_comb begin int k; k = 0; w = 0; do begin w += a[k]; k++; end while (k < 8 && !b[k]); end
endmodule

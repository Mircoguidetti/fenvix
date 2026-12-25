module s04(input clk, input [7:0] a, b, output logic [7:0] x, y, z, output logic [3:0] w);
 integer i, j;
 always_comb begin x = 0; for (i = 0, j = 7; i < j; i++, j--) begin x[i] = a[j]; x[j] = b[i]; end y = 8'(i) + 8'(j); end
 always_comb begin : blk z = 0; for (int k = 0; k < 8; k++) begin : in if (a[k]) disable in; if (b[k]) disable blk; z = z + 8'(k); end z = ~z; end
 always_comb begin int k; k = 0; w = 0; do begin w += a[k]; k++; end while (k < 8 && !b[k]); end
endmodule

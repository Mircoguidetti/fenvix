module z13(input clk, input [3:0] a, output logic [3:0] q, r, output logic [1:0] k); // block-local statics & forever-loop with break
 always_comb begin k = 0; for (int i = 3; i >= 0; i--) begin if (a[i]) begin k = i; break; end end end always_comb begin automatic int j = 0; q = '0; while (j < 4) begin q[j] = a[3-j]; j++; end do begin j--; r[j] = ^(a >> j); end while (j > 0); end endmodule

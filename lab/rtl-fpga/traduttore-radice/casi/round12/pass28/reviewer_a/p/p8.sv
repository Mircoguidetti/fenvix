module p8(input [15:0] a, output logic [15:0] y);
 localparam logic [8:1] M = 8'b1000_0001; always_comb begin y = 0; for (int g = 0; g < 9; g++) if (M[g]) y[g] = a[g]; else y[g] = ~a[g]; end
endmodule

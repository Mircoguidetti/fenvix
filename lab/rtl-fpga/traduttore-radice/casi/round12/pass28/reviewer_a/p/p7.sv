module p7(input [15:0] a, output [15:0] y);
 localparam logic [8:1] M = 8'b1000_0001; for (genvar g = 0; g < 9; g++) begin : G assign y[g] = M[g] ? a[g] : ~a[g]; end assign y[15:9] = 0;
endmodule

module p6(input [15:0] a, output [15:0] y);
 localparam logic [8:1] M = 8'b1000_0001; for (genvar g = 1; g <= 8; g++) begin : G if (M[g-1]) assign y[g] = a[g]; else assign y[g] = ~a[g]; end assign y[0] = 0, y[15:9] = 0;
endmodule

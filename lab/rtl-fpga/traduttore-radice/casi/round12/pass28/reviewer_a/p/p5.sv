module p5(input [15:0] a, output [15:0] y);
 parameter [7:0] M = 8'b0000_0001; genvar g; for (g = 0; g < 16; g = g + 1) begin : G if (M[g]) assign y[g] = a[g]; else assign y[g] = ~a[g]; end
endmodule

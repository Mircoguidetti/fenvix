module gg(input [15:0] a, output [15:0] y, z, w);
 parameter [7:0] M = 8'b0101_0001; for (genvar g = 0; g < 16; g++) begin : G if (g < 8 && M[g]) assign y[g] = a[g]; else assign y[g] = ~a[g]; end
 for (genvar g = 0; g < 16; g++) begin : H localparam B = g < 8 ? M[g] : 1'b0; assign z[g] = B ^ a[g]; end
 for (genvar g = 0; g < 2; g++) begin : K for (genvar h = 0; h < 8; h++) begin : L if (g == 1 || M[h]) assign w[g*8+h] = a[h]; else assign w[g*8+h] = 0; end end
endmodule

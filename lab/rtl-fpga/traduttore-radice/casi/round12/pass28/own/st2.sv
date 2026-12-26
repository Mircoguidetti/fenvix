package offs; localparam int L [4] = '{3, 5, 2, 6};
function automatic int tot(int m); tot = 0; for (int j = 0; j < m; j++) tot += L[j]; endfunction endpackage
module bad import offs::*; (input clk, input [31:0] d, output logic [31:0] q);
for (genvar g = 0; g < 6; g++) begin : f localparam int B = tot(g); assign q[g] = d[g] ^ B[0]; end assign q[31:6] = 0;
endmodule

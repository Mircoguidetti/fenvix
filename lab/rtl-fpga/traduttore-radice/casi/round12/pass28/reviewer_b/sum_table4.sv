package offs; localparam int L [4] = '{3, 5, 2, 6};
function automatic int tot(int m); tot = 0; for (int j = 0; j < 4; j++) if (j < m) tot += L[j]; endfunction endpackage
module sum_table4 import offs::*; (input clk, input [tot(4)-1:0] d, output logic [tot(4)-1:0] q);
for (genvar g = 0; g < 4; g++) begin : f localparam int B = tot(g); always_ff @(posedge clk) q[B +: L[g]] <= d[B +: L[g]] + 1; end
endmodule

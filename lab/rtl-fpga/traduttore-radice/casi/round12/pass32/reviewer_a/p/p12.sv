// p12 loop with break guard
module t(input clk, input [6:0] i, input [99:0] f, output logic [3:0] q); always_comb begin q = 0; for (int k = 0; k < 4; k++) q[k] = (i + k < 100) ? f[i + k] : 1'b0; end endmodule

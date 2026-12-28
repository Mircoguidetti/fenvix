// a20 generate copies, one quiet
module t(input clk, input [1:0] a, input [15:0] c, output reg [15:0] y [0:1]); for (genvar g = 0; g < 2; g++) begin wire w = a[g] & (g ? 1'b1 : !a[g]); always @(w) y[g] = c; end endmodule

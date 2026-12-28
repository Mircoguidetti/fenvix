// p2 a wide concat index guarded by && in an if
module t(input clk, input [6:0] i, input [99:0] f, input en, output logic q); always_ff @(posedge clk) if (en && i < 100 && f[i]) q <= ~q; endmodule

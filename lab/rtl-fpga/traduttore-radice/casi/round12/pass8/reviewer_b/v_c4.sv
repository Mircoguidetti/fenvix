module t(input clk, input [31:0] a, output logic [126:0] y); always_ff @(posedge clk) y <= 127'(65'({64'hffff_ffff_ffff_ffff, a})); endmodule

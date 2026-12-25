module r_nonconst(input clk, rst_n, input [3:0] d, i, output logic [3:0] q); always_ff @(posedge clk or negedge rst_n) if (~rst_n) q <= i; else q <= q ^ d; endmodule

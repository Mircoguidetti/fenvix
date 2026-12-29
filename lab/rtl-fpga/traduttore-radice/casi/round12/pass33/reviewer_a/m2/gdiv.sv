module t(input clk, input [23:0] n, input [11:0] d, input [23:0] q, input [11:0] r, output logic ok); always_ff @(posedge clk) ok <= q*d + r == n && r < d; endmodule

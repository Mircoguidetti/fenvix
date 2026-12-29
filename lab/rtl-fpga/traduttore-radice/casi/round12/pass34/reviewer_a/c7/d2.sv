module t(input clk, input [3:0] d, output logic [3:0] q, output logic [7:0] n); always_ff @(posedge clk) begin if (d[0]) $display("%d %d", ++n, d); q <= n[3:0] ^ d; end endmodule

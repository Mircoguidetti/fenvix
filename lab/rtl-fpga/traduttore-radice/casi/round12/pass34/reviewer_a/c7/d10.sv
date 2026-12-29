module t(input clk, input [3:0] d, output logic [3:0] q, output logic [7:0] n); always_ff @(posedge clk) begin $fatal(0, "%d", d[n[1:0]]); q <= n[3:0] ^ d; n<=n+1; end endmodule

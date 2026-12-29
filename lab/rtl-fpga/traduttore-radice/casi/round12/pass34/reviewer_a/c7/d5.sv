module t(input clk, input [3:0] d, output logic [3:0] q, output logic [7:0] n); always_ff @(posedge clk) begin $write("%0d", (n = 8'(d) + 8'd1)); q <= n[3:0] ^ d; end endmodule

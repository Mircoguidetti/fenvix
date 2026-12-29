module s6(input clk, input [31:0] v, input [31:0][63:0] d, output logic [31:0][63:0] q, output logic [5:0] n);
 always_ff @(posedge clk) begin automatic int k = 0; q <= '0; for (int i = 0; i < 32; i++) if (v[i]) begin q[k] <= d[i]; k++; end n <= 6'(k); end // compaction
endmodule
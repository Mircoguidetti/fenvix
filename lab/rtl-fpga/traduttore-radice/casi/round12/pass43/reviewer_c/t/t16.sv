module t16(input clk, rst, input [3:0] push, input [3:0][7:0] d, output logic [2:0] n, output logic [3:0][7:0] o); // compaction with automatic index in ff
 always_ff @(posedge clk) begin automatic int k = 0; o <= '0; for (int i=0;i<4;i++) if (push[i]) begin o[k] <= d[i]; k++; end n <= k; if (rst) n <= 0; end endmodule

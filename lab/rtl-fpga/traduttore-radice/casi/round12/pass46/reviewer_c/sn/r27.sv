module r27(input clk, input [7:0] a, output logic [3:0] y); always_ff @(posedge clk) begin logic [3:0] k = 0; for (int i = 0; i < 8; i++) if (a[i]) k++; y <= k; end endmodule

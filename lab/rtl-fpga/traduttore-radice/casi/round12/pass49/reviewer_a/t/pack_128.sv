module t(input clk, input [128-1:0] v, input [128-1:0][7:0] d, input [128-1:0][6:0] s, output logic [128-1:0][7:0] q, output logic [7:0] n);
 logic [128-1:0][7:0] o; logic [7:0] srt [128]; int k, j; logic [7:0] key; always_comb begin o = '0; k = 0; for (int i = 0; i < 128; i++) if (v[i]) begin o[k] = d[i]; k++; end end
 always_ff @(posedge clk) begin q <= o; n <= k; end endmodule

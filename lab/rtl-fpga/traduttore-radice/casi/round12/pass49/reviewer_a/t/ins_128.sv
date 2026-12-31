module t(input clk, input [32-1:0][7:0] d, output logic [32-1:0][7:0] q);
 logic [7:0] s [32]; logic [7:0] key; always_comb begin int j; for (int i = 0; i < 32; i++) s[i] = d[i]; for (int i = 1; i < 32; i++) begin key = s[i]; for (j = i - 1; j >= 0; j--) begin if (s[j] <= key) break; s[j+1] = s[j]; end s[j+1] = key; end end
 always_ff @(posedge clk) for (int i = 0; i < 32; i++) q[i] <= s[i]; endmodule

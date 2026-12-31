module t(input clk, input [16-1:0][7:0] d, output logic [16-1:0][7:0] q);
 logic [7:0] s [16]; logic [7:0] key; always_comb begin int j; for (int i = 0; i < 16; i++) s[i] = d[i]; for (int i = 1; i < 16; i++) begin key = s[i]; for (j = i - 1; j >= 0; j--) begin if (s[j] <= key) break; s[j+1] = s[j]; end s[j+1] = key; end end
 always_ff @(posedge clk) for (int i = 0; i < 16; i++) q[i] <= s[i]; endmodule

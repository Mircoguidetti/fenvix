module o14_comb_for(input clk, input [7:0] a, output logic [3:0] q); logic [3:0] n; always_comb begin n = 0; for (int i = 0; i < 8; i++) n = n + a[i]; end always_ff @(posedge clk) q <= n; endmodule

module t(input clk, input [8:0] v, output logic m); logic [3:0] n; always_comb begin n = 0; for (int i=0;i<9;i++) n += v[i]; end always_ff @(posedge clk) m <= n == 4'd9; endmodule

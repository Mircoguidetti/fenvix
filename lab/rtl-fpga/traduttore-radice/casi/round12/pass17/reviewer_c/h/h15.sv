module t(input clk, input [7:0] d, output logic [7:0] o); logic [7:0] n; always_comb begin n = 0; foreach (d[i]) n[7-i] = d[i]; end always_ff @(posedge clk) o <= n; endmodule

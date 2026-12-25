module t(input clk, input [7:0] a, output logic [7:0] o[4]); logic [7:0] n[4]; always_comb begin n = o; n[a[1:0]] = a; end always_ff @(posedge clk) o <= n; endmodule

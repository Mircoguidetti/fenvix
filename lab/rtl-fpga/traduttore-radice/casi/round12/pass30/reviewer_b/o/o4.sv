// t - clk=2
module t(input clk, input [1:0] a, input s, input [7:0] d, output logic [7:0] q); logic [7:0] b [2][4]; logic r; always_ff @(posedge clk) begin r<=~r; b[r][a]<=d; end logic [7:0] v[4]; always_comb v = r ? b[0] : b[1]; assign q=v[a^{2{s}}]; endmodule

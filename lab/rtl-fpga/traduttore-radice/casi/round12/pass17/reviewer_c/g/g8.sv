module t(input clk, input [3:0] d, output logic [3:0] o); logic [3:0] a, b; always_comb begin b = a + 1; end always_comb a = d; always_ff @(posedge clk) o <= b; endmodule

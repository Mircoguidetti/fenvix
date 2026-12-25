module t(input clk, input [7:0] d, output logic [7:0] o); parameter int T [4] = '{3, 5, 7, 11}; always_ff @(posedge clk) o <= T[d[1:0]] * d; endmodule

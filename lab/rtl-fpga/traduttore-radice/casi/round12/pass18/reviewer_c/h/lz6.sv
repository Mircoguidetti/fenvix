module t(input clk, input [7:0] a, output logic [31:0] o, p); logic signed [31:0] z; always_comb begin z = 0; o = z ** -1 + 5; p = 7 % z + 5; end endmodule

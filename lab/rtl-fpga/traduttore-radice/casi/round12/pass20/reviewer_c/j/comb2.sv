module t_comb2(input clk, input [7:0] a, input s, output logic [7:0] o, p); always_comb begin o = 0; p = a; if (s) begin p = o + 1; o = p; end else o = p - 1; end endmodule

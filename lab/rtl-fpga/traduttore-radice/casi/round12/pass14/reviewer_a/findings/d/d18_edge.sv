module t(input clk, input [7:0] a, output logic [7:0] o); always_ff @(edge clk) o <= o + a; endmodule

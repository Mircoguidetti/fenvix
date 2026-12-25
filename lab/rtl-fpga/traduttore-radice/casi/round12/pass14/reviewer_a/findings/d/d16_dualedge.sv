module t(input clk, input [7:0] a, output logic [7:0] o, p); always_ff @(posedge clk) o <= a; always_ff @(negedge clk) p <= o + a; endmodule

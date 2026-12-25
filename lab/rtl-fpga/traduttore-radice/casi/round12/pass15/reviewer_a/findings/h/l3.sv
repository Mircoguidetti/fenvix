module t(input clk, f, input [2:0] p, input [7:0] a, d, output logic [7:0] o); always @(posedge clk or a) o <= a ^ d; endmodule

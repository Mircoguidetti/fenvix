module t_pastneg(input clk, input [7:0] a, output logic [7:0] o); always_ff @(posedge clk) o <= $past(a, 1, , @(negedge clk)); endmodule

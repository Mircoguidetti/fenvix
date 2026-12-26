module t_pf(input clk, input clk2, input [7:0] a, output logic [7:0] o, p); always_ff @(posedge clk) o <= $past(a); always_ff @(posedge clk2) p <= $past(a); endmodule

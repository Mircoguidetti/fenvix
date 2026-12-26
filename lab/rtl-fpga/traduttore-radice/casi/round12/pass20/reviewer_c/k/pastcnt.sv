module t_pastcnt(input clk, input [7:0] a, output logic [7:0] o); always_ff @(posedge clk) o <= $past(o) ^ $past(a, 3) ^ $fell(a); endmodule

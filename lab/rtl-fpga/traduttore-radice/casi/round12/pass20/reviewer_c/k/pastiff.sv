module t_pastiff(input clk, input e, input [7:0] a, output logic [7:0] o); always_ff @(posedge clk iff e) o <= $past(a); endmodule

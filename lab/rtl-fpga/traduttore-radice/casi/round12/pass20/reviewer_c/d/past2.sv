module t_past2(input clk, input [7:0] a, input en, output logic [7:0] o, p); always_ff @(posedge clk) begin o <= $past(a, 2); if (en) p <= $past(a) + 1; end endmodule

module t_past(input clk, input [7:0] a, input e, output logic [7:0] y); always_ff @(posedge clk) y <= $past(a, 2, e); endmodule

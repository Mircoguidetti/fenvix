module t_pastfe(input clk, input [7:0] a, output logic [7:0] o); always_ff @(posedge clk) foreach (o[i]) o[i] <= $stable(a[i]); endmodule

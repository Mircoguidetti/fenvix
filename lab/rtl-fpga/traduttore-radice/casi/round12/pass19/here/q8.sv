
module q8(input clk, input [3:0] a, output logic [3:0] y); always_ff @(posedge clk) foreach (a[i]) y[i] <= $changed(a[i]) | $sampled(a[i]); endmodule

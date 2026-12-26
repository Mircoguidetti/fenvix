module top(input clk, input [7:0] a [3], output logic [7:0] y [3]); always_ff @(posedge clk) for (int i=0;i<3;i++) y[i] <= a[2-i] + i; endmodule

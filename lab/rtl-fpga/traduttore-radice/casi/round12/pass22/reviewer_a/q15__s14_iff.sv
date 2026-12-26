// s14 iff
module t(input clk, input [7:0] a, output logic [7:0] g, h); always_ff @(posedge clk iff a[0]) g <= a; always_ff @(posedge clk) if (a[0]) h <= a; endmodule

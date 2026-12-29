module q2(input logic clk, input logic [8:1][3:0] a, input logic [2:0] i, output logic [3:0] y, output logic [8:1][3:0] z); always_comb y=a[i+1]; always_ff @(posedge clk) z[i+1]<=a[8-i]; endmodule

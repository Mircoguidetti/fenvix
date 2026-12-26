module up1(input clk, input [5:0] i, input [63:0] a, output logic [7:0] q, output logic [63:0] z); always_ff @(posedge clk) begin q <= a[i -: 8]; z[i +: 8] <= a[7:0]; end endmodule

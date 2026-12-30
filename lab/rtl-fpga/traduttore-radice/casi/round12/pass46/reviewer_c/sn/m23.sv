module m23(input clk, input [1:0][7:0] a, output logic [15:0] y); // mixed operators with ?: of different sign, compound assignment to a slice
always_ff @(posedge clk) begin y[7:0] <= a[0][7] ? -a[0] : a[0]; y[15 -: 8] <= $signed(a[1]) >>> a[0][2:0]; end endmodule

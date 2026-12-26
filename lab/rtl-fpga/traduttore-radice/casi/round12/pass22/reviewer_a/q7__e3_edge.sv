// e3 edge
module t(input clk, input [7:0] a, output logic [7:0] g, h); always @(edge a[0]) g <= g + 1; always @(posedge a[0], negedge a[0]) h <= h + 1; endmodule

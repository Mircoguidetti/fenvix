// e4 posedge concat
module t(input clk, input [7:0] a, output logic [7:0] g, h); always @(posedge {a[0], a[1]}) g <= g + 1; always @(posedge a[1]) h <= h + 1; endmodule

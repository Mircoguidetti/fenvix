// e1 posedge of vector
module t(input clk, input [7:0] a, output logic [7:0] g, h); always @(posedge a) g <= g + 1; always @(posedge a[0]) h <= h + 1; endmodule

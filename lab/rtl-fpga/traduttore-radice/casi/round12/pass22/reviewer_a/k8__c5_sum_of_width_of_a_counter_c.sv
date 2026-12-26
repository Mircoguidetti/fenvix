// c5 sum of width of a counter compared, in a clocked process
module t(input clk, input [7:0] a, output logic [7:0] g, h); always_ff @(posedge clk) begin g <= type(g)'(g + a); h <= h + a; end endmodule

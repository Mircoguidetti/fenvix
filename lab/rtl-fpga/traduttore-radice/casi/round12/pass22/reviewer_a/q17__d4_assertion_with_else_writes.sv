// d4 assertion with else writes
module t(input clk, input [7:0] a, output logic [7:0] g, h); always_ff @(posedge clk) begin assert (a[0]) else g <= a; if (!a[0]) h <= a; end endmodule

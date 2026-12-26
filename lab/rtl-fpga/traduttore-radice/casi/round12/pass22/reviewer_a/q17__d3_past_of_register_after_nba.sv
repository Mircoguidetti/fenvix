// d3 past of register after nba
module t(input clk, input [7:0] a, output logic [7:0] g, h); logic [7:0] x, y; always_ff @(posedge clk) begin x <= a; y <= x; g <= $past(x); h <= y; end endmodule

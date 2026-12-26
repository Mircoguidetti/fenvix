// e4 same block names
module t(input clk, input [7:0] a, output logic [7:0] g, h); always_ff @(posedge clk) begin : b logic [7:0] x; x = a; g <= x; end always_comb begin : c logic [7:0] x; x = g; h = x; end endmodule

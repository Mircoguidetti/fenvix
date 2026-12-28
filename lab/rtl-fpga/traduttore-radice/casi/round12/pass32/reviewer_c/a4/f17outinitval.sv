module s(input clk, input logic [3:0] d, output logic [3:0] q); initial q = 4'd3; always_ff @(posedge clk) q <= d; endmodule
module t(input clk, input [3:0] a, output [3:0] o); logic [3:0] w; initial w = 4'd6; s u(.clk, .d(a), .q(w)); assign o = w; endmodule

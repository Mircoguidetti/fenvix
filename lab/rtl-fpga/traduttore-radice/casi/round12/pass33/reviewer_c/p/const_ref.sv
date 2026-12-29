module s(input clk, const ref logic [3:0] e, output logic [3:0] q); always_ff @(posedge clk) q <= e; endmodule
module t(input clk, input [3:0] d, output [3:0] o); logic [3:0] k = 4'd3; s u(.clk, .e(k), .q(o)); endmodule

module s(input clk, input logic [3:0] e = 4'd9, output logic [3:0] q); assign q = e; endmodule
module t(input clk, input [3:0] d, output logic [3:0] o); logic [3:0] v; initial v[1:0] = 0; always_ff @(posedge clk) v <= d; s u(.clk, .e(v), .q(o)); endmodule

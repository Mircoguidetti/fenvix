module s(input clk, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk) q <= d; endmodule
module r(input clk, input [3:0] e = 4'd9, output logic [3:0] z); logic [3:0] k; always_ff @(posedge clk) z <= e; endmodule
module t(input clk, input [3:0] a, output [3:0] o); wire [3:0] w; s u(.clk, .d(a), .q(w)); r v(.clk, .e(w), .z(o)); endmodule

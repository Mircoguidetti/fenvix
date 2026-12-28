package p; logic v; endpackage
module s(input clk, input logic e = 1'b1, output logic q); always_latch if (!clk) q = e; endmodule
module t(input clk, input d, output logic o, z); always_ff @(posedge clk) p::v <= d; s u(.clk, .e(p::v), .q(o)); assign z = p::v; endmodule

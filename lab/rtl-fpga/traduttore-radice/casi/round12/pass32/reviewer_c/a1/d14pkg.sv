package p; logic v = 1'b1; endpackage
module s(input clk, input d, output logic q); always_ff @(posedge clk) q <= d; endmodule
module t(input clk, input d, output logic o); s u(.clk, .d, .q(p::v)); assign o = p::v; endmodule

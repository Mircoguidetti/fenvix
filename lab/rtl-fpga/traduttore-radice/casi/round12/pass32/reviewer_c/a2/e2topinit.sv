module s(input clk, input d, output logic q); always_ff @(posedge clk) q <= d; endmodule
module t(input clk, input d, output logic o); initial o = 1'b1; s u(.clk, .d, .q(o)); endmodule

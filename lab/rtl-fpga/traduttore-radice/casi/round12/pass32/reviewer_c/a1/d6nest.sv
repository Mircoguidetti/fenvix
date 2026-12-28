module s(input clk, input d, output logic q); always_ff @(posedge clk) q <= d; endmodule
module m(input clk, input d, output logic q); logic k = 1'b1; s u(.clk, .d, .q(k)); assign q = k; endmodule
module t(input clk, input d, output logic o); m u(.clk, .d, .q(o)); endmodule

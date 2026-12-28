module s(input clk, input d, output logic q); always_ff @(posedge clk) q <= d; initial t.w = 1'b1; endmodule
module t(input clk, input d, output logic o); logic w; s u(.clk, .d, .q(w)); assign o = w; endmodule

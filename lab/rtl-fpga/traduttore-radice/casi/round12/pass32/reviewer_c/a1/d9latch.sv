module s(input clk, input d, output logic q); always_latch if (clk) q = d; endmodule
module t(input clk, input d, output logic o); logic w = 1'b1; s u(.clk, .d, .q(w)); assign o = w; endmodule

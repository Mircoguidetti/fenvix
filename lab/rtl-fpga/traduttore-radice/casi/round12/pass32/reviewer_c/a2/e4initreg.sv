module s(input clk, input d, output logic q); always_ff @(posedge clk) q <= d; endmodule
module t(input clk, input en, input d, output logic o); logic w; initial begin w = 1'b1; end s u(.clk, .d, .q(w)); logic r; initial r = w; always_ff @(posedge clk) if (en) r <= w; assign o = r; endmodule

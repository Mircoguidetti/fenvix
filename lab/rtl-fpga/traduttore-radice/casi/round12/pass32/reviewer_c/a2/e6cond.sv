module s(input clk, input d, output logic q); always_ff @(posedge clk) q <= d; endmodule
module t #(parameter I = 1)(input clk, input d, output logic o); logic w; initial if (I) w = 1'b1; s u(.clk, .d, .q(w)); assign o = w; endmodule

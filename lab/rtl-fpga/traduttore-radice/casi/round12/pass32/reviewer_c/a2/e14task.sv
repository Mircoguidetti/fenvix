module s(input clk, input d, output logic q); always_ff @(posedge clk) q <= d; endmodule
module t(input clk, input d, output logic o); logic w; task ini; w = 1'b1; endtask initial ini(); s u(.clk, .d, .q(w)); assign o = w; endmodule

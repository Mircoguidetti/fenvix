interface b; logic v = 1'b1; endinterface
module s(input clk, input d, output logic q); always_ff @(posedge clk) q <= d; endmodule
module t(input clk, input d, output logic o); b i(); s u(.clk, .d, .q(i.v)); assign o = i.v; endmodule

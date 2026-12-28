module s(input clk, input logic e = 1'b1, output logic q); assign q = e; endmodule
module t(input clk, input d, output logic o); logic v; task tk(input x); if (x) v = 0; endtask initial tk(1'b0); always_ff @(posedge clk) v <= d; s u(.clk, .e(v), .q(o)); endmodule

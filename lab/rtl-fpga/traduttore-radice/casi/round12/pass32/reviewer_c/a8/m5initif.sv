module s(input clk, input logic e = 1'b1, output logic q); assign q = e; endmodule
module t(input clk, input d, output logic o, z); logic v; logic k = 1'b0; initial if (k) v = 1'b0; always_ff @(posedge clk) v <= d; s u(.clk, .e(v), .q(o)); assign z = v; endmodule

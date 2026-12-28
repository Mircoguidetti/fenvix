interface b; logic v; endinterface
module s(input clk, input logic e = 1'b1, output logic q); assign q = e; endmodule
module t(input clk, input d, output logic o, z); b i(); always_ff @(posedge clk) i.v <= d; s u(.clk, .e(i.v), .q(o)); assign z = i.v; endmodule

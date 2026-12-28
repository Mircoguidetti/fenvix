module s(input clk, input logic e = 1'b1, output logic q); assign q = e; endmodule
module t(input clk, input [1:0] d, output logic [1:0] o, z); logic [1:0] v; always_ff @(posedge clk) v <= d; s u(.clk, .e(v[0]), .q(o[0])); s w(.clk, .e(v[1]), .q(o[1])); assign z = v; endmodule

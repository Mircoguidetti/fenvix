module s(input clk, input d, output logic q); always_ff @(posedge clk) q <= d; endmodule
module t(input clk, input [1:0] d, output logic [1:0] o); for (genvar g = 0; g < 2; g++) begin : G logic w; initial w = g[0]; s u(.clk, .d(d[g]), .q(w)); assign o[g] = w; end endmodule

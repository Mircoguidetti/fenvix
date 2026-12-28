module s(input clk, input d, output logic q); always_ff @(posedge clk) q <= d; endmodule
module t(input clk, input [1:0] d, output logic [1:0] o); logic w [2] = '{1'b1, 1'b1}; s u(.clk, .d(d[0]), .q(w[0])); s v(.clk, .d(d[1]), .q(w[1])); assign o = {w[0],w[1]}; endmodule

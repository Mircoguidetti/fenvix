module s(input clk, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk) q <= d; endmodule
module t(input clk, input en, input [3:0] d, output logic [7:0] o); logic [7:0] w; initial w[7:4] = 4'hd; s u(.clk, .d, .q(w[3:0])); assign o = w; endmodule

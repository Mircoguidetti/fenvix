module s(input clk, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk) q <= d; endmodule
module t(input clk, input [3:0] d, output logic [3:0] o); logic [3:0] w; initial w[2] = 1'b1; s u(.clk, .d, .q(w)); assign o = w; endmodule

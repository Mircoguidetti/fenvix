module s(input clk, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk) if (d[0]) q <= d; endmodule
module t(input clk, input [3:0] a, output [3:0] o); logic [3:0] w; initial begin : b int k; for (k = 0; k < 4; k++) w[k] = 1; end s u(.clk, .d(a), .q(w)); assign o = w; endmodule

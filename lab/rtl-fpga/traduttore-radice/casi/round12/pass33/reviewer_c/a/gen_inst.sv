module s(input clk, input [3:0] d, output logic [3:0] q = 4'd3); always_ff @(posedge clk) q <= q + d; endmodule
module t(input clk, input [3:0] d, output [7:0] o, output logic [3:0] r); for (genvar i = 0; i < 2; i++) begin : g logic [3:0] w = i ? 4'd3 : 4'd6; s u(.clk, .d, .q(w)); assign o[4*i +: 4] = w; end always @(o) r = r + 1; endmodule

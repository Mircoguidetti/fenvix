module s(input clk, input [3:0] d, output logic [3:0] q = 4'd3); always_ff @(posedge clk) q <= q + d; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] n); struct packed { logic [3:0] f; } w = 4'd6; s u(.clk, .d, .q(w.f)); assign o = w; always @(w) n = n + 1; endmodule

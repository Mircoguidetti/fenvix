package p; logic [3:0] w = 4'd6; endpackage
module s(input clk, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk) q <= q + d; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] r); s u(.clk, .d, .q(p::w)); assign o = p::w; always @(p::w) r = r + 1; endmodule

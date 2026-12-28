package p; logic [3:0] v = 4'd9; endpackage
module s(input clk, input en, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk) if (en) q <= d; endmodule
module t(input clk, input en, input [3:0] d, output logic [3:0] o); s u(.clk, .en, .d, .q(p::v)); assign o = p::v; endmodule

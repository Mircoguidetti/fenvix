module lt(input e, input [3:0] d, output logic [3:0] q); always_latch if (e) q = d; endmodule
module a4(input clk, input e, input [3:0] x, output [3:0] y); logic [3:0] w = 4'h9; lt u(.e, .d(x), .q(w)); assign y = w; endmodule

module s(input clk, input [3:0] d, output logic [99:0] q); always_ff @(posedge clk) q <= {q[95:0], d}; endmodule
module t(input clk, input [3:0] d, output [99:0] o, output logic [3:0] r); logic [99:0] w = 100'h9_0000_0000_0000_0000_0000_0006; s u(.clk, .d, .q(w)); assign o = w; always @(w) r = r + 1; endmodule

module s(input clk, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk) q <= q + d; endmodule
module t(input clk, input [3:0] d, output [3:0] o, output logic [3:0] r); logic [1:0] a = 2'd2, b = 2'd1; s u(.clk, .d, .q({a, b})); assign o = {a, b}; always @(a or b) r = r + 1; endmodule

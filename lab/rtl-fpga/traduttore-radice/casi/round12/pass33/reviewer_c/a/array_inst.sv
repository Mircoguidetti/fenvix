module s(input clk, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk) q <= q + d; endmodule
module t(input clk, input [3:0] d, output [7:0] o, output logic [3:0] r); logic [1:0][3:0] w = 8'h96; s u[1:0](.clk, .d, .q(w)); assign o = w; always @(w) r = r + 1; endmodule

module s(input clk, input [3:0] d, output logic signed [3:0] q); always_ff @(posedge clk) q <= q + d; endmodule
module t(input clk, input [3:0] d, output [7:0] o, output logic [3:0] r); logic signed [7:0] w = 8'd6; s u(.clk, .d, .q(w)); assign o = w; always @(w) r = r + 1; endmodule

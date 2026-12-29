module s(input clk, output logic [0:3] q); always_ff @(posedge clk) q <= q + 1; endmodule
module t(input clk, output [3:0] y); logic [3:0] w = 4'hE; s u(.clk, .q(w)); assign y = w; endmodule

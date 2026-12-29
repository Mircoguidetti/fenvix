module s(input clk, output logic [3:0] q); always_ff @(posedge clk) q <= q + 1; endmodule
module t(input clk, output [3:0] y); logic [3:0] w = 4'hF; s u(.clk, .q(w[3:0])); assign y = w; endmodule

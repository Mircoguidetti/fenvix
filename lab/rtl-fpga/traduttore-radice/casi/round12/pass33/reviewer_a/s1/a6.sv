module s(input clk, output logic [3:0] q = 4'd3); always_ff @(posedge clk) q <= q + 1; endmodule
module t(input clk, output [3:0] y); logic [3:0] w; s u(clk, w); assign y = w; endmodule

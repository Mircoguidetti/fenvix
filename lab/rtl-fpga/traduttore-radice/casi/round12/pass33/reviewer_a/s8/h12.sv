module s(input clk, output logic [3:0] q); always_ff @(posedge clk) q <= q + 1; endmodule
module t(input clk, output logic [3:0] y); logic [3:0] w = 4'd6; s u(clk, w); initial y = w; always_ff @(posedge clk) y <= y ^ w; endmodule

module s(input clk, input [3:0] k, output logic [3:0] q); initial q = k; always_ff @(posedge clk) q <= q + k; endmodule
module t(input clk, output [3:0] y); s u(clk, 4'd3, y); endmodule

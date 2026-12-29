module s(input clk, input logic [3:0] d = 4'd6, output logic [3:0] q); initial q = d; always_ff @(posedge clk) q <= q + d; endmodule
module t(input clk, input [3:0] a, output [3:0] y); logic [3:0] w; always_ff @(posedge clk) w <= a; s u(clk, w, y); endmodule

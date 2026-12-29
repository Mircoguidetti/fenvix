module s(input clk, output logic [3:0] q); always_ff @(posedge clk) q <= q + 1; endmodule
module t(input clk, output [7:0] y, output logic [3:0] z); logic [3:0] w[2]; initial w[1] = 4'd9; s u(clk, w[0]); always_ff @(posedge clk) z <= w[1]; assign y = {w[1], w[0]}; endmodule

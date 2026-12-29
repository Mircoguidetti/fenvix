module s(input clk, output logic [3:0] q); always_ff @(posedge clk) q <= q + 1; endmodule
module t(input clk, output [7:0] y); logic [3:0] w[0:1] = '{4'd3, 4'd5}; s u(clk, w[0]); s v(clk, w[1]); assign y = {w[0],w[1]}; endmodule

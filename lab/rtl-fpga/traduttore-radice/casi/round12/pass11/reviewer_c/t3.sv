module ratio #(parameter I = 0, J = 0) (input clk, input [7:0] p, q, output logic [3:0] y);
  always_ff @(posedge clk) y <= p[I+:4] / p[J+:4];
endmodule
module t3(input clk, input [7:0] p, q, output [3:0] y, z);
  ratio #(1, 1) one(clk, p, q, y);
  ratio #(1, 3) two(clk, p, q, z);
endmodule

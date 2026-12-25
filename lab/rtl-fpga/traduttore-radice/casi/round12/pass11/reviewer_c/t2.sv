module ratio #(parameter I = 0, J = 0) (input clk, input [7:0] p [4], output logic [7:0] y);
  always_ff @(posedge clk) y <= p[I] / p[J];
endmodule
module t2(input clk, input [7:0] p [4], output [7:0] y, z);
  ratio #(1, 1) one(clk, p, y);
  ratio #(1, 2) two(clk, p, z);
endmodule

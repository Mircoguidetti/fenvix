module ratio #(parameter K = 0, J = 0) (input clk, input [7:0] p [2], input [1:0] i, output logic [7:0] y);
  always_ff @(posedge clk) y <= p[i[K]] / p[i[J]];
endmodule
module t5(input clk, input [7:0] p [2], input [1:0] i, output [7:0] y, z);
  ratio #(0, 0) one(clk, p, i, y);
  ratio #(0, 1) two(clk, p, i, z);
endmodule

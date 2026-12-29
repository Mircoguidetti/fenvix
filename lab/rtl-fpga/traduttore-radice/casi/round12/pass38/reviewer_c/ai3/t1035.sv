
module t1035(input logic clk, clk2, rst_n, v, input logic [3:0] c, input logic [2:0] be, input logic [2:0][32:0] ia, ib, output logic [98:0] o0, output logic [98:0] o1, output logic [98:0] o2);
  logic [2:0][32:0] x1;
  logic [2:0][32:0] x2;
  logic [2:0][32:0] x3;
  assign x1 = {<<33{ia}};
  assign x2 = {x1[0], x1[2:1]};
  assign x3 = {<<33{x2}};
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
endmodule

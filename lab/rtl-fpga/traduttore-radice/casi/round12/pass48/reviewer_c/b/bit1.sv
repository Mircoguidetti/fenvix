module cas (input logic [7:0] a, b, output logic [7:0] x, y); assign {x, y} = a > b ? {b, a} : {a, b}; endmodule
module t (input logic clk, input logic [7:0] k [4], output logic [7:0] q [4]);
  logic [7:0] c [4], d [4];
  cas u0 (.a(k[0]), .b(k[1]), .x(c[0]), .y(c[1])); cas u1 (.a(k[2]), .b(k[3]), .x(c[2]), .y(c[3]));
  cas v0 (.a(c[0]), .b(c[2]), .x(d[0]), .y(d[2])); cas v1 (.a(c[1]), .b(c[3]), .x(d[1]), .y(d[3]));
  always_ff @(posedge clk) q <= d;
endmodule

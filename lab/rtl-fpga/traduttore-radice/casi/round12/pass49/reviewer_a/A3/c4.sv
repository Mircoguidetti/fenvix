//TOP top
module top(input logic [31:0] u, output [3:0] g, h);
  logic [3:0] v [-4:3]; for (genvar i = 0; i < 8; i++) assign v[-4 + i] = u[4*i +: 4];
  assign g = v[2'd1];
  assign h = u[4*5 +: 4];
endmodule

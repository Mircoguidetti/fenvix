//TOP top
module top(input logic [31:0] u, output [3:0] g, h);
  logic [3:0] v [3:-4]; for (genvar i = 0; i < 8; i++) assign v[-4 + i] = u[4*i +: 4];
  assign g = v[1'd0];
  assign h = u[4*4 +: 4];
endmodule

//TOP top
module top(input logic [7:0] u, output g, h);
  logic [6:-1] v; assign v = u;
  assign g = v[2'd3];
  assign h = u[4];
endmodule

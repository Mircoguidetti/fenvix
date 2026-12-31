//TOP top
module top(input logic [7:0] u, output g, h);
  logic [4:-3] v; assign v = u;
  assign g = v[2'd1];
  assign h = u[4];
endmodule

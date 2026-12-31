//TOP top
module top(input logic [7:0] u, output g, h);
  logic [6:-1] v; assign v = u;
  assign g = v[1'd1];
  assign h = u[2];
endmodule

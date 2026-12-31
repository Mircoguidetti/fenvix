//TOP top
module top(input logic [7:0] u, output g, h);
  logic [5:-2] v; assign v = u;
  assign g = v[1'd0];
  assign h = u[2];
endmodule
